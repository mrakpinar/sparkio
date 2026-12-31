import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';

import '../app_strings.dart';
import '../theme/home_card_style.dart';
import '../theme/task_category_style.dart';
import '../theme/reward_colors.dart';
import '../widgets/spark_ui.dart';

class TaskAddSheetCreatorPack {
  const TaskAddSheetCreatorPack({
    required this.id,
    required this.title,
    required this.creatorName,
    required this.description,
    required this.toneKey,
    required this.installs,
    required this.rating,
    required this.ratingCount,
    required this.isNew,
    required this.forYouScore,
    required this.releaseOrder,
    required this.requiredLevel,
    required this.isUnlocked,
    this.isSaved = false,
    this.userRating,
  });

  final String id;
  final String title;
  final String creatorName;
  final String description;
  final String toneKey;
  final int installs;
  final double rating;
  final int ratingCount;
  final bool isNew;
  final double forYouScore;
  final int releaseOrder;
  final int requiredLevel;
  final bool isUnlocked;
  final bool isSaved;
  final int? userRating;

  TaskAddSheetCreatorPack copyWith({bool? isSaved, int? userRating}) {
    return TaskAddSheetCreatorPack(
      id: id,
      title: title,
      creatorName: creatorName,
      description: description,
      toneKey: toneKey,
      installs: installs,
      rating: rating,
      ratingCount: ratingCount,
      isNew: isNew,
      forYouScore: forYouScore,
      releaseOrder: releaseOrder,
      requiredLevel: requiredLevel,
      isUnlocked: isUnlocked,
      isSaved: isSaved ?? this.isSaved,
      userRating: userRating ?? this.userRating,
    );
  }
}

enum _CreatorPackMarketplaceFilter { popular, newest, forYou }

class TaskAddSheet extends StatefulWidget {
  final bool canAddTask;
  final String addLimitLabel;
  final String initialCategory;
  final String initialDifficulty;
  final int initialDurationMinutes;
  final bool premiumActive;
  final Future<bool> Function(
    String title,
    String category,
    String difficulty,
    int durationMinutes,
  )
  onAdd;
  final Future<void> Function()? onGenerateAi;
  final Future<void> Function(String mood)? onGenerateAiMood;
  final Future<bool> Function(String packId)? onApplyPack;
  final Future<bool> Function(String creatorPackId)? onApplyCreatorPack;
  final Future<void> Function(String creatorPackId, bool saved)?
  onSetCreatorPackSaved;
  final Future<void> Function(String creatorPackId, int rating)?
  onSetCreatorPackRating;
  final List<TaskAddSheetCreatorPack> creatorPacks;
  final Future<void> Function()? onOpenPremium;
  final String ctaVariant;
  final String ctaLabel;
  final String ctaSubtitle;
  final void Function(String event, String variant)? onCtaEvent;

  const TaskAddSheet({
    super.key,
    required this.canAddTask,
    required this.addLimitLabel,
    required this.initialCategory,
    required this.initialDifficulty,
    required this.initialDurationMinutes,
    required this.premiumActive,
    required this.onAdd,
    this.onGenerateAi,
    this.onGenerateAiMood,
    this.onApplyPack,
    this.onApplyCreatorPack,
    this.onSetCreatorPackSaved,
    this.onSetCreatorPackRating,
    this.creatorPacks = const [],
    this.onOpenPremium,
    this.ctaVariant = 'a',
    this.ctaLabel = 'Ignite Spark',
    this.ctaSubtitle = 'Takes less than 5 seconds',
    this.onCtaEvent,
  });

  @override
  State<TaskAddSheet> createState() => _TaskAddSheetState();
}

