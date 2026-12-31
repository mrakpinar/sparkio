import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:sparkio/widgets/modern_drawer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/task.dart';
import '../models/focus_session.dart';
import '../models/onboarding_goal.dart';
import '../models/challenge_mode.dart';
import '../models/weekly_plan.dart';
import '../models/level_unlocks.dart';
import '../services/task_engine.dart';
import '../services/task_repository.dart';
import '../services/task_completion_writer.dart';
import '../services/notification_service.dart';
import '../services/ad_service.dart';
import '../services/iap_service.dart';
import '../services/streak_service.dart';
import '../services/premium_service.dart';
import '../services/theme_service.dart';
import '../services/analytics_service.dart';
import '../services/home_widget_service.dart';
import '../services/referral_service.dart';
import '../services/locale_service.dart';
import '../services/task_localizer.dart';
import '../controllers/home_controller.dart';
import '../controllers/home_calendar_controller.dart';
import '../app_strings.dart';
import '../theme/home_card_style.dart';
import '../theme/reward_colors.dart';
import '../theme/task_category_style.dart';
import 'task_add_sheet.dart';
import 'premium_perks_sheet.dart';
import 'premium_purchase_sheet.dart';
import 'profile_screen.dart';
import 'package:sparkio/screens/stats_screen.dart';
import 'badges_screen.dart';
import 'focus_screen.dart';
import '../widgets/banner_ad_bar.dart';
import '../widgets/streak_share_card.dart';
import '../widgets/home_badge_unlock_overlay.dart';
import '../widgets/home_skeleton.dart';
import '../widgets/daily_energy_cards.dart';
import '../services/daily_energy.dart';
import '../widgets/spark_particles_background.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_personalization_sliver.dart';
import '../widgets/home_header_sliver.dart';
import '../widgets/home_flow_mode_sliver.dart';
import '../widgets/home_plan_preview_sliver.dart';
import '../widgets/home_debug_timer_sliver.dart';
import '../widgets/home_pool_error_sliver.dart';
import '../widgets/home_all_done_sliver.dart';
import '../widgets/weekly_plan_sheet.dart';
import '../widgets/weekly_review_share_card.dart';
import '../widgets/spark_ui.dart';
part 'home_screen_methods.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final bool _showDebugTools = const bool.fromEnvironment(
    'SHOW_DEBUG_TOOLS',
    defaultValue: false,
  );
  final bool _showLegacyHomeExtras = false;
  static const int _badgeGoalCount = 10;

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ScrollController _homeScrollController = ScrollController();
  static final Uri _instagramUri = Uri.parse(
    'https://www.instagram.com/sparkio.app/',
  );
  final _repo = TaskRepository();
  late final _completionWriter = TaskCompletionWriter(_repo);
  final _engine = TaskEngine();
  final _premium = PremiumService.instance;
  final _referral = ReferralService.instance;
  final _adService = AdService.instance;
  final _notifications = NotificationService.instance;
  final InAppReview _inAppReview = InAppReview.instance;
  late final HomeController _controller = HomeController(
    repo: _repo,
    engine: _engine,
    premium: _premium,
    adService: _adService,
    notifications: _notifications,
  );
  final GlobalKey _sharePreviewKey = GlobalKey();

  bool _loading = true;
  bool _calendarLoading = false;
  DateTime? _completionStartedAt;
  Future<void> _completionFeedbackTail = Future<void>.value();
  String? _activeTimerDateKey;
  late final HomeCalendarController<VoidCallback> _calendar =
      HomeCalendarController<VoidCallback>(
        load: _loadCalendarState,
        apply: (commit) => commit(),
        onLoading: (loading) {
          if (mounted) _updateState(() => _calendarLoading = loading);
        },
        onError: (_) {
          if (mounted) {
            _showSnack(
              context.l10n.tr(
                'Daily tasks could not be refreshed. Please try again.',
              ),
            );
          }
        },
      );
  bool _refreshing = false;
  int? _checkedInMood;
  bool _moodCheckInSaving = false;
  int? _yesterdayMood;
  bool _lightDayActive = false;
  bool _lightDayDeclined = false;
  bool _energyChoiceSaving = false;

  /// The extra task's assignment, '' if declined, null while undecided.
  String? _energyBoost;
  static const int _maxRefreshPerDay = 2;
  static const int _maxSkipsPerDay = 2;
  bool _rewardBusy = false;
  bool _poolErrorShown = false;
  bool _debugInstantComplete = false;
  bool _ratePromptOpen = false;
  bool _endDrawerOpen = false;
  String? _poolError;

  List<Task> _today = [];
  OnboardingFirstSelection? _onboardingFirstSelection;
  Map<String, bool> _completed = {};
  String? _allDoneShownKey;

  int _streak = 0;
  int _todayCompleted = 0;
  Map<String, int> _dailySparkHistory = {};
  int _taskCelebrationSerial = 0;
  int _totalSparksLit = 0;
  String? _lastCompletedTaskTitle;
  bool _reminderEnabled = false;
  bool _premiumActive = false;
  DateTime? _premiumUntil;
  // ignore: unused_field
  DateTime? _noAdsUntil;
  int _dailyAddCount = 0;
  int _adaptiveDifficultyDelta = 0;
  int _earnedBadgesCount = 0;
  int _totalXp = 0;
  int _level = 1;
  int _xpInLevel = 0;
  int _xpToNextLevel = 40;
  String _profileName = '';
  String? _profileAvatar;
  String _weeklyWeekKey = '';
  Map<String, int> _weeklyTargets = {};
  Map<String, int> _weeklyDone = {};
  ActiveChallenge? _activeChallenge;
  Set<String> _dismissedNudgesToday = <String>{};
  String? _coachMorningIntentionToday;
  bool _coachEveningReviewDoneToday = false;
  String _weeklyReviewShownWeek = '';
  Task? _streakRescueTask;
  int _streakRescueMissedDays = 0;
  String _customCategory = 'mind';
  String _customDifficulty = 'easy';
  int _customDuration = 5;
  Task? _activeTimerTask;
  Duration _activeTimerRemaining = Duration.zero;
  bool _activeTimerFinished = false;
  bool _activeTimerPaused = false;
  FocusSession? _resumableFocusSession;
  Timer? _focusResumeTicker;
  bool _awaitingSecondAction = false;
  String? _pendingCompletionChainId;
  String? _pendingCompletionTaskId;
  DateTime? _pendingCompletionAt;
  int _pendingCompletionDoneCount = 0;
  Timer? _activeTimerTicker;
  Timer? _premiumTicker;
  bool _flowModeEnabled = false;
  String? _flowAssignmentId;
  String? _suggestedStepAssignmentId;
  bool _flowMomentumPrompt = false;
  late AnimationController _ambientBlob1Ctrl;
  late AnimationController _ambientBlob2Ctrl;
  late final VoidCallback _localeListener = _handleLocaleChanged;
  late final VoidCallback _premiumListener = _handlePremiumPurchased;

  @override
  void initState() {
    super.initState();
    LocaleService.instance.locale.addListener(_localeListener);
    IapService.instance.premiumRevision.addListener(_premiumListener);
    _ambientBlob1Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat(reverse: true);
    _ambientBlob2Ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat(reverse: true);
    _startPremiumTicker();
    _bootstrap();
  }

  @override
  void dispose() {
    _calendar.dispose();
    LocaleService.instance.locale.removeListener(_localeListener);
    IapService.instance.premiumRevision.removeListener(_premiumListener);
    _homeScrollController.dispose();
    _activeTimerTicker?.cancel();
    _focusResumeTicker?.cancel();
    _premiumTicker?.cancel();
    _ambientBlob1Ctrl.dispose();
    _ambientBlob2Ctrl.dispose();
    super.dispose();
  }

  // Helper method to allow extensions to update state
  void _updateState(void Function() fn) {
    setState(fn);
  }

  /// A purchase or renewal was verified, possibly while Home was in use.
  Future<void> _handlePremiumPurchased() async {
    final status = await _controller.loadPremiumStatus();
    if (!mounted) return;
    _updateState(() {
      _premiumActive = status.premiumActive;
      _premiumUntil = status.premiumUntil;
      _noAdsUntil = status.noAdsUntil;
    });
    await _syncPremiumTopics(_premiumActive);
  }

  Future<void> _handleLocaleChanged() async {
    final localizedToday = _repo.localizeTasksForCurrentLocale(_today);
    final localizedTimerTask = _activeTimerTask == null
        ? null
        : _repo.localizeTasksForCurrentLocale([_activeTimerTask!]).first;
    final localizedLastTitle = _lastCompletedTaskTitle == null
        ? null
        : _repo.localizeTaskTitleForCurrentLocale(_lastCompletedTaskTitle!);

    if (!mounted) return;
    _updateState(() {
      _today = localizedToday;
      _activeTimerTask = localizedTimerTask;
      _lastCompletedTaskTitle = localizedLastTitle;
    });
    await _repo.saveSelectedTasks(localizedToday);
    // The scheduled reminder keeps the text it was created with.
    if (_reminderEnabled) await _controller.applyReminderEnabled(true);
  }

  int _onboardingTaskPriority(Task a, Task b) {
    final preferredId = _onboardingFirstSelection?.preferredTaskFor(
      _today,
      _calendar.loadedPeriod?.dayKey,
    );
    if (preferredId == null) return 0;
    return (a.id == preferredId ? 0 : 1).compareTo(b.id == preferredId ? 0 : 1);
  }

  Task? _resolveNextPendingTask() {
    final pending = _today.where((task) => _completed[task.id] != true).toList()
      ..sort((a, b) {
        final priority = _onboardingTaskPriority(a, b);
        if (priority != 0) return priority;
        final durationCompare = a.totalDurationSeconds.compareTo(
          b.totalDurationSeconds,
        );
        if (durationCompare != 0) return durationCompare;
        return a.title.toLowerCase().compareTo(b.title.toLowerCase());
      });
    if (pending.isEmpty) return null;
    return pending.first;
  }

  Future<void> _suggestAnotherStep(Task current) async {
    final dayKey = _calendar.loadedPeriod?.dayKey;
    await _runCalendarAction(dayKey, (_) async {
      if (!mounted ||
          _activeTimerTask != null ||
          current.assignmentId == null ||
          !_today.any((task) => identical(task, current))) {
        return;
      }
      // Rotate the displayed assignment within today's existing pending list.
      final pending = _today.where((task) =>
          task.assignmentId != null && _completed[task.id] != true).toList();
      final index = pending.indexWhere((task) => task.hasSameAssignment(current));
      if (index < 0 || pending.length < 2) return;
      final next = pending[(index + 1) % pending.length];
      _updateState(() {
        _suggestedStepAssignmentId = next.assignmentId;
        if (_flowModeEnabled) _flowAssignmentId = next.assignmentId;
      });
    });
  }

  void _enterFlowMode(Task task) {
    _updateState(() {
      _flowModeEnabled = true;
      _flowAssignmentId = task.assignmentId;
      _flowMomentumPrompt = false;
    });
  }

  Future<void> _handleFlowPrimaryAction(Task task) async {
    if (_flowMomentumPrompt) {
      _updateState(() {
        _flowMomentumPrompt = false;
        _flowAssignmentId = task.assignmentId;
      });
      await _toggle(task);
      return;
    }
    final isActiveTask = task.hasSameAssignment(_activeTimerTask);
    if (isActiveTask && _activeTimerFinished) {
      final completed = await _completeFinishedTimerFromNudge();
      if (!mounted || !completed) return;
      final nextTask = _resolveNextPendingTask();
      _updateState(() {
        if (nextTask == null) {
          _flowModeEnabled = false;
          _flowAssignmentId = null;
          _flowMomentumPrompt = false;
        } else {
          _flowAssignmentId = nextTask.assignmentId;
          _flowMomentumPrompt = true;
        }
      });
      return;
    }
    if (isActiveTask && _activeTimerPaused) {
      await _resumeTaskTimer(task);
      return;
    }
    if (isActiveTask) return;
    _updateState(() => _flowAssignmentId = task.assignmentId);
    await _toggle(task);
  }

  Future<void> _toggleFlowTimerPause(Task task) async {
    if (!task.hasSameAssignment(_activeTimerTask) || _activeTimerFinished) return;
    if (_activeTimerPaused) {
      await _resumeTaskTimer(task);
    } else {
      await _pauseTaskTimer(task);
    }
  }

  Future<void> _endFlowTimer(Task task) async {
    await _runCalendarAction(_activeTimerDateKey, (_) async {
      if (!task.hasSameAssignment(_activeTimerTask)) return;
      await _cancelTaskTimer(task);
      if (mounted) _updateState(() => _flowMomentumPrompt = false);
    });
  }

  void _finishFlowForToday() {
    _updateState(() {
      _flowModeEnabled = false;
      _flowAssignmentId = null;
      _flowMomentumPrompt = false;
      _awaitingSecondAction = false;
      _pendingCompletionChainId = null;
      _pendingCompletionTaskId = null;
      _pendingCompletionAt = null;
      _pendingCompletionDoneCount = 0;
    });
  }

  Future<void> _startFlowFromHome(Task task) async {
    final dayKey = _calendar.loadedPeriod?.dayKey;
    await _calendar.check();
    if (!mounted ||
        !_calendar.isCurrent ||
        dayKey != _calendar.loadedPeriod?.dayKey ||
        task.assignmentId == null ||
        !_today.any((item) => identical(item, task))) {
      return;
    }
    _focusResumeTicker?.cancel();
    final result = await Navigator.push<FocusSessionResult>(
      context,
      MaterialPageRoute(
        builder: (_) => FocusScreen(task: task, sessionDateKey: dayKey),
      ),
    );
    if (!mounted) return;
    if (result != null &&
        result.completed && result.assignmentId == task.assignmentId) {
      await _completeCalendarTask(task, dateKey: result.dateKey);
    } else {
      await _calendar.check();
    }
    if (mounted) await _refreshResumableFocusSession();
  }

  Future<void> _completeFlowTaskAfterTimer(Task task) async {
    if (!_flowModeEnabled) return;
    final completed = await _completeCalendarTask(
      task,
      dateKey: _activeTimerDateKey,
    );
    if (!completed.isCommitted || !_calendar.isCurrent) return;
    if (!mounted) return;
    final nextTask = _resolveNextPendingTask();
    _updateState(() {
      if (nextTask == null) {
        _flowModeEnabled = false;
        _flowAssignmentId = null;
        _flowMomentumPrompt = false;
      } else {
        _flowAssignmentId = nextTask.assignmentId;
        _flowMomentumPrompt = true;
      }
    });
  }

  void _startPremiumTicker() {
    _premiumTicker?.cancel();
    _premiumTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_premiumUntil == null) return;
      final now = DateTime.now();
      final stillActive = _premiumUntil!.isAfter(now);
      if (!stillActive && _premiumActive) {
        unawaited(
          AnalyticsService.instance.logEvent(
            'premium_expired',
            params: {'source': 'timer'},
          ),
        );
        _updateState(() {
          _premiumActive = false;
          _premiumUntil = null;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final shownDayKey = _calendar.loadedPeriod?.dayKey;
    final doneCount = _today.where((t) => _completed[t.id] == true).length;
    final completedTodayCount = max(doneCount, _todayCompleted);
    final weeklyDoneTotal = _weeklyDoneTotal();
    final weeklyTargetTotal = _weeklyTargetTotal();
    final remainingCount = _today.where((t) => _completed[t.id] != true).length;
    final dayGoal = _shownGoal();
    int byShortDuration(Task a, Task b) {
      final durationCompare = a.totalDurationSeconds.compareTo(
        b.totalDurationSeconds,
      );
      if (durationCompare != 0) return durationCompare;
      return a.title.toLowerCase().compareTo(b.title.toLowerCase());
    }

    final pendingTasks =
        _today.where((task) => _completed[task.id] != true).toList()
          ..sort((a, b) {
            final priority = _onboardingTaskPriority(a, b);
            return priority != 0 ? priority : byShortDuration(a, b);
          });
    final completedTasks =
        _today.where((task) => _completed[task.id] == true).toList()
          ..sort(byShortDuration);
    final orderedTodayTasks = <Task>[...pendingTasks, ...completedTasks];
    Task? nextSparkTask;
    for (final task in orderedTodayTasks) {
      if (_completed[task.id] != true) {
        nextSparkTask = task;
        break;
      }
    }
    Task? heroTask;
    if (_activeTimerTask != null && _completed[_activeTimerTask!.id] != true) {
      for (final task in orderedTodayTasks) {
        if (task.hasSameAssignment(_activeTimerTask)) {
          heroTask = task;
          break;
        }
      }
    }
    final focusSession = _resumableFocusSession;
    if (heroTask == null &&
        focusSession != null &&
        focusSession.dateKey == _calendar.loadedPeriod?.dayKey &&
        _calendar.isCurrent) {
      for (final task in pendingTasks) {
        if (task.assignmentId != null &&
            task.assignmentId == focusSession.assignmentId &&
            task.id == focusSession.taskId) {
          heroTask = task;
          break;
        }
      }
    }
    if (heroTask == null && _suggestedStepAssignmentId != null) {
      for (final task in pendingTasks) {
        if (task.assignmentId == _suggestedStepAssignmentId) {
          heroTask = task;
          break;
        }
      }
    }
    if (heroTask == null && _flowModeEnabled) {
      if (_flowAssignmentId != null) {
        for (final task in orderedTodayTasks) {
          if (task.assignmentId == _flowAssignmentId && _completed[task.id] != true) {
            heroTask = task;
            break;
          }
        }
      }
      heroTask ??= nextSparkTask;
    }
    heroTask ??= nextSparkTask;
    final heroTaskHasTimer =
        heroTask != null &&
        heroTask.hasSameAssignment(_activeTimerTask) &&
        _completed[heroTask.id] != true;
    final heroTaskHasFocusSession =
        !heroTaskHasTimer &&
        heroTask != null &&
        focusSession != null &&
        focusSession.assignmentId != null &&
        heroTask.assignmentId == focusSession.assignmentId &&
        heroTask.id == focusSession.taskId &&
        focusSession.dateKey == _calendar.loadedPeriod?.dayKey &&
        _calendar.isCurrent;
    final focusRemaining = heroTaskHasFocusSession
        ? Duration(seconds: focusSession.remainingAt(DateTime.now()))
        : Duration.zero;
    // A running optional task stays visible after a light day's goal is met.
    final allDone =
        _today.isNotEmpty &&
        (remainingCount == 0 ||
            (doneCount >= dayGoal &&
                !heroTaskHasTimer &&
                !heroTaskHasFocusSession));
    final laterTasks = allDone || heroTask == null
        ? pendingTasks
        : pendingTasks
              .where((task) => !task.hasSameAssignment(heroTask))
              .toList();
    final showLaterTasks =
        _today.isNotEmpty && (!allDone || laterTasks.isNotEmpty);
    final heroRemaining = heroTaskHasFocusSession
        ? focusRemaining
        : _activeTimerRemaining;
    final heroTaskTimerFinished = heroTaskHasFocusSession
        ? focusRemaining == Duration.zero
        : heroTaskHasTimer && _activeTimerFinished;
    final heroTaskIsActive = heroTaskHasFocusSession
        ? !focusSession.isPaused && !heroTaskTimerFinished
        : heroTaskHasTimer && !_activeTimerPaused && !_activeTimerFinished;
    final heroTaskIsPaused = heroTaskHasFocusSession
        ? focusSession.isPaused && !heroTaskTimerFinished
        : heroTaskHasTimer && _activeTimerPaused && !_activeTimerFinished;
    final heroTimerProgress = (heroTaskHasTimer || heroTaskHasFocusSession)
        ? (() {
            final total = heroTask!.totalDurationSeconds.clamp(1, 360000);
            final remaining = heroRemaining.inSeconds.clamp(0, total);
            return (1 - (remaining / total)).clamp(0.0, 1.0).toDouble();
          })()
        : null;
    final isDark = theme.brightness == Brightness.dark;
    final homeBaseBackground = isDark
        ? const Color(0xFF030508)
        : scheme.background;
    final bottomRightAmbient = const Color(0xFFB7A2DF)
        .withOpacity(isDark ? 0.06 : 0.12);
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: homeBaseBackground,
      endDrawer: _buildEndDrawer(),
      bottomNavigationBar: !_loading && !_endDrawerOpen
          ? BannerAdBar(onOpenRemoveAds: _openSubscribeSheet)
          : null,
      onEndDrawerChanged: (isOpen) {
        if (_endDrawerOpen == isOpen || !mounted) return;
        setState(() => _endDrawerOpen = isOpen);
      },
      body: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.alphaBlend(
                        const Color(0xFFC4B5FD)
                            .withOpacity(isDark ? 0.12 : 0.36),
                        homeBaseBackground,
                      ),
                      Color.alphaBlend(
                        const Color(0xFFDDD6FE)
                            .withOpacity(isDark ? 0.04 : 0.10),
                        homeBaseBackground,
                      ),
                      Color.alphaBlend(
                        const Color(0xFFE6D8F5)
                            .withOpacity(isDark ? 0.08 : 0.24),
                        homeBaseBackground,
                      ),
                    ],
                    stops: const [0, 0.55, 1],
                  ),
                ),
              ),
            ),
          ),
          // Animated ambient glow blobs — sinematik derinlik
          Positioned(
            left: -90,
            top: -70,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientBlob1Ctrl,
                builder: (context, _) => Opacity(
                  opacity: 0.07 + 0.05 * _ambientBlob1Ctrl.value,
                  child: Container(
                    width: 340,
                    height: 340,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0xFF7B6FFF), Colors.transparent],
                        stops: [0.0, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: -100,
            top: 260,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _ambientBlob2Ctrl,
                builder: (context, _) => Opacity(
                  opacity: 0.05 + 0.04 * _ambientBlob2Ctrl.value,
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [Color(0xFFB7A2DF), Colors.transparent],
                        stops: [0.0, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (!_lightDayActive && _streak >= 5)
            Positioned.fill(
              child: IgnorePointer(
                child: SparkParticlesBackground(streak: _streak),
              ),
            ),
          Positioned(
            right: -152,
            bottom: -156,
            child: IgnorePointer(
              child: ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  width: 380,
                  height: 380,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [bottomRightAmbient, Colors.transparent],
                      stops: const [0.0, 0.5],
                    ),
                  ),
                ),
              ),
            ),
          ),
          (_loading || _calendarLoading)
              ? const HomeSkeleton()
              : CustomScrollView(
                  controller: _homeScrollController,
                  slivers: [
                    HomeAppBar(
                      userName: _profileName,
                      isDark: isDark,
                      streak: _streak,
                      level: _level,
                      levelProgress: _xpToNextLevel <= 0
                          ? 0
                          : (_xpInLevel / _xpToNextLevel)
                                .clamp(0.0, 1.0)
                                .toDouble(),
                      onOpenProfile: _openProfileScreen,
                      onOpenStats: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StatsScreen(currentLevel: _level),
                        ),
                      ),
                      onOpenMenu: () =>
                          _scaffoldKey.currentState?.openEndDrawer(),
                    ),
                    HomePersonalizationSliver(
                      selectedMood: _checkedInMood,
                      onSelectMood: _moodCheckInSaving || !_calendar.isCurrent
                          ? null
                          : (mood) => unawaited(
                              _recordMoodCheckIn(mood, shownDayKey),
                            ),
                    ),
                    if (_lightDayActive)
                      SliverToBoxAdapter(
                        child: LightDayActiveCard(
                          goalMet: doneCount >= dayGoal,
                          onRevert: _energyChoiceSaving || !_calendar.isCurrent
                              ? null
                              : () => unawaited(_endLightDay(shownDayKey)),
                        ),
                      )
                    else if (LightDay.shouldOffer(
                      todayMood: _checkedInMood,
                      yesterdayMood: _yesterdayMood,
                      active: _lightDayActive,
                      declined: _lightDayDeclined,
                      completedToday: completedTodayCount,
                      pendingCount: remainingCount,
                    ))
                      SliverToBoxAdapter(
                        child: LightDayOfferCard(
                          afterRoughYesterday: _checkedInMood == null,
                          hasStreak: _streak > 0,
                          onAccept: _energyChoiceSaving || !_calendar.isCurrent
                              ? null
                              : () => unawaited(_startLightDay(shownDayKey)),
                          onDecline: _energyChoiceSaving || !_calendar.isCurrent
                              ? null
                              : () => unawaited(_declineLightDay(shownDayKey)),
                        ),
                      ),
                    if (EnergyBoost.shouldOffer(
                      todayMood: _checkedInMood,
                      decided: _energyBoost != null,
                      lightDay: _lightDayActive,
                      taskCount: _today.length,
                    ))
                      SliverToBoxAdapter(
                        child: EnergyBoostCard(
                          onAccept: _energyChoiceSaving || !_calendar.isCurrent
                              ? null
                              : () => unawaited(_addEnergyBoost(shownDayKey)),
                          onDecline: _energyChoiceSaving || !_calendar.isCurrent
                              ? null
                              : () => unawaited(
                                  _declineEnergyBoost(shownDayKey),
                                ),
                        ),
                      ),
                    if (allDone)
                      HomeAllDoneSliver(
                        streakCount: _streak,
                        hardDay: isLowMood(_checkedInMood),
                      )
                    else
                      HomeFlowModeSliver(
                        task: heroTask,
                        completedTodayCount: completedTodayCount,
                        dailyGoalCount: _today.isEmpty
                            ? 3
                            : max(dayGoal, completedTodayCount),
                        latestWinTitle: _lastCompletedTaskTitle,
                        weeklyDoneCount: weeklyDoneTotal,
                        weeklyTargetCount: weeklyTargetTotal,
                        timerRunning: heroTaskIsActive,
                        timerPaused: heroTaskIsPaused,
                        timerFinished: heroTaskTimerFinished,
                        focusSessionAvailable: heroTaskHasFocusSession,
                        onSuggestAnother: heroTask != null &&
                                heroTask.assignmentId != null &&
                                !heroTaskHasTimer &&
                                !heroTaskHasFocusSession &&
                                !_flowMomentumPrompt &&
                                pendingTasks.where((task) =>
                                    task.assignmentId != null).length > 1
                            ? () => unawaited(_suggestAnotherStep(heroTask!))
                            : null,
                        timerRemaining: heroTaskHasTimer || heroTaskHasFocusSession
                            ? heroRemaining
                            : null,
                        showMomentumPrompt:
                            !heroTaskHasFocusSession &&
                            _flowModeEnabled &&
                            _flowMomentumPrompt &&
                            heroTask != null &&
                            heroTask.assignmentId == _flowAssignmentId,
                        onPauseAction:
                            heroTaskHasTimer && !heroTaskTimerFinished
                            ? () => _toggleFlowTimerPause(heroTask!)
                            : null,
                        onEndAction: heroTaskHasTimer && !heroTaskTimerFinished
                            ? () => _endFlowTimer(heroTask!)
                            : null,
                        onDoneForToday: _flowModeEnabled && _flowMomentumPrompt
                            ? _finishFlowForToday
                            : null,
                        onPrimaryAction: heroTaskHasFocusSession
                            ? () => _startFlowFromHome(heroTask!)
                            : _flowModeEnabled
                            ? (heroTask == null
                                  ? null
                                  : heroTaskTimerFinished
                                  ? () => unawaited(
                                      _completeFinishedTimerFromNudge(),
                                    )
                                  : heroTaskIsPaused
                                  ? () => unawaited(_resumeTaskTimer(heroTask!))
                                  : heroTaskIsActive
                                  ? null
                                  : () => _handleFlowPrimaryAction(heroTask!))
                            : (heroTask == null
                                  ? null
                                  : heroTaskTimerFinished
                                  ? () => unawaited(
                                      _completeFinishedTimerFromNudge(),
                                    )
                                  : heroTaskIsPaused
                                  ? () => unawaited(_resumeTaskTimer(heroTask!))
                                  : heroTaskIsActive
                                  ? null
                                  : () => _startFlowFromHome(heroTask!)),
                      ),
                    if (!allDone)
                      const SliverToBoxAdapter(
                        child: SizedBox(height: HomeCardStyle.gap),
                      ),
                    HomeHeaderSliver(
                      key: const ValueKey('home-progress'),
                      doneCount: completedTodayCount,
                      totalCount: dayGoal,
                      streakCount: _streak,
                      weeklyDoneCount: weeklyDoneTotal,
                      weeklyTotalCount: weeklyTargetTotal,
                      dayKey: shownDayKey ?? '',
                      dailyCompletions: _dailySparkHistory,
                      celebration: _taskCelebrationSerial,
                      level: _level,
                      xpInLevel: _xpInLevel,
                      xpToNextLevel: _xpToNextLevel,
                      syncedProgress: heroTaskHasTimer || heroTaskHasFocusSession
                          ? heroTimerProgress
                          : null,
                      onShare: _openShareSheet,
                      onOpenWeekly: () => unawaited(_openWeeklyPlanSheet()),
                      onStartFirstSpark: nextSparkTask == null
                          ? null
                          : () => _enterFlowMode(nextSparkTask!),
                      hasPendingSpark: nextSparkTask != null,
                      showAction: false,
                    ),
                    if (showLaterTasks)
                      const SliverToBoxAdapter(
                        child: SizedBox(height: HomeCardStyle.gap),
                      ),
                    if (showLaterTasks)
                      HomePlanPreviewSliver(
                        laterTasks: laterTasks,
                        optional: _lightDayActive,
                        onTap: () => unawaited(
                          _openTodayPlanSheet(
                            doneTasks: completedTasks,
                            nextTask: allDone ? null : heroTask,
                            laterTasks: laterTasks,
                          ),
                        ),
                      ),
                    if (_showLegacyHomeExtras) ...[
                      _buildInAppNudgesSliver(),
                      _buildStreakRescuePlanSliver(),
                      if (_showDebugTools && kDebugMode)
                        HomeDebugTimerSliver(
                          onPressed: _sendTaskTimerTest,
                          onAddThreeTasks: _debugAddThreeTasks,
                          instantEnabled: _debugInstantComplete,
                          onToggleInstant: (v) =>
                              _updateState(() => _debugInstantComplete = v),
                        ),
                      if (_poolError != null)
                        HomePoolErrorSliver(
                          message: LocaleService.instance.tr(_poolError!),
                          onRetry: _retryLoadPool,
                        ),
                      _buildEndOfDayReviewSliver(),
                    ],
                    SliverToBoxAdapter(
                      child: SizedBox(
                        height: HomeCardStyle.gap +
                            MediaQuery.paddingOf(context).bottom,
                      ),
                    ),
                  ],
                ),
        ],
      ),
    );
  }
}

enum _RefreshChoice { rewarded, premium, cancel }

enum _SkipChoice { rewarded, premium, cancel }

enum _WeeklyReviewChoice { applySuggestion, later }