class _TaskAddSheetState extends State<TaskAddSheet>
    with TickerProviderStateMixin {
  final _controller = TextEditingController();
  static const List<String> _taskHintIdeas = [
    'Try: Read 5 pages',
    'Try: Drink 2 glasses of water',
    'Try: Stretch for 3 min',
    'Try: Write one small goal',
    'Try: Take a 10-minute walk',
  ];
  late final String _hintExample;
  late String _category;
  late String _difficulty;
  late int _durationMinutes;
  bool _showAdvancedOptions = false;
  bool _ctaViewTracked = false;
  bool _packBusy = false;
  _CreatorPackMarketplaceFilter _creatorPackFilter =
      _CreatorPackMarketplaceFilter.popular;
  late Set<String> _savedCreatorPackIds;
  late Map<String, int> _creatorPackRatings;

  @override
  void initState() {
    super.initState();
    _hintExample = _taskHintIdeas[Random().nextInt(_taskHintIdeas.length)];
    _category = widget.initialCategory;
    _difficulty = widget.initialDifficulty;
    _durationMinutes = widget.initialDurationMinutes.clamp(5, 30);
    _savedCreatorPackIds = widget.creatorPacks
        .where((pack) => pack.isSaved)
        .map((pack) => pack.id)
        .toSet();
    _creatorPackRatings = <String, int>{
      for (final pack in widget.creatorPacks)
        if (pack.userRating != null) pack.id: pack.userRating!,
    };
    _controller.addListener(_handleTaskNameChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleTaskNameChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleTaskNameChanged() {
    final hasValue = _controller.text.trim().isNotEmpty;
    if (hasValue == _showAdvancedOptions) return;
    setState(() => _showAdvancedOptions = hasValue);
    if (hasValue && !_ctaViewTracked) {
      _ctaViewTracked = true;
      _emitCtaEvent('viewed');
    }
  }

  Future<void> _handleAdd() async {
    _emitCtaEvent('tapped');
    final title = _controller.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.tr('Enter a task title.'))),
      );
      return;
    }

    final ok = await widget.onAdd(
      title,
      _category,
      _difficulty,
      _durationMinutes.clamp(5, 30),
    );
    if (!mounted) return;
    if (ok) {
      await _showTaskAddCelebration();
      if (!mounted) return;
      _emitCtaEvent('success');
      Navigator.of(context).pop();
    }
  }

  void _emitCtaEvent(String event) {
    widget.onCtaEvent?.call(event, widget.ctaVariant);
  }

  Future<void> _showTaskAddCelebration() async {
    final overlay = Overlay.of(context, rootOverlay: true);

    HapticFeedback.mediumImpact();
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 760),
    );

    final curved = CurvedAnimation(parent: controller, curve: Curves.easeOut);
    final fadeOut = CurvedAnimation(
      parent: controller,
      curve: const Interval(0.58, 1, curve: Curves.easeIn),
    );

    final entry = OverlayEntry(
      builder: (overlayContext) {
        final scheme = Theme.of(overlayContext).colorScheme;
        return IgnorePointer(
          child: Material(
            type: MaterialType.transparency,
            child: Center(
              child: AnimatedBuilder(
                animation: controller,
                builder: (context, _) {
                  final t = curved.value;
                  final fade = (1 - fadeOut.value).clamp(0.0, 1.0);
                  return Opacity(
                    opacity: fade,
                    child: SizedBox(
                      width: 170,
                      height: 170,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CustomPaint(
                            size: const Size(170, 170),
                            painter: _MiniConfettiBurstPainter(
                              t: t,
                              primary: scheme.primary,
                              accent: RewardColors.accent(scheme),
                            ),
                          ),
                          Transform.scale(
                            scale: 0.78 + (0.26 * t),
                            child: Container(
                              width: 66,
                              height: 66,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: scheme.primary,
                              ),
                              child: const Icon(
                                Icons.bolt_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );

    overlay.insert(entry);
    await controller.forward();
    entry.remove();
    controller.dispose();
  }

  Future<void> _handleMoodGenerate(String mood) async {
    await widget.onGenerateAiMood?.call(mood);
    if (!mounted) return;
    _showMiniSuccess('AI tasks added.');
    Navigator.of(context).pop();
  }

  Future<void> _handlePackApply(String packId) async {
    if (widget.onApplyPack == null || _packBusy) return;
    final canUsePack = widget.premiumActive || widget.canAddTask;
    if (!canUsePack) {
      await _handleLimitBadgeTap();
      return;
    }
    setState(() => _packBusy = true);
    final ok = await widget.onApplyPack!.call(packId);
    if (!mounted) return;
    setState(() => _packBusy = false);
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _handleCreatorPackApply(String creatorPackId) async {
    if (widget.onApplyCreatorPack == null || _packBusy) return;
    final canUsePack = widget.premiumActive || widget.canAddTask;
    if (!canUsePack) {
      await _handleLimitBadgeTap();
      return;
    }
    setState(() => _packBusy = true);
    final ok = await widget.onApplyCreatorPack!.call(creatorPackId);
    if (!mounted) return;
    setState(() => _packBusy = false);
    if (ok) {
      Navigator.of(context).pop();
    }
  }

  void _handleCreatorPackLocked(int requiredLevel) {
    final message = context.l10n.unlocksAtLevel(requiredLevel);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  List<TaskAddSheetCreatorPack> _marketplaceCreatorPacks() {
    final enriched = widget.creatorPacks
        .map(
          (pack) => pack.copyWith(
            isSaved: _savedCreatorPackIds.contains(pack.id),
            userRating: _creatorPackRatings[pack.id],
          ),
        )
        .toList(growable: false);
    enriched.sort((a, b) => _sortCreatorPacks(a: a, b: b));
    return enriched;
  }

  int _sortCreatorPacks({
    required TaskAddSheetCreatorPack a,
    required TaskAddSheetCreatorPack b,
  }) {
    switch (_creatorPackFilter) {
      case _CreatorPackMarketplaceFilter.popular:
        final installsCompare = b.installs.compareTo(a.installs);
        if (installsCompare != 0) return installsCompare;
        final ratingCompare = b.rating.compareTo(a.rating);
        if (ratingCompare != 0) return ratingCompare;
        break;
      case _CreatorPackMarketplaceFilter.newest:
        final newCompare = (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0);
        if (newCompare != 0) return newCompare;
        final releaseCompare = b.releaseOrder.compareTo(a.releaseOrder);
        if (releaseCompare != 0) return releaseCompare;
        break;
      case _CreatorPackMarketplaceFilter.forYou:
        final scoreCompare = b.forYouScore.compareTo(a.forYouScore);
        if (scoreCompare != 0) return scoreCompare;
        final ratingCompare = b.rating.compareTo(a.rating);
        if (ratingCompare != 0) return ratingCompare;
        break;
    }
    return a.title.compareTo(b.title);
  }

  Future<void> _toggleCreatorPackSaved(String creatorPackId) async {
    final willSave = !_savedCreatorPackIds.contains(creatorPackId);
    setState(() {
      if (willSave) {
        _savedCreatorPackIds.add(creatorPackId);
      } else {
        _savedCreatorPackIds.remove(creatorPackId);
      }
    });
    await widget.onSetCreatorPackSaved?.call(creatorPackId, willSave);
    if (!mounted) return;
    _showMiniSuccess(
      willSave
          ? context.l10n.tr('Saved to your packs.')
          : context.l10n.tr('Removed from saved.'),
    );
  }

  Future<void> _setCreatorPackRating(String creatorPackId, int rating) async {
    final safeRating = rating.clamp(1, 5).toInt();
    setState(() {
      _creatorPackRatings[creatorPackId] = safeRating;
    });
    await widget.onSetCreatorPackRating?.call(creatorPackId, safeRating);
    if (!mounted) return;
    _showMiniSuccess(context.l10n.tr('Rating saved.'));
  }

  Future<void> _handleAiCta() async {
    if (widget.premiumActive) {
      await widget.onGenerateAi?.call();
      if (!mounted) return;
      _showMiniSuccess('AI task added.');
      Navigator.of(context).pop();
      return;
    }
    Navigator.of(context).pop();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    await widget.onOpenPremium?.call();
  }

  Future<void> _handleLimitBadgeTap() async {
    final canUpsell =
        !widget.canAddTask &&
        !widget.premiumActive &&
        widget.onOpenPremium != null;
    if (!canUpsell) return;
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
    await Future<void>.delayed(const Duration(milliseconds: 220));
    await widget.onOpenPremium?.call();
  }

  void _showMiniSuccess(String message) {
    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 180),
      reverseDuration: const Duration(milliseconds: 220),
    );
    final fade = CurvedAnimation(parent: controller, curve: Curves.easeOut);

    final entry = OverlayEntry(
      builder: (context) {
        return IgnorePointer(
          child: Center(
            child: FadeTransition(
              opacity: fade,
              child: _MiniSuccessBanner(message: message),
            ),
          ),
        );
      },
    );
    Overlay.of(context).insert(entry);
    controller.forward();
    Future.delayed(const Duration(milliseconds: 1000), () async {
      await controller.reverse();
      entry.remove();
      controller.dispose();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final media = MediaQuery.of(context);
    final bottomInset = media.viewInsets.bottom;
    final scheme = theme.colorScheme;
    final canUpsell =
        !widget.canAddTask &&
        !widget.premiumActive &&
        widget.onOpenPremium != null;
    final marketplaceCreatorPacks = _marketplaceCreatorPacks();
    final maxSheetHeight = min(
      media.size.height * 0.88,
      media.size.height - media.padding.top - 20,
    );

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxSheetHeight),
      child: Container(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 16 + bottomInset),
        decoration: HomeCardStyle.sheet(scheme),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SparkSheetHandle(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SparkIconTile(
                              icon: Icons.add_task_rounded,
                              size: 48,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.tr('Create a task'),
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.3,
                                      color: scheme.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.tr('Small wins -> Big change.'),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(999),
                                    onTap: canUpsell
                                        ? _handleLimitBadgeTap
                                        : null,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                          999,
                                        ),
                                        color: scheme.primary.withOpacity(
                                          canUpsell ? 0.16 : 0.10,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Flexible(
                                            child: Text(
                                              widget.addLimitLabel,
                                              overflow: TextOverflow.ellipsis,
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        HomeCardStyle.brandForeground(
                                                          scheme,
                                                        ),
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                            ),
                                          ),
                                          if (canUpsell) ...[
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              size: 14,
                                              color:
                                                  HomeCardStyle.brandForeground(
                                                    scheme,
                                                  ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: HomeCardStyle.decoration(scheme),
                        child: Column(
                          children: [
                            TextField(
                              controller: _controller,
                              textInputAction: TextInputAction.done,
                              style: TextStyle(color: scheme.onSurface),
                              decoration: InputDecoration(
                                labelText: l10n.tr(
                                  'What do you want to improve today?',
                                ),
                                labelStyle: TextStyle(
                                  height: 1.35,
                                  color: scheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                                hintText: l10n.tr(_hintExample),
                                hintStyle: TextStyle(
                                  color: scheme.onSurfaceVariant.withOpacity(
                                    0.6,
                                  ),
                                ),
                                prefixIcon: Icon(
                                  Icons.edit_note_rounded,
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                              onSubmitted: (_) =>
                                  FocusScope.of(context).unfocus(),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 260),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              transitionBuilder: (child, animation) {
                                return FadeTransition(
                                  opacity: animation,
                                  child: SizeTransition(
                                    sizeFactor: animation,
                                    axisAlignment: -1,
                                    child: child,
                                  ),
                                );
                              },
                              child: _showAdvancedOptions
                                  ? Column(
                                      key: const ValueKey(
                                        'task_sheet_meta_open',
                                      ),
                                      children: [
                                        const SizedBox(height: 12),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.fromLTRB(
                                            12,
                                            10,
                                            12,
                                            10,
                                          ),
                                          decoration: HomeCardStyle.inset(
                                            scheme,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                l10n.tr('How challenging?'),
                                                style: theme
                                                    .textTheme
                                                    .labelMedium
                                                    ?.copyWith(
                                                      color: scheme.onSurface,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 8,
                                                runSpacing: 8,
                                                children: [
                                                  _DifficultyOptionChip(
                                                    emoji: '😌',
                                                    label: l10n.tr('Chill'),
                                                    selected:
                                                        _difficulty == 'easy',
                                                    onTap: () {
                                                      HapticFeedback.selectionClick();
                                                      setState(
                                                        () => _difficulty =
                                                            'easy',
                                                      );
                                                    },
                                                  ),
                                                  _DifficultyOptionChip(
                                                    emoji: '💪',
                                                    label: l10n.tr('Focus'),
                                                    selected:
                                                        _difficulty == 'medium',
                                                    onTap: () {
                                                      HapticFeedback.selectionClick();
                                                      setState(
                                                        () => _difficulty =
                                                            'medium',
                                                      );
                                                    },
                                                  ),
                                                  _DifficultyOptionChip(
                                                    emoji: '🔥',
                                                    label: l10n.tr('Beast'),
                                                    selected:
                                                        _difficulty == 'hard',
                                                    onTap: () {
                                                      HapticFeedback.selectionClick();
                                                      setState(
                                                        () => _difficulty =
                                                            'hard',
                                                      );
                                                    },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        _DurationSliderCard(
                                          minutes: _durationMinutes,
                                          onChanged: (value) {
                                            setState(
                                              () => _durationMinutes = value
                                                  .round(),
                                            );
                                          },
                                        ),
                                      ],
                                    )
                                  : const SizedBox.shrink(
                                      key: ValueKey('task_sheet_meta_closed'),
                                    ),
                            ),
                          ],
                        ),
                      ),
                      if (widget.onApplyPack != null ||
                          (widget.creatorPacks.isNotEmpty &&
                              widget.onApplyCreatorPack != null)) ...[
                        const SizedBox(height: 12),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: HomeCardStyle.decoration(scheme),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (widget.onApplyPack != null) ...[
                                Text(
                                  l10n.tr('Task Packs'),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.tr(
                                    'Focus, Sleep, Stress packs in one tap.',
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _ToneChip(
                                      label: l10n.tr('Focus Pack'),
                                      tone: _chipTone(scheme, 'focus_pack'),
                                      onTap: _packBusy
                                          ? null
                                          : () => _handlePackApply('focus'),
                                    ),
                                    _ToneChip(
                                      label: l10n.tr('Sleep Pack'),
                                      tone: _chipTone(scheme, 'sleep_pack'),
                                      onTap: _packBusy
                                          ? null
                                          : () => _handlePackApply('sleep'),
                                    ),
                                    _ToneChip(
                                      label: l10n.tr('Stress Pack'),
                                      tone: _chipTone(scheme, 'stress_pack'),
                                      onTap: _packBusy
                                          ? null
                                          : () => _handlePackApply('stress'),
                                    ),
                                  ],
                                ),
                              ],
                              if (widget.creatorPacks.isNotEmpty &&
                                  widget.onApplyCreatorPack != null) ...[
                                if (widget.onApplyPack != null)
                                  const SizedBox(height: 12),
                                Text(
                                  l10n.tr('Creator Packs'),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    color: scheme.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  l10n.tr(
                                    'Discover, rate, and save creator-made packs.',
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _ToneChip(
                                      label: l10n.tr('Popular'),
                                      selected:
                                          _creatorPackFilter ==
                                          _CreatorPackMarketplaceFilter.popular,
                                      tone: _chipTone(scheme, 'focus_pack'),
                                      onTap: () => setState(() {
                                        _creatorPackFilter =
                                            _CreatorPackMarketplaceFilter
                                                .popular;
                                      }),
                                    ),
                                    _ToneChip(
                                      label: l10n.tr('New'),
                                      selected:
                                          _creatorPackFilter ==
                                          _CreatorPackMarketplaceFilter.newest,
                                      tone: _chipTone(scheme, 'sleep_pack'),
                                      onTap: () => setState(() {
                                        _creatorPackFilter =
                                            _CreatorPackMarketplaceFilter
                                                .newest;
                                      }),
                                    ),
                                    _ToneChip(
                                      label: l10n.tr('For you'),
                                      selected:
                                          _creatorPackFilter ==
                                          _CreatorPackMarketplaceFilter.forYou,
                                      tone: _chipTone(scheme, 'stress_pack'),
                                      onTap: () => setState(() {
                                        _creatorPackFilter =
                                            _CreatorPackMarketplaceFilter
                                                .forYou;
                                      }),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Column(
                                  children: [
                                    for (final pack
                                        in marketplaceCreatorPacks) ...[
                                      _CreatorPackTile(
                                        pack: pack,
                                        onTap: _packBusy
                                            ? null
                                            : !pack.isUnlocked
                                            ? () => _handleCreatorPackLocked(
                                                pack.requiredLevel,
                                              )
                                            : () => _handleCreatorPackApply(
                                                pack.id,
                                              ),
                                        onToggleSaved: pack.isUnlocked
                                            ? () => _toggleCreatorPackSaved(
                                                pack.id,
                                              )
                                            : null,
                                        onRate: pack.isUnlocked
                                            ? (rating) => _setCreatorPackRating(
                                                pack.id,
                                                rating,
                                              )
                                            : null,
                                      ),
                                      if (pack != marketplaceCreatorPacks.last)
                                        const SizedBox(height: 8),
                                    ],
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      if (_showAdvancedOptions) ...[
                        const SizedBox(height: 12),
                        if (widget.onGenerateAi != null) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(18),
                            decoration: HomeCardStyle.decoration(scheme),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.auto_awesome_rounded,
                                      color: HomeCardStyle.brandForeground(
                                        scheme,
                                      ),
                                      size: 18,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      l10n.tr('AI Coach'),
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: scheme.onSurface,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  widget.premiumActive
                                      ? l10n.tr(
                                          'Generate personalized daily sparks in one tap.',
                                        )
                                      : l10n.tr('Create smart habits for you.'),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: scheme.onSurfaceVariant,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _AiCoachPreview(
                                  lines: [
                                    '${l10n.tr('Drink water every 2h')} \uD83D\uDCA7',
                                    '${l10n.tr('5-min stretch at night')} \uD83C\uDF19',
                                  ],
                                ),
                                const SizedBox(height: 10),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: _handleAiCta,
                                    icon: widget.premiumActive
                                        ? const Icon(Icons.flash_on_rounded)
                                        : Image.asset(
                                            'assets/in_app_icons/premium.png',
                                            width: 20,
                                            height: 20,
                                            fit: BoxFit.contain,
                                            color: Colors.white,
                                            colorBlendMode: BlendMode.srcIn,
                                          ),
                                    label: Text(
                                      widget.premiumActive
                                          ? l10n.tr('Generate with AI')
                                          : l10n.tr('Try Premium'),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        if (widget.onGenerateAiMood != null) ...[
                          Text(
                            l10n.tr('How are you feeling?'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _ToneChip(
                                label: l10n.tr('Mood chip: Feeling stressed'),
                                tone: _chipTone(scheme, 'stressed'),
                                onTap: widget.premiumActive
                                    ? () => _handleMoodGenerate('stressed')
                                    : null,
                              ),
                              _ToneChip(
                                label: l10n.tr('Mood chip: Low energy'),
                                tone: _chipTone(scheme, 'low_energy'),
                                onTap: widget.premiumActive
                                    ? () => _handleMoodGenerate('low_energy')
                                    : null,
                              ),
                              _ToneChip(
                                label: l10n.tr('Mood chip: Need focus'),
                                tone: _chipTone(scheme, 'focus'),
                                onTap: widget.premiumActive
                                    ? () => _handleMoodGenerate('focus')
                                    : null,
                              ),
                            ],
                          ),
                          if (!widget.premiumActive) ...[
                            const SizedBox(height: 6),
                            Text(
                              l10n.tr('AI mood tasks are Premium only.'),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                        ],
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final c in [
                              'mind',
                              'body',
                              'growth',
                              'calm',
                              'health',
                            ])
                              _ToneChip(
                                label: l10n.categoryBadgeLabel(c),
                                selected: _category == c,
                                tone: _chipTone(scheme, c),
                                onTap: () => setState(() {
                                  _category = c;
                                }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: _PrimaryActionButton(
                            label: l10n.tr(widget.ctaLabel),
                            subtitle: l10n.tr(widget.ctaSubtitle),
                            icon: Icons.bolt_rounded,
                            onTap: widget.canAddTask ? _handleAdd : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniSuccessBanner extends StatelessWidget {
  final String message;

  const _MiniSuccessBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: HomeCardStyle.decoration(scheme),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, color: scheme.primary),
          const SizedBox(width: 10),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _AiCoachPreview extends StatelessWidget {
  const _AiCoachPreview({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      decoration: HomeCardStyle.inset(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.tr('Example sparks'),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: HomeCardStyle.brandForeground(scheme),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      line,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniConfettiBurstPainter extends CustomPainter {
  const _MiniConfettiBurstPainter({
    required this.t,
    required this.primary,
    required this.accent,
  });

  final double t;
  final Color primary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final particlePaint = Paint()..style = PaintingStyle.fill;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = accent.withOpacity(0.45 * (1 - t));

    final burstRadius = 14 + (56 * t);
    canvas.drawCircle(center, burstRadius, ringPaint);

    const total = 18;
    for (var i = 0; i < total; i++) {
      final angle = (2 * pi * i) / total;
      final wobble = sin((t * 4.2) + i) * 4;
      final distance = (22 + (62 * t)) + wobble;
      final dotSize = 6.2 - (3.6 * t);
      final offset = Offset(cos(angle) * distance, sin(angle) * distance);
      final color = (i % 2 == 0 ? primary : accent).withOpacity(0.85 * (1 - t));
      particlePaint.color = color;

      canvas.save();
      canvas.translate(center.dx + offset.dx, center.dy + offset.dy);
      canvas.rotate(angle + (t * 1.4));
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: dotSize,
          height: dotSize * 1.6,
        ),
        const Radius.circular(3),
      );
      canvas.drawRRect(rect, particlePaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _MiniConfettiBurstPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.primary != primary ||
        oldDelegate.accent != accent;
  }
}

Color _chipTone(ColorScheme scheme, String key) {
  switch (key) {
    case 'focus':
    case 'focus_pack':
      return TaskCategoryStyle.tone(scheme, 'growth');
    case 'low_energy':
      return TaskCategoryStyle.tone(scheme, 'body');
    case 'stressed':
    case 'stress_pack':
      return TaskCategoryStyle.tone(scheme, 'calm');
    default:
      return TaskCategoryStyle.tone(scheme, key);
  }
}

class _DurationSliderCard extends StatelessWidget {
  const _DurationSliderCard({required this.minutes, required this.onChanged});

  final int minutes;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const minMinutes = 5;
    const maxMinutes = 30;
    final normalized = ((minutes - minMinutes) / (maxMinutes - minMinutes))
        .clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: HomeCardStyle.inset(scheme),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            context.l10n.tr('How long will it take?'),
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '⏱ $minutes ${context.l10n.tr('minutes')}',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              color: scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          LayoutBuilder(
            builder: (context, constraints) {
              const bubbleWidth = 68.0;
              const sidePadding = 14.0;
              final trackWidth = max(
                0.0,
                constraints.maxWidth - (sidePadding * 2),
              );
              final centerX = sidePadding + (trackWidth * normalized);
              final bubbleLeft = (centerX - (bubbleWidth / 2))
                  .clamp(0.0, max(0.0, constraints.maxWidth - bubbleWidth))
                  .toDouble();

              return SizedBox(
                height: 66,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      left: bubbleLeft,
                      top: 0,
                      child: Container(
                        width: bubbleWidth,
                        height: 28,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primary.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '$minutes min',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: HomeCardStyle.brandForeground(scheme),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    Positioned.fill(
                      top: 22,
                      child: SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 8,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 8,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 14,
                          ),
                        ),
                        child: Slider(
                          value: minutes.toDouble(),
                          min: minMinutes.toDouble(),
                          max: maxMinutes.toDouble(),
                          divisions: maxMinutes - minMinutes,
                          activeColor: scheme.primary,
                          inactiveColor: scheme.primary.withOpacity(0.16),
                          onChanged: onChanged,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CreatorPackTile extends StatelessWidget {
  const _CreatorPackTile({
    required this.pack,
    required this.onTap,
    this.onToggleSaved,
    this.onRate,
  });

  final TaskAddSheetCreatorPack pack;
  final VoidCallback? onTap;
  final VoidCallback? onToggleSaved;
  final ValueChanged<int>? onRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ratingColor = RewardColors.foreground(scheme);

    return InkWell(
      borderRadius: HomeCardStyle.innerBorderRadius,
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: HomeCardStyle.inset(scheme),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.tr(pack.title),
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
                if (pack.isNew)
                  Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: scheme.primary.withOpacity(0.14),
                    ),
                    child: Text(
                      context.l10n.tr('NEW'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: HomeCardStyle.brandForeground(scheme),
                      ),
                    ),
                  ),
                InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: onToggleSaved,
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      pack.isSaved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_border_rounded,
                      size: 18,
                      color: pack.isSaved ? ratingColor : scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              context.l10n.trf('by {creator} - {description}', {
                'creator': pack.creatorName,
                'description': context.l10n.tr(pack.description),
              }),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.star_rounded,
                            size: 14,
                            color: ratingColor,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${pack.rating.toStringAsFixed(1)} (${pack.ratingCount})',
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.south_west_rounded,
                            size: 13,
                            color: scheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              '${pack.installs} ${context.l10n.tr('saved')}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (!pack.isUnlocked)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: scheme.onSurface.withOpacity(0.08),
                    ),
                    child: Text(
                      context.l10n.trf('Lv {level}', {
                        'level': pack.requiredLevel,
                      }),
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  )
                else
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        color: scheme.primary.withOpacity(0.14),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_circle_outline_rounded,
                            size: 14,
                            color: scheme.primary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.l10n.tr('Add'),
                            style: theme.textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  context.l10n.tr('Your rating'),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                for (var i = 1; i <= 5; i++) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: onRate == null ? null : () => onRate!(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 1,
                      ),
                      child: Icon(
                        i <= (pack.userRating ?? 0)
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        size: 14,
                        color: ratingColor,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ToneChip extends StatelessWidget {
  const _ToneChip({
    required this.label,
    required this.tone,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final Color tone;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: selected
                ? tone.withOpacity(0.14)
                : scheme.onSurface.withOpacity(0.05),
            border: Border.all(
              color: selected ? tone : Colors.transparent,
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: selected ? tone : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _DifficultyOptionChip extends StatelessWidget {
  const _DifficultyOptionChip({
    required this.emoji,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String emoji;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _ToneChip(
    label: '$emoji $label',
    tone: HomeCardStyle.brandForeground(Theme.of(context).colorScheme),
    selected: selected,
    onTap: onTap,
  );
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FilledButton(
      onPressed: onTap == null
          ? null
          : () {
              HapticFeedback.lightImpact();
              onTap?.call();
            },
      style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, textAlign: TextAlign.center),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: onTap == null
                          ? null
                          : Colors.white.withOpacity(0.86),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
