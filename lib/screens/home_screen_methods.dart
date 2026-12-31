part of 'home_screen.dart';

String _tr(String key, [Map<String, Object> values = const {}]) =>
    LocaleService.instance.tr(key, values);

extension _HomeScreenStateMethods on _HomeScreenState {
  String _todayKey() => _controller.todayKey(_completionStartedAt);

  Future<bool> _runCalendarAction(
    String? dayKey,
    Future<void> Function(DateTime startedAt) action,
  ) async {
    try {
      return await _calendar.runForDay(dayKey, action);
    } catch (_) {
      if (mounted) {
        _showSnack(
          context.l10n.tr(
            'Daily tasks could not be refreshed. Please try again.',
          ),
        );
      }
      return false;
    }
  }

  Future<VoidCallback> _loadCalendarState(LocalCalendarPeriod period) async {
    // Stop the old inline timer before any new-day data is published.
    final oldTimer = _activeTimerTask;
    final sameDayTimer =
        oldTimer != null && _activeTimerDateKey == period.dayKey;
    if (!sameDayTimer) {
      _activeTimerTicker?.cancel();
      if (oldTimer != null) await _cancelTaskTimer(oldTimer);
    }
    final state = await _controller.loadCalendar(
      period: period,
      premiumActive: _premiumActive,
    );
    final focusSession = await _readResumableFocusSession(
      state.today,
      state.completed,
      period.dayKey,
    );
    final streak = await _repo.getVisibleStreak();
    final dismissed = await _repo.getDismissedInAppNudges(period.dayKey);
    final morning = await _repo.getCoachMorningIntention(period.dayKey);
    final evening = await _repo.getCoachEveningReviewDone(period.dayKey);
    final lastCompleted = await _repo.getLastCompletedTask();
    final lightDay = await _repo.getLightDayDate();
    final declined = await _repo.getLightDayDeclinedDate();
    final day = DateTime.parse(period.dayKey);
    final yesterdayKey = _controller.todayKey(
      DateTime(day.year, day.month, day.day - 1),
    );
    final moodHistory = await _repo.getMoodHistory();
    final yesterdayMood = moodHistory[yesterdayKey];
    final dailySparkHistory = await _repo.getDailyHistory(days: 7);
    final done = _filterWeeklyDoneByTargets(
      done: state.weeklyDone,
      targets: state.weeklyTargets,
    );
    return () {
      if (!mounted) return;
      _updateState(() {
        _today = state.today;
        _checkedInMood = moodHistory[period.dayKey];
        _resumableFocusSession = focusSession;
        _onboardingFirstSelection = state.onboardingFirstSelection;
        _completed = {
          for (final task in state.today)
            task.id: state.completed[task.id] ?? false,
        };
        _todayCompleted = state.todayCompleted;
        _dailySparkHistory = dailySparkHistory;
        _dailyAddCount = state.dailyAddCount;
        _adaptiveDifficultyDelta = state.adaptivePlan.difficultyDelta;
        _weeklyWeekKey = period.weekKey;
        _weeklyTargets = state.weeklyTargets;
        _weeklyDone = done;
        _poolError = state.poolError;
        _refreshing = false;
        _streak = streak;
        _dismissedNudgesToday = dismissed;
        _coachMorningIntentionToday = morning;
        _coachEveningReviewDoneToday = evening;
        _lastCompletedTaskTitle = lastCompleted?.dateKey == period.dayKey
            ? _repo.localizeTaskTitleForCurrentLocale(lastCompleted!.title)
            : null;
        _yesterdayMood = yesterdayMood;
        _lightDayActive = lightDay == period.dayKey;
        _lightDayDeclined = declined == period.dayKey;
        _streakRescueTask = null;
        _streakRescueMissedDays = 0;
        _allDoneShownKey = null;
        if (!sameDayTimer) {
          _flowModeEnabled = false;
          _flowAssignmentId = null;
          _flowMomentumPrompt = false;
        }
        _awaitingSecondAction = false;
        _pendingCompletionChainId = null;
        _pendingCompletionTaskId = null;
        _pendingCompletionAt = null;
        _pendingCompletionDoneCount = 0;
      });
      _startFocusResumeTicker();
      if (sameDayTimer && !_activeTimerPaused) {
        unawaited(
          _runCalendarAction(
            period.dayKey,
            (_) => _restoreActiveTimerIfNeeded(),
          ),
        );
      }
      unawaited(_syncHomeWidgetSnapshot());
    };
  }

  Future<TaskCompletionResult> _completeCalendarTask(
    Task task, {
    required String? dateKey,
  }) async {
    final feedback = <Future<void> Function()>[];
    var result = const TaskCompletionResult.rejected(
      TaskCompletionRejection.unavailable,
    );
    try {
      final accepted = await _calendar.runForDay(dateKey, (startedAt) async {
        if (!mounted) return;
        if (_completed[task.id] == true) {
          result = const TaskCompletionResult.alreadyCompleted();
          return;
        }
        if (!_today.any((item) => item.hasSameAssignment(task))) {
          result = const TaskCompletionResult.rejected(
            TaskCompletionRejection.taskNotInDay,
          );
          return;
        }
        final request = TaskCompletionRequest(
          task: task,
          dateKey: dateKey!,
          startedAt: startedAt,
          todayTaskIds: _today.map((item) => item.id),
          todayAssignmentIds: _today
              .map((item) => item.assignmentId)
              .whereType<String>(),
          completed: _completed,
          xpReward: _taskXpReward(task),
          categoryWeeklyTarget: _weeklyTargets[task.category] ?? 0,
          currentStreak: _streak,
          allDoneAlreadyHandled: _allDoneShownKey == dateKey,
          clearInlineTimer: task.hasSameAssignment(_activeTimerTask),
          dailyGoal: _lightDayActive ? _dailyGoal() : null,
        );
        _completionStartedAt = startedAt;
        try {
          // Keep the existing early guard. A partial failure must not invite
          // a blind second increment of rewards already written.
          _updateState(() => _completed[task.id] = true);
          result = await _completionWriter.write(request);
          if (result.allDoneHandled) _allDoneShownKey = request.dateKey;

          // The persistent timer removal belongs to the writer. Notification
          // cleanup and view updates cannot change its explicit result.
          if (result.inlineTimerCleared) {
            try {
              await _finishRecordedTaskTimer(task);
            } catch (error) {
              _log('Recorded timer presentation cleanup failed: $error');
            }
          }
          if (result.status == TaskCompletionStatus.failed) {
            // Stop runForDay's subsequent reload just as a failed write did
            // before extraction. The caller still receives the typed result.
            Error.throwWithStackTrace(result.error!, result.stackTrace!);
          }
          if (result.isCommitted) {
            try {
              feedback.addAll(
                _applyRecordedTask(
                  task,
                  result.commit!,
                  completedFromTimer: request.clearInlineTimer,
                  xpReward: request.xpReward,
                ),
              );
            } catch (error) {
              _log('Recorded completion view update failed: $error');
            }
          }
        } finally {
          _completionStartedAt = null;
        }
      });
      if (!accepted) {
        result = const TaskCompletionResult.rejected(
          TaskCompletionRejection.differentDay,
        );
        if (mounted) {
          _showSnack(
            context.l10n.tr(
              'This session belongs to a different day and was not counted today.',
            ),
          );
        }
      }
    } catch (error, stackTrace) {
      // A post-write calendar/UI failure must never replace a committed result.
      if (!result.isCommitted &&
          result.status != TaskCompletionStatus.failed &&
          result.status != TaskCompletionStatus.alreadyCompleted) {
        result = TaskCompletionResult.failed(
          step: TaskCompletionStep.calendar,
          error: error,
          stackTrace: stackTrace,
        );
      }
      _log(
        'Completion outcome=${result.status} step=${result.failedStep} '
        'kind=${result.failureKind}: $error',
      );
      try {
        if (mounted) {
          _showSnack(
            context.l10n.tr(
              result.isCommitted
                  ? 'Task saved, but daily tasks could not be refreshed.'
                  : result.status == TaskCompletionStatus.failed &&
                        result.failedStep != TaskCompletionStep.calendar
                  ? 'Completion could not be fully saved. Some progress may already be recorded.'
                  : 'Daily tasks could not be refreshed. Please try again.',
            ),
          );
        }
      } catch (feedbackError) {
        _log('Completion error notice failed: $feedbackError');
      }
    }
    if (result.isCommitted) {
      await _enqueueCompletionFeedback(feedback, dateKey: dateKey);
    }
    if (result.status != TaskCompletionStatus.failed) {
      unawaited(_calendar.check());
    }
    return result;
  }

  bool _canShowCompletionFeedback(String? dateKey) =>
      mounted &&
      _calendar.isCurrent &&
      dateKey == _calendar.loadedPeriod?.dayKey;

  Future<void> _enqueueCompletionFeedback(
    List<Future<void> Function()> feedback, {
    required String? dateKey,
  }) {
    // Separate from the calendar/write lock, and shared across completions so
    // feedback from two successful tasks cannot open overlapping dialogs.
    final next = _completionFeedbackTail.then<void>((_) async {
      for (final show in feedback) {
        if (!_canShowCompletionFeedback(dateKey)) break;
        try {
          await show();
        } catch (error) {
          // This task is already recorded. Skip only the failed feedback;
          // never repeat its progress/XP writes to recover a UI failure.
          _log('Completion feedback failed: $error');
        }
      }
    });
    _completionFeedbackTail = next;
    return next;
  }

  Future<
    ({
      bool isFirstOpen,
      bool day1Retained,
      bool day7Retained,
      int daysSinceInstall,
    })
  >
  _registerOpenForFunnelCompat() async {
    try {
      final dynamic repo = _repo;
      final dynamic state = await repo.registerOpenForFunnel();
      return (
        isFirstOpen: state.isFirstOpen == true,
        day1Retained: state.day1Retained == true,
        day7Retained: state.day7Retained == true,
        daysSinceInstall: (state.daysSinceInstall is int)
            ? state.daysSinceInstall as int
            : 0,
      );
    } catch (_) {
      return (
        isFirstOpen: false,
        day1Retained: false,
        day7Retained: false,
        daysSinceInstall: 0,
      );
    }
  }

  Widget _buildInAppNudgesSliver() {
    final nudges = _resolveInAppNudges();
    if (nudges.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Column(
          children: [
            for (final nudge in nudges) ...[
              _InAppNudgeCard(
                nudge: nudge,
                onAction: () => _onInAppNudgeAction(nudge),
                onDismiss: () => _dismissInAppNudge(nudge.id),
              ),
              if (nudge != nudges.last) const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEndOfDayReviewSliver() {
    final nudge = _resolveEndOfDayReviewNudge();
    if (nudge == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
        child: _InAppNudgeCard(
          nudge: nudge,
          onAction: () => _onInAppNudgeAction(nudge),
          onDismiss: () => _dismissInAppNudge(nudge.id),
        ),
      ),
    );
  }

  String _coachWeeklyTopCategoryLabel() {
    if (_weeklyDone.isEmpty) return _tr(_controller.categoryLabel('mind'));
    final ranked = _weeklyDone.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    if (ranked.isEmpty) return _tr(_controller.categoryLabel('mind'));
    return _tr(_controller.categoryLabel(ranked.first.key));
  }

  List<_InAppNudge> _resolveInAppNudges() {
    final l10n = context.l10n;
    final result = <_InAppNudge>[];
    final now = DateTime.now();
    final todayKey = _todayKey();
    final pendingTasks = _today
        .where((task) => _completed[task.id] != true)
        .toList();
    final hasPending = pendingTasks.isNotEmpty;
    final weeklyTarget = _weeklyTargetTotal();
    final weeklyDone = _weeklyDoneTotal();
    final weeklyRemaining = max(weeklyTarget - weeklyDone, 0);
    final currentWeekKey = _repo.currentWeekKey(now);

    bool dismissed(String id) => _dismissedNudgesToday.contains(id);

    if (hasPending &&
        _todayCompleted <= 0 &&
        now.hour >= 5 &&
        now.hour < 15 &&
        (_coachMorningIntentionToday == null ||
            _coachMorningIntentionToday!.trim().isEmpty) &&
        !dismissed('coach_morning_intention')) {
      result.add(
        _InAppNudge(
          id: 'coach_morning_intention',
          icon: Icons.wb_sunny_rounded,
          title: l10n.tr('Morning intention'),
          subtitle: l10n.tr(
            'Set one tiny intention for today before your first spark.',
          ),
          ctaLabel: l10n.tr('Set intention'),
          action: _InAppNudgeAction.openMorningIntention,
        ),
      );
    }

    if (now.weekday == DateTime.sunday &&
        now.hour >= 16 &&
        _weeklyReviewShownWeek != currentWeekKey &&
        !dismissed('coach_weekly_closing')) {
      final topCategory = _coachWeeklyTopCategoryLabel();
      result.add(
        _InAppNudge(
          id: 'coach_weekly_closing',
          icon: Icons.event_available_rounded,
          title: _tr('Weekly closing'),
          subtitle: _tr('{count} sparks • Top category {category}', {
            'count': weeklyDone,
            'category': topCategory,
          }),
          ctaLabel: _tr('Close week'),
          action: _InAppNudgeAction.openWeeklyClosing,
        ),
      );
    }

    if (_activeTimerTask != null &&
        _activeTimerFinished &&
        _completed[_activeTimerTask!.id] != true &&
        !dismissed('nudge_timer_done')) {
      result.add(
        _InAppNudge(
          id: 'nudge_timer_done',
          icon: Icons.check_circle_outline_rounded,
          title: _tr('Timer finished'),
          subtitle: _tr('Mark "{title}" as done.', {
            'title': _repo.localizeTaskTitleForCurrentLocale(
              _activeTimerTask!.title,
              category: _activeTimerTask!.category,
            ),
          }),
          ctaLabel: _tr('Mark done'),
          action: _InAppNudgeAction.completeFinishedTimer,
        ),
      );
    }

    if (_activeChallenge != null &&
        !_activeChallenge!.isCompleted &&
        _activeChallenge!.includesDate(todayKey) &&
        !_activeChallenge!.hasLoggedDate(todayKey) &&
        _todayCompleted < _activeChallenge!.dailyGoal &&
        hasPending &&
        !dismissed('nudge_challenge_day')) {
      result.add(
        _InAppNudge(
          id: 'nudge_challenge_day',
          icon: Icons.emoji_events_rounded,
          title: l10n.tr('Challenge day is open'),
          subtitle: l10n.trf(
            '{title}: one spark logs today automatically.',
            <String, Object>{'title': _activeChallenge!.localizedTitle()},
          ),
          ctaLabel: l10n.tr('Start spark'),
          action: _InAppNudgeAction.startQuickTask,
        ),
      );
    }

    if (hasPending &&
        _todayCompleted <= 0 &&
        _streak > 0 &&
        !dismissed('nudge_streak_guard')) {
      result.add(
        _InAppNudge(
          id: 'nudge_streak_guard',
          icon: Icons.local_fire_department_rounded,
          title: _tr('Protect your streak'),
          subtitle: _tr('One quick spark keeps your rhythm alive today.'),
          ctaLabel: _tr('Keep streak'),
          action: _InAppNudgeAction.startQuickTask,
        ),
      );
    } else if (hasPending &&
        _todayCompleted <= 0 &&
        now.hour >= 11 &&
        !dismissed('nudge_start_today')) {
      result.add(
        _InAppNudge(
          id: 'nudge_start_today',
          icon: Icons.bolt_rounded,
          title: _tr('Start with one tiny spark'),
          subtitle: _tr('60 seconds is enough to build momentum.'),
          ctaLabel: _tr('Start now'),
          action: _InAppNudgeAction.startQuickTask,
        ),
      );
    }

    if (weeklyTarget > 0 &&
        weeklyRemaining > 0 &&
        now.weekday >= DateTime.thursday &&
        !dismissed('nudge_weekly_catchup')) {
      final dayLabel = _tr(
        now.weekday == DateTime.sunday ? 'Today' : 'This week',
      );
      result.add(
        _InAppNudge(
          id: 'nudge_weekly_catchup',
          icon: Icons.calendar_view_week_rounded,
          title: _tr('Weekly plan needs {count} more', {
            'count': weeklyRemaining,
          }),
          subtitle: _tr('{dayLabel} is a good time to catch up.', {
            'dayLabel': dayLabel,
          }),
          ctaLabel: _tr('Open plan'),
          action: _InAppNudgeAction.openWeeklyPlan,
        ),
      );
    }

    if (_awaitingSecondAction &&
        _todayCompleted > 0 &&
        hasPending &&
        !dismissed('nudge_second_step')) {
      result.add(
        _InAppNudge(
          id: 'nudge_second_step',
          icon: Icons.trending_up_rounded,
          title: _tr('Momentum is active'),
          subtitle: _tr('One more micro spark makes today stick.'),
          ctaLabel: _tr('Do one more'),
          action: _InAppNudgeAction.startQuickTask,
        ),
      );
    }

    return result.take(2).toList(growable: false);
  }

  _InAppNudge? _resolveEndOfDayReviewNudge() {
    final now = DateTime.now();
    if (now.hour < 18) return null;
    if (_coachEveningReviewDoneToday) return null;
    if (_dismissedNudgesToday.contains('coach_evening_review')) return null;
    if (_today.isEmpty) return null;
    final hasPending = _today.any((task) => _completed[task.id] != true);
    if (hasPending) return null;
    return _InAppNudge(
      id: 'coach_evening_review',
      icon: Icons.nights_stay_rounded,
      title: _tr('End of day'),
      subtitle: _tr('You completed {count} sparks today. Close the day.', {
        'count': _todayCompleted,
      }),
      ctaLabel: _tr('Mini review'),
      action: _InAppNudgeAction.openEveningReview,
    );
  }

  Future<void> _dismissInAppNudge(String id) async {
    if (_dismissedNudgesToday.contains(id)) return;
    final todayKey = _todayKey();
    await _repo.dismissInAppNudge(dateKey: todayKey, nudgeId: id);
    if (!mounted) return;
    _updateState(() {
      _dismissedNudgesToday = {..._dismissedNudgesToday, id};
    });
    _track('in_app_nudge_dismissed', {'nudge_id': id});
  }

  Future<void> _onInAppNudgeAction(_InAppNudge nudge) async {
    _track('in_app_nudge_tapped', {
      'nudge_id': nudge.id,
      'action': nudge.action.name,
    });
    bool handled = false;
    switch (nudge.action) {
      case _InAppNudgeAction.startQuickTask:
        handled = await _startQuickTaskFromNudge();
        break;
      case _InAppNudgeAction.completeFinishedTimer:
        handled = await _completeFinishedTimerFromNudge();
        break;
      case _InAppNudgeAction.openWeeklyPlan:
        await _openWeeklyPlanSheet();
        handled = true;
        break;
      case _InAppNudgeAction.openMorningIntention:
        handled = await _openMorningIntentionCoach();
        break;
      case _InAppNudgeAction.openEveningReview:
        handled = await _openEveningMiniReviewCoach();
        break;
      case _InAppNudgeAction.openWeeklyClosing:
        handled = await _openWeeklyClosingCoach();
        break;
    }
    if (handled) {
      await _dismissInAppNudge(nudge.id);
    }
  }

  Future<bool> _startQuickTaskFromNudge() async {
    if (_activeTimerTask != null) return false;
    final pending = _today
        .where((task) => _completed[task.id] != true)
        .toList();
    if (pending.isEmpty) return false;
    pending.sort((a, b) {
      final priority = _onboardingTaskPriority(a, b);
      if (priority != 0) return priority;
      final durationCompare = a.totalDurationSeconds.compareTo(
        b.totalDurationSeconds,
      );
      if (durationCompare != 0) return durationCompare;
      return a.title.compareTo(b.title);
    });
    await _startTaskTimer(pending.first);
    return true;
  }

  Future<bool> _completeFinishedTimerFromNudge() async {
    final task = _activeTimerTask;
    if (task == null || !_activeTimerFinished) return false;
    final result = await _completeCalendarTask(
      task,
      dateKey: _activeTimerDateKey,
    );
    return result.isCommitted;
  }

  Future<bool> _openMorningIntentionCoach() async {
    if (!mounted) return false;
    final controller = TextEditingController(
      text: _coachMorningIntentionToday ?? '',
    );
    final result = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          title: Text(l10n.tr('Morning intention')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.tr('What is one tiny intention for today?'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: controller,
                autofocus: true,
                maxLength: 64,
                decoration: InputDecoration(
                  hintText: l10n.tr('e.g. Show up for one 2-min spark'),
                  counterText: '',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.tr('Cancel')),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(controller.text.trim()),
              child: Text(l10n.tr('Save')),
            ),
          ],
        );
      },
    );
    final intention = result?.trim();
    if (intention == null || intention.isEmpty) return false;
    final todayKey = _todayKey();
    await _repo.setCoachMorningIntention(
      dateKey: todayKey,
      intention: intention,
    );
    if (!mounted) return false;
    _updateState(() => _coachMorningIntentionToday = intention);
    _track('coach_morning_intention_saved', {
      'length': intention.length,
      'has_pending': _today.any((task) => _completed[task.id] != true),
    });
    _showSnack(context.l10n.tr('Intention saved for today.'));
    return true;
  }

  Future<bool> _openEveningMiniReviewCoach() async {
    if (!mounted) return false;
    final topCategory =
        _today
            .where((task) => _completed[task.id] == true)
            .fold<Map<String, int>>(<String, int>{}, (acc, task) {
              acc[task.category] = (acc[task.category] ?? 0) + 1;
              return acc;
            })
          ..removeWhere((_, value) => value <= 0);
    String categoryLabel = _tr(_controller.categoryLabel('mind'));
    if (topCategory.isNotEmpty) {
      final ranked = topCategory.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      categoryLabel = _tr(_controller.categoryLabel(ranked.first.key));
    }

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final l10n = dialogContext.l10n;
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return AlertDialog(
          title: Text(l10n.tr('Evening mini review')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.trf('You showed up with {count} sparks today.', {
                  'count': _todayCompleted,
                }),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.trf('Top focus today: {category}', {
                  'category': categoryLabel,
                }),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.trf('Weekly progress: {done}/{total}', {
                  'done': _weeklyDoneTotal(),
                  'total': _weeklyTargetTotal(),
                }),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(l10n.tr('Later')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(l10n.tr('Done button')),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return false;
    final todayKey = _todayKey();
    await _repo.setCoachEveningReviewDone(dateKey: todayKey, done: true);
    if (!mounted) return false;
    _updateState(() => _coachEveningReviewDoneToday = true);
    _track('coach_evening_review_done', {
      'completed_today': _todayCompleted,
      'weekly_done': _weeklyDoneTotal(),
      'weekly_target': _weeklyTargetTotal(),
    });
    _showSnack('Mini review completed.');
    return true;
  }

  Future<bool> _openWeeklyClosingCoach() async {
    if (!mounted) return false;
    final now = DateTime.now();
    if (now.weekday != DateTime.sunday) return false;
    await _maybeShowWeeklyReviewAndAutoPlan();
    return true;
  }

  /// Completed tasks that finish today.
  int _dailyGoal() =>
      LightDay.goalFor(active: _lightDayActive, taskCount: _today.length);

  Future<void> _startLightDay(String? dayKey) => _saveLightDayChoice(
    dayKey,
    save: _repo.setLightDayDate,
    active: true,
    event: 'light_day_started',
  );

  Future<void> _declineLightDay(String? dayKey) => _saveLightDayChoice(
    dayKey,
    save: _repo.declineLightDay,
    active: false,
    event: 'light_day_declined',
  );

  /// Also counts as declining, so the offer does not come straight back.
  Future<void> _endLightDay(String? dayKey) => _saveLightDayChoice(
    dayKey,
    save: _repo.declineLightDay,
    active: false,
    event: 'light_day_ended',
  );

  Future<void> _saveLightDayChoice(
    String? dayKey, {
    required Future<void> Function(String dayKey) save,
    required bool active,
    required String event,
  }) async {
    if (_lightDaySaving || dayKey == null) return;
    _updateState(() => _lightDaySaving = true);
    try {
      await _calendar.runForDay(dayKey, (_) async {
        if (!mounted) return;
        await save(dayKey);
        if (mounted && _calendar.loadedPeriod?.dayKey == dayKey) {
          _updateState(() {
            _lightDayActive = active;
            _lightDayDeclined = !active;
          });
          unawaited(_syncHomeWidgetSnapshot());
        }
        _track(event, {
          'mood': ?_checkedInMood,
          'after_rough_yesterday': _checkedInMood == null,
          'task_count': _today.length,
          'completed_today': _todayCompleted,
        });
      });
    } catch (_) {
      if (mounted) {
        _showSnack(_tr('Could not save your choice. Please try again.'));
      }
    } finally {
      if (mounted) _updateState(() => _lightDaySaving = false);
    }
  }

  Future<void> _bootstrap() async {
    _updateState(() => _loading = true);
    await _controller.preloadAds();
    final result = await _controller.bootstrap();
    final focusSession = await _readResumableFocusSession(
      result.today,
      result.completed,
      result.calendar.period.dayKey,
    );
    final queuedApplied = result.calendar.queuedPlanApplied;
    final funnelOpen = await _registerOpenForFunnelCompat();
    final profileName = await _repo.getProfileName();
    final profileAvatar = await _repo.getProfileAvatar();
    final activeChallenge = await _repo.getActiveChallenge();
    final dismissedNudges = await _repo.getDismissedInAppNudges(_todayKey());
    final coachMorningIntention = await _repo.getCoachMorningIntention(
      _todayKey(),
    );
    final coachEveningReviewDone = await _repo.getCoachEveningReviewDone(
      _todayKey(),
    );
    final weeklyReviewShownWeek = await _repo.getWeeklyReviewShownWeek() ?? '';

    // Light day
    final now = DateTime.now();
    final yesterdayDate = DateTime(now.year, now.month, now.day - 1);
    final yesterdayKey = DateFormat('yyyy-MM-dd').format(yesterdayDate);
    final moodHistory = await _repo.getMoodHistory();
    final yesterdayMood = moodHistory[yesterdayKey];
    final dailySparkHistory = await _repo.getDailyHistory(days: 7);

    final lightDayDate = await _repo.getLightDayDate();
    final lightDayDeclinedDate = await _repo.getLightDayDeclinedDate();

    final lastCompletedTask = await _repo.getLastCompletedTask();
    final earnedBadgesCount = (await _repo.getEarnedBadges()).length;
    final totalSparksLit = await _repo.getTotalCompleted();
    final xpProgress = await _repo.getXpProgress();
    final weekKey = result.calendar.period.weekKey;
    final weeklyTargets = result.calendar.weeklyTargets;
    final weeklyDone = _filterWeeklyDoneByTargets(
      done: result.calendar.weeklyDone,
      targets: weeklyTargets,
    );
    if (!mounted) return;
    final todayIds = result.today.map((t) => t.id).toSet();
    final normalizedCompleted = <String, bool>{
      for (final id in todayIds) id: result.completed[id] ?? false,
    };
    _updateState(() {
      _streak = result.streak;
      _todayCompleted = result.todayCompleted;
      _dailySparkHistory = dailySparkHistory;
      _totalSparksLit = totalSparksLit;
      _reminderEnabled = result.reminderEnabled;
      _today = result.today;
      _checkedInMood = moodHistory[result.calendar.period.dayKey];
      _resumableFocusSession = focusSession;
      _onboardingFirstSelection = result.calendar.onboardingFirstSelection;
      _completed = normalizedCompleted;
      _premiumActive = result.premiumActive;
      _premiumUntil = result.premiumUntil;
      _noAdsUntil = result.noAdsUntil;
      _dailyAddCount = result.dailyAddCount;
      _adaptiveDifficultyDelta = result.adaptiveDifficultyDelta;
      _earnedBadgesCount = earnedBadgesCount;
      _totalXp = xpProgress.totalXp;
      _level = xpProgress.level;
      _xpInLevel = xpProgress.xpInLevel;
      _xpToNextLevel = xpProgress.xpToNextLevel;
      _profileName = profileName ?? '';
      _profileAvatar = profileAvatar;
      _poolError = result.poolError;
      _weeklyWeekKey = weekKey;
      _weeklyTargets = weeklyTargets;
      _weeklyDone = weeklyDone;
      _activeChallenge = activeChallenge;
      _yesterdayMood = yesterdayMood;
      _lightDayActive = lightDayDate == result.calendar.period.dayKey;
      _lightDayDeclined = lightDayDeclinedDate == result.calendar.period.dayKey;
      _dismissedNudgesToday = dismissedNudges;
      _coachMorningIntentionToday = coachMorningIntention;
      _coachEveningReviewDoneToday = coachEveningReviewDone;
      _weeklyReviewShownWeek = weeklyReviewShownWeek;
      _lastCompletedTaskTitle =
          (lastCompletedTask != null &&
              lastCompletedTask.dateKey == _todayKey())
          ? _repo.localizeTaskTitleForCurrentLocale(lastCompletedTask.title)
          : null;
      _loading = false;
    });
    _calendar.start(result.calendar.period);
    await _calendar.check();
    _startFocusResumeTicker();
    await _restoreActiveTimerIfNeeded();
    unawaited(_syncHomeWidgetSnapshot());
    _track('home_bootstrap_done', {
      'today_task_count': _today.length,
      'pool_error': result.poolError != null,
      'premium_active': _premiumActive,
      'adaptive_delta': _adaptiveDifficultyDelta,
      'adaptive_task_count': result.adaptiveTaskCount,
      'queued_weekly_plan_applied': queuedApplied,
    });
    if (funnelOpen.isFirstOpen) {
      _track('funnel_install_open', {
        'days_since_install': funnelOpen.daysSinceInstall,
      });
    }
    if (funnelOpen.day1Retained) {
      _track('funnel_day1_retained', {
        'days_since_install': funnelOpen.daysSinceInstall,
      });
    }
    if (funnelOpen.day7Retained) {
      _track('funnel_day7_retained', {
        'days_since_install': funnelOpen.daysSinceInstall,
      });
    }
    unawaited(
      AnalyticsService.instance.setUserProperty(
        name: 'premium_active',
        value: _premiumActive ? 'true' : 'false',
      ),
    );
    unawaited(
      AnalyticsService.instance.setUserProperty(
        name: 'theme_mode',
        value: ThemeService.instance.mode.value == ThemeMode.dark
            ? 'dark'
            : 'light',
      ),
    );
    await _syncPremiumTopics(_premiumActive);
    unawaited(_syncReferralRewardsSilently());

    if (result.poolError != null && !_poolErrorShown && mounted) {
      _poolErrorShown = true;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_tr(result.poolError!))));
    }

    if (_reminderEnabled) {
      await _controller.applyReminderEnabled(true);
    }

    // Show one interstitial per cold start (after initial load).
    unawaited(() async {
      await Future.delayed(const Duration(milliseconds: 800));
      await _controller.showInterstitialOnLaunch();
    }());

    // Ask once per day, on the first open, to tailor a task to the user's mood.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(() async {
        await _ensureProfileNamePrompt(forceIfMissing: true);
        await _prepareStreakRescuePlan();
        await _maybePromptWeeklyPlan();
        await _maybePromptDailyMood();
      }());
    });
  }

  Future<void> _syncReferralRewardsSilently() async {
    final result = await _referral.syncAndApplyRewards();
    if (!mounted || result.claimedCredits <= 0) return;

    final premiumStatus = await _controller.loadPremiumStatus();
    if (!mounted) return;

    _updateState(() {
      _premiumActive = premiumStatus.premiumActive;
      _premiumUntil = premiumStatus.premiumUntil;
      _noAdsUntil = premiumStatus.noAdsUntil;
    });
    await _syncPremiumTopics(_premiumActive);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _tr(
            'Referral reward applied: +{sparks} daily sparks and {days} days of Premium.',
            {'sparks': result.claimedCredits, 'days': result.claimedCredits},
          ),
        ),
      ),
    );
  }

  void _applyChallengeCompletionFeedback(
    ChallengeProgressUpdate? update, {
    required List<Future<void> Function()> feedback,
    bool fromTaskCompletion = false,
  }) {
    if (update == null) return;
    if (mounted) {
      _updateState(() => _activeChallenge = update.challenge);
    } else {
      _activeChallenge = update.challenge;
    }
    if (!mounted) return;
    if (!update.dayLogged) return;

    final challenge = update.challenge;
    _track('challenge_day_logged', {
      'challenge_id': challenge.templateId,
      'done_days': challenge.completedDaysCount,
      'duration_days': challenge.durationDays,
      'from_task_completion': fromTaskCompletion,
    });

    feedback.add(() => _showChallengeProgressFeedback(update));
  }

  Future<void> _showChallengeProgressFeedback(
    ChallengeProgressUpdate update,
  ) async {
    if (!mounted) return;
    final challenge = update.challenge;
    final l10n = context.l10n;

    if (update.completedNow) {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          final theme = Theme.of(dialogContext);
          final scheme = theme.colorScheme;
          return AlertDialog(
            title: Text(
              l10n.trf('{title} completed', <String, Object>{
                'title': challenge.localizedTitle(),
              }),
            ),
            content: Text(
              l10n.trf(
                'Great consistency. You completed {done}/{total} days.',
                <String, Object>{
                  'done': challenge.durationDays,
                  'total': challenge.durationDays,
                },
              ),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.tr('Nice')),
              ),
            ],
          );
        },
      );
      _track('challenge_completed', {
        'challenge_id': challenge.templateId,
        'duration_days': challenge.durationDays,
      });
      return;
    }

    await ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            content: Text(
              l10n.trf('{title}: {done}/{total} days logged.', <String, Object>{
                'title': challenge.localizedTitle(),
                'done': challenge.completedDaysCount,
                'total': challenge.durationDays,
              }),
            ),
          ),
        )
        .closed;
  }

  DateTime? _parseDateKeyOrNull(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      return DateFormat('yyyy-MM-dd').parseStrict(value);
    } catch (_) {
      return null;
    }
  }

  int _dateDiffDays(DateTime from, DateTime to) {
    return StreakService.calendarDaysBetween(from, to);
  }

  Task _buildStreakRescueTask() {
    return Task(
      id: 'rescue_${_todayKey()}',
      title: _repo.localizeTaskTitleForCurrentLocale(
        '2-minute reset: breathe slowly and relax your shoulders',
        category: 'calm',
      ),
      category: 'calm',
      isCustom: true,
      difficulty: 'easy',
      durationMinutes: 2,
      isSpecial: true,
    ).newAssignment();
  }

  Future<Task> _ensureStreakRescueTask() async {
    final targetId = 'rescue_${_todayKey()}';
    for (final task in _today) {
      if (task.id == targetId) return task;
    }

    final rescueTask = _buildStreakRescueTask();
    final withoutOtherRescues = _today
        .where((task) => !task.id.startsWith('rescue_'))
        .toList();

    final baseLength = withoutOtherRescues.isEmpty
        ? 1
        : max(2, withoutOtherRescues.length);
    final updated = <Task>[];
    if (withoutOtherRescues.isEmpty) {
      updated.add(rescueTask);
    } else {
      updated.add(withoutOtherRescues.first);
      updated.add(rescueTask);
      updated.addAll(withoutOtherRescues.skip(1));
    }
    while (updated.length > baseLength) {
      updated.removeLast();
    }

    if (mounted) {
      _updateState(() {
        _today = updated;
        _syncCompletedMap();
      });
    } else {
      _today = updated;
      _syncCompletedMap();
    }
    await _repo.saveSelectedTasks(updated);
    await _repo.saveCompletedMap(_completed);
    return rescueTask;
  }

  Future<void> _prepareStreakRescuePlan() async {
    if (!mounted || _loading || _today.isEmpty) return;
    if (_todayCompleted > 0) {
      _updateState(() {
        _streakRescueTask = null;
        _streakRescueMissedDays = 0;
      });
      return;
    }

    final lastCompletedKey = await _repo.getLastCompletedDate();
    final lastCompleted = _parseDateKeyOrNull(lastCompletedKey);
    if (lastCompleted == null) {
      _updateState(() {
        _streakRescueTask = null;
        _streakRescueMissedDays = 0;
      });
      return;
    }

    final missedDays = _dateDiffDays(lastCompleted, DateTime.now()) - 1;
    if (missedDays < 1) {
      _updateState(() {
        _streakRescueTask = null;
        _streakRescueMissedDays = 0;
      });
      return;
    }

    final rescueTask = await _ensureStreakRescueTask();
    if (!mounted) return;

    final shownDate = await _repo.getStreakRescueShownDate();
    if (shownDate != _todayKey()) {
      _track('streak_rescue_shown', {
        'missed_days': missedDays,
        'task_id': rescueTask.id,
        'duration_sec': rescueTask.totalDurationSeconds,
      });
      await _repo.setStreakRescueShownDate(_todayKey());
    }

    _updateState(() {
      _streakRescueTask = rescueTask;
      _streakRescueMissedDays = missedDays;
    });
  }

  Future<void> _startStreakRescuePlan(Task rescueTask) async {
    if (_activeTimerTask != null &&
        !rescueTask.hasSameAssignment(_activeTimerTask)) {
      return;
    }
    _track('streak_rescue_started', {
      'task_id': rescueTask.id,
      'missed_days': _streakRescueMissedDays,
      'duration_sec': rescueTask.totalDurationSeconds,
    });
    _updateState(() => _streakRescueTask = null);
    await _startTaskTimer(rescueTask);
  }

  void _dismissStreakRescuePlanCard() {
    final rescueTask = _streakRescueTask;
    _updateState(() => _streakRescueTask = null);
    if (rescueTask == null) return;
    _track('streak_rescue_dismissed', {
      'task_id': rescueTask.id,
      'missed_days': _streakRescueMissedDays,
    });
  }

  Widget _buildStreakRescuePlanSliver() {
    final rescueTask = _streakRescueTask;
    if (rescueTask == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    if (_todayCompleted > 0 ||
        _completed[rescueTask.id] == true ||
        _activeTimerTask != null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    final titleLead = _streakRescueMissedDays <= 1
        ? _tr('Yesterday slipped. No pressure.')
        : _tr('You took a short break. No pressure.');
    final titleTail = _tr('Start this 2-minute comeback and continue gently.');

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: HomeCardStyle.decoration(scheme),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SparkIconTile(
                        icon: Icons.replay_rounded,
                        tone: RewardColors.foreground(scheme),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _tr('2-minute comeback plan'),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _dismissStreakRescuePlanCard,
                        icon: const Icon(Icons.close_rounded, size: 18),
                        visualDensity: VisualDensity.compact,
                        tooltip: _tr('Hide'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    titleLead,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: HomeCardStyle.secondaryForeground(scheme),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    titleTail,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: HomeCardStyle.secondaryForeground(scheme),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: HomeCardStyle.inset(scheme),
                    child: Row(
                      children: [
                        Icon(
                          Icons.bolt_rounded,
                          size: 16,
                          color: HomeCardStyle.brandForeground(scheme),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            rescueTask.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _tr('2 min'),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: HomeCardStyle.brandForeground(scheme),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _startStreakRescuePlan(rescueTask),
                      icon: const Icon(Icons.play_arrow_rounded, size: 18),
                      label: Text(_tr('Start 2-minute reset')),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _nextWeekKeyFrom(String weekKey) {
    final base = _parseDateKeyOrNull(weekKey);
    if (base == null) {
      final now = DateTime.now();
      return _repo.currentWeekKey(DateTime(now.year, now.month, now.day + 7));
    }
    final nextMonday = DateTime(base.year, base.month, base.day + 7);
    return _repo.currentWeekKey(nextMonday);
  }

  int _suggestedNextWeekTarget(int doneTotal) {
    if (doneTotal <= 0) return 7;
    if (doneTotal <= 20) return (doneTotal + 2).clamp(5, 25);
    return (doneTotal + 3).clamp(8, 25);
  }

  Map<String, int> _buildSuggestedNextWeekTargets({
    required Map<String, int> doneByCategory,
    required int targetTotal,
  }) {
    if (targetTotal <= 0) return const <String, int>{};
    const categories = ['mind', 'body', 'growth', 'calm', 'health'];
    final ranked =
        categories.map((c) => MapEntry(c, doneByCategory[c] ?? 0)).toList()
          ..sort((a, b) => b.value.compareTo(a.value));

    var active = ranked
        .where((entry) => entry.value > 0)
        .take(3)
        .map((e) => e.key)
        .toList();
    if (active.isEmpty) {
      active = const ['mind', 'body', 'calm'];
    }
    if (targetTotal < active.length) {
      active = active.take(targetTotal).toList();
    }

    final result = <String, int>{for (final c in active) c: 1};
    var remaining = targetTotal - active.length;
    if (remaining <= 0) return result;

    final weights = <String, int>{
      for (final c in active) c: max(doneByCategory[c] ?? 0, 1),
    };
    final weightSum = weights.values.fold<int>(0, (s, v) => s + v);
    final remainders = <String, double>{};

    for (final c in active) {
      final exact = (remaining * weights[c]!) / weightSum;
      final extra = exact.floor();
      result[c] = (result[c] ?? 0) + extra;
      remainders[c] = exact - extra;
    }

    final used = result.values.fold<int>(0, (s, v) => s + v);
    var left = targetTotal - used;
    while (left > 0) {
      active.sort((a, b) => (remainders[b] ?? 0).compareTo(remainders[a] ?? 0));
      final pick = active.first;
      result[pick] = (result[pick] ?? 0) + 1;
      remainders[pick] = 0;
      left--;
    }

    return result;
  }

  String _suggestedTargetSummaryLine(Map<String, int> targets) {
    final entries = targets.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topThree = entries.take(3);
    return topThree
        .map(
          (entry) =>
              '${_tr(_controller.categoryLabel(entry.key))} ${entry.value}',
        )
        .join('  •  ');
  }

  Future<_WeeklyReviewChoice?> _showWeeklyReviewDialog({
    required int doneTotal,
    required String topCategory,
    required int suggestedTarget,
    required Map<String, int> suggestedTargets,
  }) {
    final sharePreviewKey = GlobalKey();
    var shareBusy = false;
    return showDialog<_WeeklyReviewChoice>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        final scheme = theme.colorScheme;
        return StatefulBuilder(
          builder: (dialogContext, setModalState) {
            Future<void> shareWeeklyReviewCard() async {
              if (shareBusy) return;
              setModalState(() => shareBusy = true);
              final topCategoryLabel = _tr(
                _controller.categoryLabel(topCategory),
              );
              final shared = await _shareImage(
                previewKey: sharePreviewKey,
                filePrefix: 'sparkio_weekly_review',
                shareText: _tr(
                  'This week: {count} sparks. Top category: {category}.',
                  {'count': doneTotal, 'category': topCategoryLabel},
                ),
              );
              if (shared) {
                _track('weekly_review_shared', {
                  'done_total': doneTotal,
                  'top_category': topCategory,
                  'suggested_target': suggestedTarget,
                });
              }
              if (!dialogContext.mounted) return;
              setModalState(() => shareBusy = false);
            }

            return Dialog(
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(dialogContext).size.height * 0.88,
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tr('20-second weekly review'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _tr('This week: {count} sparks', {'count': doneTotal}),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tr('Top category: {category}', {
                          'category': _tr(
                            _controller.categoryLabel(topCategory),
                          ),
                        }),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: HomeCardStyle.secondaryForeground(scheme),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tr('Suggested target for next week: {count}', {
                          'count': suggestedTarget,
                        }),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: HomeCardStyle.brandForeground(scheme),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: HomeCardStyle.inset(scheme),
                        child: Text(
                          _suggestedTargetSummaryLine(suggestedTargets),
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: HomeCardStyle.secondaryForeground(scheme),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox(
                            width: 148,
                            child: AspectRatio(
                              aspectRatio: 9 / 16,
                              child: RepaintBoundary(
                                key: sharePreviewKey,
                                child: FittedBox(
                                  fit: BoxFit.cover,
                                  child: SizedBox(
                                    width: 360,
                                    height: 640,
                                    child: WeeklyReviewShareCard(
                                      doneTotal: doneTotal,
                                      topCategoryLabel: _tr(
                                        _controller.categoryLabel(topCategory),
                                      ),
                                      suggestedTarget: suggestedTarget,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: shareBusy ? null : shareWeeklyReviewCard,
                          icon: shareBusy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.ios_share_rounded, size: 18),
                          label: Text(
                            _tr(
                              shareBusy ? 'Preparing...' : 'Share weekly card',
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => Navigator.of(
                                dialogContext,
                              ).pop(_WeeklyReviewChoice.later),
                              child: Text(_tr('Later')),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton(
                              onPressed: () => Navigator.of(
                                dialogContext,
                              ).pop(_WeeklyReviewChoice.applySuggestion),
                              child: Text(_tr('Apply suggestion')),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _maybeShowWeeklyReviewAndAutoPlan() async {
    if (!mounted || _loading) return;
    final now = DateTime.now();
    if (now.weekday != DateTime.sunday) return;

    final currentWeekKey = _repo.currentWeekKey(now);
    final alreadyShown = await _repo.getWeeklyReviewShownWeek();
    if (alreadyShown == currentWeekKey) return;

    final progress = await _repo.getWeeklyProgress(weekKey: currentWeekKey);
    final doneByCategory = progress.done;
    final doneTotal = progress.totalDone;
    final ranked = doneByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topCategory = ranked.isEmpty ? 'mind' : ranked.first.key;

    final suggestedTarget = _suggestedNextWeekTarget(doneTotal);
    final suggestedTargets = _buildSuggestedNextWeekTargets(
      doneByCategory: doneByCategory,
      targetTotal: suggestedTarget,
    );
    final nextWeekKey = _nextWeekKeyFrom(currentWeekKey);

    _track('weekly_review_shown', {
      'week_key': currentWeekKey,
      'done_total': doneTotal,
      'top_category': topCategory,
      'suggested_target': suggestedTarget,
    });

    final choice = await _showWeeklyReviewDialog(
      doneTotal: doneTotal,
      topCategory: topCategory,
      suggestedTarget: suggestedTarget,
      suggestedTargets: suggestedTargets,
    );
    await _repo.setWeeklyReviewShownWeek(currentWeekKey);
    if (mounted) {
      _updateState(() => _weeklyReviewShownWeek = currentWeekKey);
    }

    if (!mounted || choice == null || choice == _WeeklyReviewChoice.later) {
      _track('weekly_review_later', {'week_key': currentWeekKey});
      return;
    }

    if (choice == _WeeklyReviewChoice.applySuggestion) {
      await _repo.queueWeeklyPlan(
        WeeklyPlan(weekKey: nextWeekKey, targets: suggestedTargets),
      );
      if (!mounted) return;
      _track('weekly_review_applied', {
        'current_week_key': currentWeekKey,
        'next_week_key': nextWeekKey,
        'target_total': suggestedTarget,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr('Next week plan queued: {count} sparks', {
              'count': suggestedTarget,
            }),
          ),
        ),
      );
    }
  }

  Future<void> _recordMoodCheckIn(int mood, String? dayKey) async {
    if (_moodCheckInSaving || mood < 1 || mood > 5 || dayKey == null) return;
    _updateState(() => _moodCheckInSaving = true);
    try {
      await _calendar.runForDay(dayKey, (_) async {
        if (!mounted) return;
        await _repo.saveDailyMood(dayKey, mood);
        if (mounted && _calendar.loadedPeriod?.dayKey == dayKey) {
          _updateState(() => _checkedInMood = mood);
        }
      });
    } catch (_) {
      if (mounted) {
        _showSnack(
          context.l10n.tr('Mood could not be saved. Please try again.'),
        );
      }
    } finally {
      if (mounted) _updateState(() => _moodCheckInSaving = false);
    }
  }

  List<String> _moodTargetCategories(String mood) {
    switch (mood) {
      case 'stressed':
        return const ['calm', 'mind'];
      case 'low_energy':
        return const ['health', 'body'];
      case 'focus':
        return const ['mind', 'growth'];
      default:
        return const [];
    }
  }

  Future<void> _maybePromptDailyMood() async {
    if (!mounted || _loading || _dailyMoodPrompting) return;
    if (_today.isEmpty) return;

    final dateKey = _todayKey();
    final existing = await _repo.getDailyMood(dateKey);
    if (existing != null) return;

    _updateState(() => _dailyMoodPrompting = true);
    try {
      final selected = await _showDailyMoodSheet();

      if (!mounted) return;

      // Don't keep re-prompting the user on the same day if they dismiss it.
      if (selected == null) {
        await _repo.setDailyMood(dateKey: dateKey, mood: 'skipped');
        _track('daily_mood_selected', {'mood': 'skipped'});
        return;
      }

      await _repo.setDailyMood(dateKey: dateKey, mood: selected);
      _track('daily_mood_selected', {'mood': selected});
      await _applyMoodToTodayTasks(selected);
    } finally {
      if (mounted) {
        _updateState(() => _dailyMoodPrompting = false);
      } else {
        _dailyMoodPrompting = false;
      }
    }
  }

  Future<void> _openDailyMoodSheetDebug() async {
    if (!mounted || _loading || _dailyMoodPrompting) return;
    if (_today.isEmpty) return;

    _updateState(() => _dailyMoodPrompting = true);
    try {
      final selected = await _showDailyMoodSheet();

      if (!mounted || selected == null) return;
      final dateKey = _todayKey();
      await _repo.setDailyMood(dateKey: dateKey, mood: selected);
      _track('daily_mood_selected_debug', {'mood': selected});
      await _applyMoodToTodayTasks(selected);
    } finally {
      if (mounted) {
        _updateState(() => _dailyMoodPrompting = false);
      } else {
        _dailyMoodPrompting = false;
      }
    }
  }

  Future<String?> _showDailyMoodSheet() {
    return showGeneralDialog<String>(
      context: context,
      barrierLabel: 'Daily mood prompt',
      barrierDismissible: true,
      barrierColor: Colors.transparent,
      transitionDuration: const Duration(milliseconds: 430),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: DailyMoodSheet(
                onSelect: (mood) => Navigator.of(dialogContext).pop(mood),
                onSkip: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (dialogContext, animation, secondaryAnimation, child) {
        final t = Curves.easeOutQuart.transform(animation.value);
        final blurSigma = 14 * t;
        final overlayOpacity = 0.16 + (0.4 * t);
        final riseOffset = 34 * (1 - t);
        final sheetScale = 0.985 + (0.015 * t);
        return Material(
          color: Colors.transparent,
          child: Stack(
            children: [
              IgnorePointer(
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(
                    sigmaX: blurSigma,
                    sigmaY: blurSigma,
                  ),
                  child: Container(
                    color: Colors.black.withOpacity(overlayOpacity),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, riseOffset),
                child: Transform.scale(scale: sheetScale, child: child),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _applyMoodToTodayTasks(String mood) async {
    final targets = _moodTargetCategories(mood);
    if (targets.isEmpty || _today.isEmpty) return;
    final dateKey = _todayKey();

    // If today already contains a matching category, keep the list stable.
    if (_today.any((t) => targets.contains(t.category))) return;

    final pool = await _repo.loadPool();
    if (pool.isEmpty) return;

    final todayIds = _today.map((t) => t.id).toSet();
    final candidates = pool
        .where(
          (t) =>
              targets.contains(t.category) &&
              !todayIds.contains(t.id) &&
              (_premiumActive || !t.premiumOnly),
        )
        .toList();
    if (candidates.isEmpty) return;

    final replaceIndex = _today.indexWhere(
      (t) => _completed[t.id] != true && !t.isCustom,
    );
    final idx = replaceIndex >= 0
        ? replaceIndex
        : _today.indexWhere((t) => _completed[t.id] != true);
    if (idx < 0) return;

    candidates.shuffle(Random('$dateKey-$mood'.hashCode));
    final chosen = candidates.first.newAssignment();

    final updated = [..._today];
    updated[idx] = chosen;

    _updateState(() {
      _today = updated;
      _syncCompletedMap();
    });

    await _repo.saveSelectedTasks(updated);
    await _repo.saveCompletedMap(_completed);
    await _controller.updateLastSeen(dateKey: _todayKey(), tasks: [chosen]);
  }

  Future<void> _maybePromptWeeklyPlan() async {
    if (!mounted || _loading) return;
    if (DateTime.now().weekday == DateTime.sunday) return;
    if (_weeklyTargets.isNotEmpty) return;
    await _openWeeklyPlanSheet(
      autoPrompt: true,
      forceForWeek: _weeklyWeekKey.isEmpty
          ? _repo.currentWeekKey()
          : _weeklyWeekKey,
    );
  }

  Future<void> _openChallengeModeSheet() async {
    if (!mounted) return;
    final current = _activeChallenge;
    final hasOngoingChallenge = current != null && !current.isCompleted;
    final selected = await showModalBottomSheet<ChallengeTemplate>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;
        final l10n = sheetContext.l10n;

        final maxHeight = MediaQuery.sizeOf(sheetContext).height * 0.8;
        final active = _activeChallenge;
        final starterTemplate = kChallengeTemplates.firstWhere(
          (item) => item.durationDays <= 7,
          orElse: () => kChallengeTemplates.first,
        );

        Color accentFor(ChallengeTemplate template) =>
            TaskCategoryStyle.tone(scheme, switch (template.themeKey) {
              'focus' => 'growth',
              'sleep' => 'health',
              'stress' => 'calm',
              'classic' => template.durationDays >= 14 ? 'mind' : 'body',
              _ => null,
            });

        return Container(
          height: maxHeight,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
          decoration: HomeCardStyle.sheet(scheme),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SparkSheetHandle(),
                Text(
                  l10n.tr('Challenges'),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  active == null
                      ? l10n.tr('Tap a challenge to start it.')
                      : l10n.trf(
                          '{title} - {done}/{total} days',
                          <String, Object>{
                            'title': active.localizedTitle(),
                            'done': active.completedDaysCount,
                            'total': active.durationDays,
                          },
                        ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: kChallengeTemplates.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final template = kChallengeTemplates[index];
                      final accent = accentFor(template);
                      final isActive =
                          active != null &&
                          !active.isCompleted &&
                          active.templateId == template.id;
                      final isCompleted =
                          active != null &&
                          active.isCompleted &&
                          active.templateId == template.id;
                      final isLocked =
                          hasOngoingChallenge &&
                          active != null &&
                          active.templateId != template.id;
                      final isAdvanced = template.durationDays >= 14;
                      final tierLabel = isAdvanced
                          ? l10n.tr('Advanced')
                          : l10n.tr('Starter');
                      final stateIcon = isLocked
                          ? Icons.lock_rounded
                          : isCompleted
                          ? Icons.check_circle_rounded
                          : isActive
                          ? Icons.bolt_rounded
                          : Icons.flag_rounded;
                      final stateColor = isLocked
                          ? scheme.onSurfaceVariant
                          : accent;
                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: HomeCardStyle.borderRadius,
                          onTap: isLocked
                              ? null
                              : () => Navigator.of(sheetContext).pop(template),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: isActive
                                ? HomeCardStyle.decoration(scheme).copyWith(
                                    border: Border.all(
                                      color: accent,
                                      width: 1.5,
                                    ),
                                  )
                                : HomeCardStyle.decoration(scheme),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SparkIconTile(
                                  icon: stateIcon,
                                  tone: stateColor,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        template.localizedTitle(),
                                        style: theme.textTheme.titleSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: isLocked
                                              ? HomeCardStyle.secondaryForeground(
                                                  scheme,
                                                )
                                              : scheme.onSurface,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        template.localizedDescription(),
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color:
                                              HomeCardStyle.secondaryForeground(
                                                scheme,
                                              ),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          SparkPill(
                                            label: l10n.trf(
                                              '{count} days',
                                              <String, Object>{
                                                'count': template.durationDays,
                                              },
                                            ),
                                          ),
                                          SparkPill(
                                            label: l10n.trf(
                                              'Goal {count}/day',
                                              <String, Object>{
                                                'count': template.dailyGoal,
                                              },
                                            ),
                                            tone: isLocked ? null : accent,
                                          ),
                                          SparkPill(label: tierLabel),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                if (isActive)
                                  SparkPill(
                                    label: l10n.tr('Active'),
                                    tone: accent,
                                  )
                                else if (isCompleted)
                                  Icon(
                                    Icons.check_rounded,
                                    size: 18,
                                    color: accent,
                                  )
                                else if (isLocked)
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 18,
                                    color: scheme.onSurfaceVariant,
                                  )
                                else
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 20,
                                    color: scheme.onSurfaceVariant,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight * 0.4),
                  child: SingleChildScrollView(
                    child: SparkHeroCard(
                      artSize: 84,
                      padding: const EdgeInsets.all(20),
                      child: Builder(
                        builder: (context) {
                          final theme = Theme.of(context);
                          final scheme = theme.colorScheme;
                          return active == null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.tr('No active challenge'),
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.tr(
                                        'Start one today and keep your streak moving.',
                                      ),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                    ),
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: FilledButton.icon(
                                        onPressed: () => Navigator.of(
                                          sheetContext,
                                        ).pop(starterTemplate),
                                        icon: const Icon(
                                          Icons.play_arrow_rounded,
                                        ),
                                        label: Text(
                                          l10n.trf('Start {title}', {
                                            'title': starterTemplate
                                                .localizedTitle(),
                                          }),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      active.localizedTitle(),
                                      style: theme.textTheme.titleLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.w800,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      l10n.trf(
                                        '{done}/{total} days completed',
                                        <String, Object>{
                                          'done': active.completedDaysCount,
                                          'total': active.durationDays,
                                        },
                                      ),
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    SparkProgressBar(value: active.progress),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        if (!active.isCompleted &&
                                            !active.hasLoggedDate(_todayKey()))
                                          Expanded(
                                            child: FilledButton.icon(
                                              onPressed: () async {
                                                Navigator.of(
                                                  sheetContext,
                                                ).pop();
                                                await _startQuickTaskFromNudge();
                                              },
                                              icon: const Icon(
                                                Icons.bolt_rounded,
                                              ),
                                              label: Text(
                                                l10n.tr('Start today spark'),
                                              ),
                                            ),
                                          ),
                                        if (!active.isCompleted &&
                                            !active.hasLoggedDate(_todayKey()))
                                          const SizedBox(width: 8),
                                        TextButton(
                                          onPressed: () async {
                                            await _repo.clearActiveChallenge();
                                            if (!mounted) return;
                                            _updateState(
                                              () => _activeChallenge = null,
                                            );
                                            Navigator.of(sheetContext).pop();
                                            ScaffoldMessenger.of(
                                              context,
                                            ).showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n.tr(
                                                    'Active challenge removed.',
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                          child: Text(l10n.tr('Remove')),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selected == null) return;
    if (current != null &&
        !current.isCompleted &&
        current.templateId == selected.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.trf('{title} is already active.', <String, Object>{
              'title': selected.localizedTitle(),
            }),
          ),
        ),
      );
      return;
    }
    final started = ActiveChallenge.fromTemplate(
      template: selected,
      startDateKey: _todayKey(),
    );
    await _repo.saveActiveChallenge(started);
    if (!mounted) return;
    _updateState(() => _activeChallenge = started);
    _track('challenge_started', {
      'challenge_id': started.templateId,
      'duration_days': started.durationDays,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          context.l10n.trf('{title} challenge started.', <String, Object>{
            'title': selected.localizedTitle(),
          }),
        ),
      ),
    );
  }

  Future<void> _openWeeklyPlanSheet({
    bool autoPrompt = false,
    String? forceForWeek,
  }) async {
    await _calendar.check();
    if (!mounted || !_calendar.isCurrent) return;
    final originDay = _calendar.loadedPeriod?.dayKey;
    final weekKey = forceForWeek ?? _repo.currentWeekKey();
    final plan = await _repo.getWeeklyPlan(weekKey: weekKey);
    final initialTargets = {
      'mind': plan?.targets['mind'] ?? 0,
      'body': plan?.targets['body'] ?? 0,
      'growth': plan?.targets['growth'] ?? 0,
      'calm': plan?.targets['calm'] ?? 0,
      'health': plan?.targets['health'] ?? 0,
    };

    if (!mounted) return;
    final result = await showModalBottomSheet<Map<String, int>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return WeeklyPlanSheet(
          initialTargets: initialTargets,
          onSave: (targets) => Navigator.of(sheetContext).pop(targets),
          onSkip: () => Navigator.of(sheetContext).pop(),
          showSkip: autoPrompt,
        );
      },
    );

    if (result == null) return;

    await _runCalendarAction(
      originDay,
      (_) => _saveWeeklyPlanTargets(result, weekKey, plan),
    );
  }

  Future<void> _saveWeeklyPlanTargets(
    Map<String, int> result,
    String weekKey,
    WeeklyPlan? plan,
  ) async {
    final cleaned = <String, int>{};
    for (final entry in result.entries) {
      if (entry.value > 0) {
        cleaned[entry.key] = entry.value;
      }
    }

    if (cleaned.isEmpty) {
      await _repo.clearWeeklyPlan();
      if (!mounted) return;
      _updateState(() {
        _weeklyWeekKey = weekKey;
        _weeklyTargets = {};
        _weeklyDone = {};
      });
      _track('weekly_plan_updated', {'has_targets': false, 'target_total': 0});
      return;
    }

    final hadPlan = plan != null && plan.targets.isNotEmpty;
    final weeklyPlan = WeeklyPlan(weekKey: weekKey, targets: cleaned);
    await _repo.saveWeeklyPlan(weeklyPlan);
    final progress = await _repo.getWeeklyProgress(weekKey: weekKey);
    final filteredDone = _filterWeeklyDoneByTargets(
      done: progress.done,
      targets: cleaned,
    );
    if (!mounted) return;
    _updateState(() {
      _weeklyWeekKey = weekKey;
      _weeklyTargets = cleaned;
      _weeklyDone = filteredDone;
    });

    final total = cleaned.values.fold<int>(0, (sum, value) => sum + value);
    _track(hadPlan ? 'weekly_plan_updated' : 'weekly_plan_created', {
      'target_total': total,
      'categories': cleaned.length,
    });
    if (!hadPlan) {
      _track('first_weekly_plan_created', {
        'target_total': total,
        'categories': cleaned.length,
      });
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _tr('Weekly plan saved: {done}/{total}', {
            'done': _weeklyDoneTotal(),
            'total': total,
          }),
        ),
      ),
    );
  }

  int _weeklyDoneTotal() => _weeklyDone.values.fold<int>(0, (s, v) => s + v);

  int _weeklyTargetTotal() =>
      _weeklyTargets.values.fold<int>(0, (s, v) => s + v);

  void _showWeeklyPlanInAppNotice({
    required int doneTotal,
    required int targetTotal,
    required bool completed,
  }) {
    // Weekly progress is now shown as a persistent mini bar on Home.
    if (!mounted || targetTotal <= 0) return;
  }

  Map<String, int> _filterWeeklyDoneByTargets({
    required Map<String, int> done,
    required Map<String, int> targets,
  }) {
    // Filter only the active-plan view; keep all earned progress in storage.
    if (done.isEmpty || targets.isEmpty) return const <String, int>{};
    final filtered = <String, int>{};
    for (final entry in done.entries) {
      final target = targets[entry.key] ?? 0;
      if (target <= 0) continue;
      final value = entry.value;
      if (value <= 0) continue;
      filtered[entry.key] = value;
    }
    return filtered;
  }

  void _applyAddTaskResult(AddTaskResult result) {
    _updateState(() {
      _today = result.updated;
      _completed[result.task.id] = false;
      _syncCompletedMap();
      _dailyAddCount = result.newCount;
      _premiumActive = result.premiumActive;
      _customCategory = result.task.category;
      _customDifficulty = result.task.difficulty;
      _customDuration = result.task.durationMinutes;
    });
    _repo.saveCompletedMap(_completed);
    unawaited(_syncHomeWidgetSnapshot());
  }

  void _applyAiResponse(AiTaskResponse response) {
    if (!response.success) return;
    final updated = response.updated!;
    final added = response.added ?? const <Task>[];
    _updateState(() {
      _today = updated;
      for (final task in added) {
        _completed[task.id] = false;
      }
      _syncCompletedMap();
      _dailyAddCount = response.newCount ?? _dailyAddCount;
      if (added.isNotEmpty) {
        final last = added.last;
        _customCategory = last.category;
        _customDifficulty = last.difficulty;
        _customDuration = last.durationMinutes;
      }
    });
    _repo.saveCompletedMap(_completed);
    unawaited(_syncHomeWidgetSnapshot());
  }

  void _syncCompletedMap() {
    final ids = _today.map((t) => t.id).toSet();
    _completed = {for (final id in ids) id: _completed[id] ?? false};
  }

  Future<void> _syncHomeWidgetSnapshot() async {
    final done = _today.where((t) => _completed[t.id] == true).length;
    final remainingTasks = max(_dailyGoal() - done, 0);
    final timerActive = _activeTimerTask != null;
    final timerRemaining = _activeTimerFinished
        ? 0
        : _activeTimerRemaining.inSeconds;
    await HomeWidgetService.instance.updateSnapshot(
      remainingTasks: remainingTasks,
      timerActive: timerActive,
      timerFinished: timerActive && _activeTimerFinished,
      timerTaskTitle: _activeTimerTask?.title,
      timerRemainingSec: timerRemaining,
    );
  }

  void _log(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }

  void _track(String event, [Map<String, Object?> params = const {}]) {
    unawaited(AnalyticsService.instance.logEvent(event, params: params));
  }

  void _trackMany(
    List<String> events, [
    Map<String, Object?> params = const {},
  ]) {
    for (final event in events) {
      _track(event, params);
    }
  }

  void _trackTaskCreated({
    required Task task,
    required String source,
    String? packId,
  }) {
    _track('task_created', {
      'task_id': task.id,
      'category': task.category,
      'difficulty': task.difficulty,
      'duration_sec': task.totalDurationSeconds,
      'source': source,
      'is_custom': task.isCustom,
      'ai_suggested': task.aiSuggested,
      'premium_only': task.premiumOnly,
      'pack_id': packId,
    });
  }

  Future<void> _syncPremiumTopics([bool? premiumActive]) async {
    try {
      await _controller.syncNotificationTopics(
        premiumActive: premiumActive ?? _premiumActive,
      );
    } catch (_) {
      // Best-effort: ignore topic sync errors.
    }
  }

  int _taskXpReward(Task task) {
    return task.xpReward;
  }

  String _shortDurationLabel(Task task) {
    final seconds = task.totalDurationSeconds;
    if (seconds < 60) return '$seconds sec';
    if (seconds % 60 == 0) {
      final mins = seconds ~/ 60;
      return '$mins min';
    }
    final mins = seconds ~/ 60;
    final sec = seconds % 60;
    return '${mins}m ${sec}s';
  }

  Task? _nextMicroStepSuggestion({required String completedTaskId}) {
    final candidates = _today
        .where(
          (task) => task.id != completedTaskId && _completed[task.id] != true,
        )
        .toList();
    if (candidates.isEmpty) return null;
    int difficultyRank(String value) {
      switch (value) {
        case 'easy':
          return 0;
        case 'medium':
          return 1;
        case 'hard':
          return 2;
        default:
          return 1;
      }
    }

    candidates.sort((a, b) {
      final durationCompare = a.totalDurationSeconds.compareTo(
        b.totalDurationSeconds,
      );
      if (durationCompare != 0) return durationCompare;
      return difficultyRank(
        a.difficulty,
      ).compareTo(difficultyRank(b.difficulty));
    });
    return candidates.first;
  }

  Map<String, int> _weeklyRemainingByCategory() {
    if (_weeklyTargets.isEmpty) return const <String, int>{};
    final remaining = <String, int>{};
    for (final entry in _weeklyTargets.entries) {
      final target = entry.value;
      if (target <= 0) continue;
      final done = _weeklyDone[entry.key] ?? 0;
      final left = max(target - done, 0);
      if (left > 0) {
        remaining[entry.key] = left;
      }
    }
    return remaining;
  }

  Future<_NextBestSparkSuggestion?> _resolveNextBestSparkSuggestion() async {
    final l10n = context.l10n;
    final pool = await _loadEffectivePool();
    if (pool.isEmpty) return null;

    final todayKey = _todayKey();
    final lastSeenDate = await _repo.getLastSeenDate();
    final lastSeenIds = await _repo.getLastSeenTaskIds();
    final avoidFromLastSeen = lastSeenDate == todayKey
        ? lastSeenIds.toSet()
        : <String>{};
    final currentIds = _today.map((task) => task.id).toSet();
    final avoidIds = currentIds.union(avoidFromLastSeen);

    var candidates = pool
        .where((task) => !avoidIds.contains(task.id))
        .toList(growable: false);
    if (candidates.isEmpty) {
      candidates = pool
          .where((task) => !currentIds.contains(task.id))
          .toList(growable: false);
    }
    if (candidates.isEmpty) return null;

    final remainingByCategory = _weeklyRemainingByCategory();
    final categoryCounts = await _repo.getCategoryCounts();

    int difficultyWeight(String difficulty) {
      switch (difficulty) {
        case 'easy':
          return 26;
        case 'medium':
          return 12;
        case 'hard':
          return 0;
        default:
          return 8;
      }
    }

    double score(Task task) {
      final weeklyBoost = (remainingByCategory[task.category] ?? 0) * 160.0;
      final affinity = min(categoryCounts[task.category] ?? 0, 40) * 2.2;
      final quickWin = max(0.0, (220 - task.totalDurationSeconds) / 6);
      final difficulty = difficultyWeight(task.difficulty).toDouble();
      final specialBoost = task.isSpecial ? 7.0 : 0.0;
      return weeklyBoost + affinity + quickWin + difficulty + specialBoost;
    }

    final ranked = [...candidates]
      ..sort((a, b) {
        final scoreCompare = score(b).compareTo(score(a));
        if (scoreCompare != 0) return scoreCompare;
        final durationCompare = a.totalDurationSeconds.compareTo(
          b.totalDurationSeconds,
        );
        if (durationCompare != 0) return durationCompare;
        return a.title.compareTo(b.title);
      });

    final best = ranked.first;
    final weeklyLeftForCategory = remainingByCategory[best.category] ?? 0;
    final seconds = best.totalDurationSeconds;
    final durationLabel = seconds < 60
        ? l10n.secondsLabel(seconds)
        : seconds % 60 == 0
        ? l10n.minuteShortLabel(seconds ~/ 60)
        : '${l10n.minuteShortLabel(seconds ~/ 60)} ${l10n.secondsLabel(seconds % 60)}';
    final reason = weeklyLeftForCategory > 0
        ? l10n.trf('Supports your weekly {category} goal.', {
            'category': l10n.categoryBadgeLabel(best.category),
          })
        : l10n.trf('A quick {duration} task at your pace.', {
            'duration': durationLabel,
          });
    return _NextBestSparkSuggestion(task: best, reason: reason);
  }

  Future<bool> _addAndStartNextBestSpark({
    _NextBestSparkSuggestion? suggestion,
  }) async {
    final resolved = suggestion ?? await _resolveNextBestSparkSuggestion();
    final task = resolved?.task.newAssignment();
    if (task == null) {
      if (mounted) _showSnack(_tr('No next spark suggestion right now.'));
      return false;
    }
    if (_today.any((item) => item.id == task.id)) {
      if (mounted) _showSnack(_tr('That spark is already in your list.'));
      return false;
    }

    final updated = [..._today, task];
    await _repo.saveSelectedTasks(updated);
    await _controller.updateLastSeen(dateKey: _todayKey(), tasks: [task]);

    if (!mounted) return false;
    _updateState(() {
      _today = updated;
      _completed[task.id] = false;
      _syncCompletedMap();
    });
    await _repo.saveCompletedMap(_completed);
    unawaited(_syncHomeWidgetSnapshot());
    _trackTaskCreated(task: task, source: 'next_best_spark');
    _track('next_best_spark_added', {
      'task_id': task.id,
      'category': task.category,
      'duration_sec': task.totalDurationSeconds,
      'difficulty': task.difficulty,
    });
    await _startTaskTimer(task);
    if (!mounted) return false;
    _showSnack(_tr('Next best spark started.'));
    return true;
  }

  Future<void> _showTaskCompletionMomentum({
    required Task task,
    required int completedToday,
    required String completionChainId,
    required int remainingActionCount,
    Task? secondStepSuggestion,
    int? weeklyDoneTotal,
    int? weeklyTargetTotal,
  }) async {
    if (!mounted) return;

    final l10n = context.l10n;
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;
    final dailyGoal = max(max(_dailyGoal(), completedToday), 1);
    final done = completedToday.clamp(0, dailyGoal);
    final activationMoment = done == 1;
    final hasSecondStepSuggestion =
        activationMoment && secondStepSuggestion != null;
    _track('completion_reinforcement_shown', {
      'chain_id': completionChainId,
      'task_id': task.id,
      'completed_today': done,
      'remaining_actions': remainingActionCount,
      'activation_moment': activationMoment,
      'has_second_step': hasSecondStepSuggestion,
    });
    if (hasSecondStepSuggestion) {
      _track('activation_second_step_suggested', {
        'chain_id': completionChainId,
        'suggested_task_id': secondStepSuggestion.id,
        'suggested_duration_sec': secondStepSuggestion.totalDurationSeconds,
      });
    }

    final controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1320),
    );

    late OverlayEntry entry;
    var dismissed = false;
    final closeCompleter = Completer<void>();

    Future<void> dismissOverlay({bool animateToEnd = true}) async {
      if (dismissed) return;
      dismissed = true;
      if (animateToEnd) {
        try {
          if (controller.status != AnimationStatus.completed) {
            await controller.animateTo(
              1.0,
              duration: const Duration(milliseconds: 160),
              curve: Curves.easeInOut,
            );
          }
        } catch (_) {}
      }
      if (entry.mounted) {
        entry.remove();
      }
      controller.dispose();
      if (!closeCompleter.isCompleted) {
        closeCompleter.complete();
      }
    }

    entry = OverlayEntry(
      builder: (context) {
        final theme = Theme.of(context);
        final scheme = theme.colorScheme;
        final accent = RewardColors.accent(scheme);
        return BlockSemantics(
          child: FocusScope(
            autofocus: true,
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, child) {
                final t = controller.value;
                final intro = Curves.easeOutCubic.transform(
                  (t / 0.36).clamp(0.0, 1.0),
                );
                final outroT = ((t - 0.84) / 0.16).clamp(0.0, 1.0);
                final fadeOut = t < 0.86
                    ? 1.0
                    : 1 -
                          Curves.easeIn.transform(
                            ((t - 0.86) / 0.14).clamp(0.0, 1.0),
                          );
                final burst = Curves.easeOut.transform(
                  (t / 0.28).clamp(0.0, 1.0),
                );
                final ringProgress = ui.lerpDouble(
                  ((done - 1).clamp(0, dailyGoal) / dailyGoal),
                  done / dailyGoal,
                  Curves.easeOutCubic.transform((t / 0.54).clamp(0.0, 1.0)),
                )!;
                final cardScale = ui.lerpDouble(
                  ui.lerpDouble(0.92, 1.0, intro)!,
                  0.965,
                  Curves.easeIn.transform(outroT),
                )!;
                final ctaOpacity = Curves.easeOut.transform(
                  ((t - 0.28) / 0.2).clamp(0.0, 1.0),
                );

                return Opacity(
                  opacity: fadeOut,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: ModalBarrier(
                          color: Colors.black.withOpacity(0.28),
                          dismissible: false,
                          barrierSemanticsDismissible: false,
                        ),
                      ),
                      SafeArea(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return Align(
                                alignment: Alignment.bottomCenter,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: 382,
                                    maxHeight: constraints.maxHeight,
                                  ),
                                  child: Transform.scale(
                                    scale: cardScale,
                                    alignment: Alignment.bottomCenter,
                                    child: Container(
                                      width: double.infinity,
                                      clipBehavior: Clip.antiAlias,
                                      decoration:
                                          HomeCardStyle.decoration(
                                            scheme,
                                          ).copyWith(
                                            borderRadius:
                                                HomeCardStyle.heroBorderRadius,
                                          ),
                                      child: SingleChildScrollView(
                                        padding: const EdgeInsets.all(20),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Stack(
                                                  alignment: Alignment.center,
                                                  children: [
                                                    CustomPaint(
                                                      size: const Size(72, 72),
                                                      painter:
                                                          _SoftBurstPainter(
                                                            progress: burst,
                                                            color: accent,
                                                          ),
                                                    ),
                                                    Container(
                                                      width: 50,
                                                      height: 50,
                                                      decoration: BoxDecoration(
                                                        shape: BoxShape.circle,
                                                        color: accent
                                                            .withOpacity(0.16),
                                                      ),
                                                      child: Center(
                                                        child: _DrawnCheckIcon(
                                                          progress: burst,
                                                          color:
                                                              RewardColors.foreground(
                                                                scheme,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    l10n.niceYouShowedUp,
                                                    style: theme
                                                        .textTheme
                                                        .titleLarge
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          height: 1.24,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 10),
                                            Row(
                                              children: [
                                                _MomentumRing(
                                                  progress: ringProgress,
                                                  color: accent,
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    l10n.sparksToday(
                                                      done,
                                                      dailyGoal,
                                                    ),
                                                    style: theme
                                                        .textTheme
                                                        .titleSmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w800,
                                                          color:
                                                              scheme.onSurface,
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 12),
                                            Opacity(
                                              opacity: ctaOpacity,
                                              child: SizedBox(
                                                width: double.infinity,
                                                child: FilledButton(
                                                  style: FilledButton.styleFrom(
                                                    minimumSize:
                                                        const Size.fromHeight(
                                                          52,
                                                        ),
                                                  ),
                                                  onPressed: () {
                                                    _track(
                                                      'completion_reinforcement_cta',
                                                      {
                                                        'chain_id':
                                                            completionChainId,
                                                        'action': 'done',
                                                        'remaining_actions':
                                                            remainingActionCount,
                                                        if (hasSecondStepSuggestion)
                                                          'suggested_task_id':
                                                              secondStepSuggestion
                                                                  .id,
                                                      },
                                                    );
                                                    unawaited(() async {
                                                      await dismissOverlay();
                                                      if (hasSecondStepSuggestion) {
                                                        await _showSecondSparkDecision(
                                                          completionChainId:
                                                              completionChainId,
                                                          remainingActionCount:
                                                              remainingActionCount,
                                                          secondStepSuggestion:
                                                              secondStepSuggestion,
                                                        );
                                                      }
                                                    }());
                                                  },
                                                  child: Text(
                                                    l10n.done,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );

    unawaited(HapticFeedback.selectionClick());
    overlay.insert(entry);
    unawaited(() async {
      try {
        await controller.animateTo(
          0.82,
          duration: const Duration(milliseconds: 920),
          curve: Curves.easeOutCubic,
        );
      } catch (_) {}
    }());
    await closeCompleter.future;
  }

  Future<void> _showSecondSparkDecision({
    required String completionChainId,
    required int remainingActionCount,
    required Task secondStepSuggestion,
  }) async {
    if (!mounted) return;

    final l10n = context.l10n;

    final localizedTitle = _repo.localizeTaskTitleForCurrentLocale(
      secondStepSuggestion.title,
      category: secondStepSuggestion.category,
      taskId: secondStepSuggestion.id,
    );

    final startSecond = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22),
          child: SparkHeroCard(
            category: secondStepSuggestion.category,
            child: Builder(
              builder: (context) {
                final theme = Theme.of(context);
                final scheme = theme.colorScheme;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 80),
                      child: Text(
                        l10n.tr('Start your second spark?'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.tr(
                        'You can keep going now or leave it ready for later.',
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: HomeCardStyle.innerBorderRadius,
                        color: Colors.white.withOpacity(0.12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white.withOpacity(0.14),
                            ),
                            child: TaskCategoryStyle.iconWidget(
                              secondStepSuggestion.category,
                              size: 20,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localizedTitle,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _shortDurationLabel(secondStepSuggestion),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: scheme.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    SparkHeroButton(
                      label: l10n.tr('Start second spark'),
                      icon: Icons.play_arrow_rounded,
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                    ),
                    const SizedBox(height: 6),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      child: Text(l10n.iAmDoneForToday),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (startSecond == true) {
      _track('completion_reinforcement_cta', {
        'chain_id': completionChainId,
        'action': 'start_second_step',
        'remaining_actions': remainingActionCount,
        'suggested_task_id': secondStepSuggestion.id,
      });
      await _startTaskTimer(secondStepSuggestion);
      return;
    }

    _track('completion_reinforcement_cta', {
      'chain_id': completionChainId,
      'action': 'done_for_today',
      'remaining_actions': remainingActionCount,
      'suggested_task_id': secondStepSuggestion.id,
    });
    _finishFlowForToday();
  }

  Widget _buildEndDrawer() {
    Theme.of(context);
    final isDark = ThemeService.instance.mode.value == ThemeMode.dark;
    final themeUnlocked = LevelUnlocks.canUseThemeSwitcher(_level);
    final selectedLocale = LocaleService.instance.locale.value;

    return ModernDrawer(
      isDark: isDark,
      showDebugTools: _showDebugTools,
      profileName: _profileName,
      profileAvatar: _profileAvatar,
      currentStreak: _streak,
      totalSparksLit: _totalSparksLit,
      currentLevel: _level,
      totalXp: _totalXp,
      xpInLevel: _xpInLevel,
      xpToNextLevel: _xpToNextLevel,
      earnedBadgeCount: _earnedBadgesCount,
      badgeGoalCount: _HomeScreenState._badgeGoalCount,
      weeklyDoneCount: _weeklyDoneTotal(),
      weeklyGoalCount: _weeklyTargetTotal(),
      themeUnlocked: themeUnlocked,
      themeUnlockLevel: LevelUnlocks.themeSwitcherLevel,
      onToggleTheme: _toggleTheme,
      onOpenAddSpark: _openAddTaskSheet,
      onRefreshTasks: _refreshTasks,
      onEditProfile: _openProfileEditor,
      onOpenProfile: _openProfileScreen,
      onOpenReferral: _openReferralFromDrawer,
      onOpenBadges: _openBadges,
      onOpenWeeklyPlan: () => _openWeeklyPlanSheet(),
      onOpenContact: _openContact,
      onOpenRateUs: () => _openRateApp(source: 'drawer'),
      onSendTestNotification: _sendTestNotification,
      onOpenDailyMoodSheet: _openDailyMoodSheetDebug,
      onOpenChallenges: _openChallengeModeSheet,
      onOpenPremium: _openPremiumPerksSheet,
      selectedLocale: selectedLocale,
      onOpenLanguagePicker: _openLanguagePicker,
      reminderEnabled: _reminderEnabled,
      onToggleReminder: _toggleReminder,
    );
  }

  Future<void> _toggleReminder() async {
    final next = !_reminderEnabled;
    if (next &&
        !await NotificationService.instance.ensureNotificationsEnabled()) {
      if (mounted) {
        _showSnack(_tr('Allow notifications in your phone settings first.'));
      }
      return;
    }
    await _repo.setReminderEnabled(next);
    await _controller.applyReminderEnabled(next);
    // The daily push from the server follows the same setting.
    unawaited(LocaleService.instance.syncPushLanguage());
    _track('daily_reminder_toggled', {'enabled': next});
    if (!mounted) return;
    _updateState(() => _reminderEnabled = next);
    _showSnack(
      _tr(next ? 'Daily reminders are on.' : 'Daily reminders are off.'),
    );
  }

  void _toggleTheme() {
    if (!LevelUnlocks.canUseThemeSwitcher(_level)) {
      final message = LevelUnlocks.unlockedAtLabel(
        level: LevelUnlocks.themeSwitcherLevel,
        featureName: 'Theme switcher',
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_tr(message))));
      return;
    }
    ThemeService.instance.toggle();
    if (mounted) {
      _updateState(() {});
    }
  }

  void _openBadges() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BadgesScreen()),
    );
  }

  void _openReferralFromDrawer() {
    _openProfileScreen(openReferralOnLoad: true);
  }

  void _openProfileScreen({bool openReferralOnLoad = false}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(
          profileName: _profileName,
          profileAvatar: _profileAvatar,
          currentStreak: _streak,
          currentLevel: _level,
          totalXp: _totalXp,
          xpInLevel: _xpInLevel,
          xpToNextLevel: _xpToNextLevel,
          openReferralOnLoad: openReferralOnLoad,
        ),
      ),
    ).then((_) async {
      final latest = await _repo.getProfileName();
      final latestAvatar = await _repo.getProfileAvatar();
      final premiumStatus = await _controller.loadPremiumStatus();
      if (!mounted) return;
      _updateState(() {
        _profileName = latest ?? '';
        _profileAvatar = latestAvatar;
        _premiumActive = premiumStatus.premiumActive;
        _premiumUntil = premiumStatus.premiumUntil;
        _noAdsUntil = premiumStatus.noAdsUntil;
      });
      await _syncPremiumTopics(_premiumActive);
    });
  }

  void _openContact() {
    _openInstagramContact();
  }

  Future<void> _openRateApp({String source = 'manual'}) async {
    final scheme = Theme.of(context).colorScheme;
    final l10n = context.l10n;
    try {
      final available = await _inAppReview.isAvailable();
      if (available) {
        await _inAppReview.requestReview();
      } else {
        await _inAppReview.openStoreListing();
      }
      _track('rate_app_tapped', {'source': source});
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.tr('Unable to open rating right now.')),
          backgroundColor: scheme.error,
        ),
      );
    }
  }

  Future<void> _maybePromptForRating({required String trigger}) async {
    if (!mounted || _ratePromptOpen) return;
    if (await _repo.hasShownRatePromptFor(trigger)) return;
    if (!mounted || _ratePromptOpen) return;

    _updateState(() => _ratePromptOpen = true);
    try {
      final action = await showDialog<_RatePromptAction>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: Text(_tr('Enjoying Sparkio?')),
            content: Text(
              _tr('Your progress is great. Would you like to rate the app?'),
            ),
            actions: [
              TextButton(
                onPressed: () =>
                    Navigator.of(dialogContext).pop(_RatePromptAction.later),
                child: Text(_tr('Later')),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.of(dialogContext).pop(_RatePromptAction.rateNow),
                child: Text(_tr('Rate now')),
              ),
            ],
          );
        },
      );

      await _repo.markRatePromptShownFor(trigger);
      if (!mounted) return;

      if (action == _RatePromptAction.rateNow) {
        _track('rate_prompt_accepted', {'trigger': trigger});
        await _openRateApp(source: trigger);
        return;
      }

      _track('rate_prompt_dismissed', {'trigger': trigger});
    } finally {
      if (mounted) {
        _updateState(() => _ratePromptOpen = false);
      } else {
        _ratePromptOpen = false;
      }
    }
  }

  Future<void> _openInstagramContact() async {
    final scheme = Theme.of(context).colorScheme;
    try {
      final opened = await launchUrl(
        _HomeScreenState._instagramUri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr('Unable to open Instagram right now.')),
            backgroundColor: scheme.error,
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_tr('Unable to open Instagram right now.')),
          backgroundColor: scheme.error,
        ),
      );
    }
  }

  // ignore: unused_element
  String _formatRemaining(DateTime? until) {
    if (until == null) return _tr('Inactive');
    final now = DateTime.now();
    if (!until.isAfter(now)) return _tr('Expired');
    final diff = until.difference(now);
    if (diff.inDays >= 1) {
      final days = diff.inDays;
      final hours = diff.inHours % 24;
      return _tr('{days}d {hours}h', {'days': days, 'hours': hours});
    }
    if (diff.inHours >= 1) {
      final hours = diff.inHours;
      final mins = diff.inMinutes % 60;
      return _tr('{hours}h {minutes}m', {'hours': hours, 'minutes': mins});
    }
    return _tr('{minutes}m', {'minutes': diff.inMinutes});
  }

  Future<void> _grantSpecialTask() async {
    if (_today.any((t) => t.isSpecial)) return;

    final special = Task(
      id: 'special_${DateTime.now().millisecondsSinceEpoch}',
      title: _repo.localizeTaskTitleForCurrentLocale(
        'Special Spark: try something new today',
        category: 'growth',
      ),
      category: 'growth',
      isSpecial: true,
      aiSuggested: true,
      difficulty: 'medium',
      durationMinutes: 7,
    ).newAssignment();

    final updated = [..._today, special];
    await _repo.saveSelectedTasks(updated);
    if (!mounted) return;
    _updateState(() {
      _today = updated;
      _completed[special.id] = false;
    });
  }

  // ignore: unused_element
  Future<void> _watchAdForReward({
    required Duration duration,
    required bool noAds,
  }) async {
    if (_rewardBusy) return;
    _track('rewarded_watch_started', {
      'reward_type': noAds ? 'no_ads' : 'premium',
    });
    _updateState(() => _rewardBusy = true);
    final scheme = Theme.of(context).colorScheme;

    try {
      final result = await _controller.watchAdForReward(
        duration: duration,
        noAds: noAds,
      );

      if (!result.success) {
        _track('rewarded_watch_failed', {
          'reward_type': noAds ? 'no_ads' : 'premium',
          'reason': result.failure?.name ?? 'unknown',
        });
        if (mounted) {
          final message = result.failure == RewardFailure.notReady
              ? 'Could not load ad. Try again later.'
              : 'Watch the full ad to unlock.';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_tr(message)),
              backgroundColor: result.failure == RewardFailure.notReady
                  ? scheme.error
                  : null,
            ),
          );
        }
        return;
      }

      final status = result.status!;
      _track('rewarded_watch_completed', {
        'reward_type': noAds ? 'no_ads' : 'premium',
        'premium_active': status.premiumActive,
      });
      _track('rewarded_watched', {'reward_type': noAds ? 'no_ads' : 'premium'});
      if (!noAds && !_premiumActive && status.premiumActive) {
        _track('premium_started', {'source': 'rewarded'});
      }
      if (!mounted) return;
      _updateState(() {
        _premiumActive = status.premiumActive;
        _premiumUntil = status.premiumUntil;
        _noAdsUntil = status.noAdsUntil;
      });
      await _syncPremiumTopics(_premiumActive);

      await _grantSpecialTask();

      if (mounted) {
        // Close the perks sheet so the user sees updated status on reopen.
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _tr(noAds ? 'No ads unlocked.' : 'Premium unlocked.'),
            ),
            backgroundColor: scheme.primary,
          ),
        );
      }
    } finally {
      if (mounted) _updateState(() => _rewardBusy = false);
    }
  }

  Future<bool> _addCustomTask(
    String title,
    String category,
    String difficulty,
    int durationMinutes,
  ) async {
    final result = await _controller.addCustomTaskWithLimit(
      title: title,
      category: category,
      difficulty: difficulty,
      durationMinutes: durationMinutes,
      current: _today,
      dailyAddCount: _dailyAddCount,
    );

    if (!result.success) {
      final message = switch (result.failure) {
        AddTaskFailure.limitReached => result.message ?? 'Daily limit reached.',
        AddTaskFailure.lowQualityTitle =>
          result.message ??
              'Task is too vague. Try action + outcome (e.g. Drink one glass of water).',
        null => 'Could not add task.',
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_tr(message))));
      return false;
    }

    final data = result.data!;
    _applyAddTaskResult(data);
    _trackTaskCreated(task: data.task, source: 'manual');

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_tr('Task added.'))));
    return true;
  }

  Future<void> _generateAiTask() async {
    final result = await _controller.generateAiTask(
      category: _customCategory,
      current: _today,
    );

    if (!result.success) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_tr('AI tasks are Premium only.'))),
      );
      return;
    }

    _applyAiResponse(result);
    final added = result.added ?? const <Task>[];
    if (added.isNotEmpty) {
      final task = added.first;
      _trackTaskCreated(task: task, source: 'ai');
      _track('ai_suggestion_used', {
        'task_id': task.id,
        'category': task.category,
        'difficulty': task.difficulty,
        'duration_sec': task.totalDurationSeconds,
        'source': 'task_add_sheet',
      });
    }

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_tr('AI task added.'))));
    }
  }

  Future<bool> _applyTaskPack(String packId) async {
    final response = await _controller.applyTaskPack(
      packId: packId,
      current: _today,
      dailyAddCount: _dailyAddCount,
    );

    if (!response.success) {
      final message = response.message ?? 'Could not apply task pack.';
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_tr(message))));
      }
      _track('task_pack_apply_failed', {
        'pack_id': packId,
        'reason': response.failure?.name ?? 'unknown',
      });
      return false;
    }

    final added = response.added!;
    _updateState(() {
      _today = response.updated!;
      for (final task in added) {
        _completed[task.id] = false;
      }
      _syncCompletedMap();
      _dailyAddCount = response.newCount!;
      _premiumActive = response.premiumActive ?? _premiumActive;
      if (added.isNotEmpty) {
        final last = added.last;
        _customCategory = last.category;
        _customDifficulty = last.difficulty;
        _customDuration = last.durationMinutes;
      }
    });
    await _repo.saveCompletedMap(_completed);
    unawaited(_syncHomeWidgetSnapshot());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr('Tasks added from pack: {count}', {'count': added.length}),
          ),
        ),
      );
    }
    for (final task in added) {
      _trackTaskCreated(
        task: task,
        source: 'task_pack',
        packId: response.packId ?? packId,
      );
    }
    _track('task_pack_applied', {
      'pack_id': response.packId ?? packId,
      'added_count': added.length,
      'premium_active': _premiumActive,
    });
    return true;
  }

  Future<bool> _applyCreatorPack(String creatorPackId) async {
    final response = await _controller.applyCreatorPack(
      creatorPackId: creatorPackId,
      current: _today,
      dailyAddCount: _dailyAddCount,
      currentLevel: _level,
    );

    if (!response.success) {
      final message = response.message ?? 'Could not apply creator pack.';
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_tr(message))));
      }
      _track('creator_pack_apply_failed', {
        'creator_pack_id': creatorPackId,
        'reason': response.failure?.name ?? 'unknown',
      });
      return false;
    }

    final added = response.added!;
    _updateState(() {
      _today = response.updated!;
      for (final task in added) {
        _completed[task.id] = false;
      }
      _syncCompletedMap();
      _dailyAddCount = response.newCount!;
      _premiumActive = response.premiumActive ?? _premiumActive;
      if (added.isNotEmpty) {
        final last = added.last;
        _customCategory = last.category;
        _customDifficulty = last.difficulty;
        _customDuration = last.durationMinutes;
      }
    });
    await _repo.saveCompletedMap(_completed);
    unawaited(_syncHomeWidgetSnapshot());

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr('Tasks added from pack: {count}', {'count': added.length}),
          ),
        ),
      );
    }
    for (final task in added) {
      _trackTaskCreated(
        task: task,
        source: 'creator_pack',
        packId: response.packId ?? creatorPackId,
      );
    }
    _track('creator_pack_applied', {
      'creator_pack_id': response.packId ?? creatorPackId,
      'added_count': added.length,
      'premium_active': _premiumActive,
    });
    return true;
  }

  Future<void> _setCreatorPackSaved(String creatorPackId, bool saved) async {
    await _repo.setCreatorPackSaved(packId: creatorPackId, saved: saved);
    _track('creator_pack_saved_toggled', {
      'creator_pack_id': creatorPackId,
      'saved': saved,
    });
  }

  Future<void> _setCreatorPackRating(String creatorPackId, int rating) async {
    await _repo.setCreatorPackRating(packId: creatorPackId, rating: rating);
    _track('creator_pack_rated', {
      'creator_pack_id': creatorPackId,
      'rating': rating,
    });
  }

  Future<List<Task>> _loadEffectivePool() async {
    final result = await _controller.loadEffectivePool(
      currentPremiumActive: _premiumActive,
    );
    if (result.premiumChanged && mounted) {
      _updateState(() => _premiumActive = result.premiumActive);
      await _syncPremiumTopics(_premiumActive);
    }
    if (mounted) {
      _updateState(() => _poolError = result.poolError);
    }
    if (result.poolError != null && !_poolErrorShown && mounted) {
      _poolErrorShown = true;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_tr(result.poolError!))));
    }
    return result.pool;
  }

  Future<void> _retryLoadPool() async {
    _updateState(() {
      _poolErrorShown = false;
      _poolError = null;
    });
    await _calendar.check(force: true);
  }

  Future<void> _runRewardedAction({
    required Future<bool> Function() action,
    required String successMessage,
    required String failureMessage,
    Future<bool> Function()? isEligible,
  }) async {
    if (_rewardBusy) return;
    _updateState(() => _rewardBusy = true);

    // Never let someone watch an ad for a reward they cannot receive.
    if (isEligible != null && !await isEligible()) {
      if (mounted) {
        _showSnack(failureMessage);
        _updateState(() => _rewardBusy = false);
      }
      return;
    }

    final ready = await _controller.ensureRewardedReady();
    if (!ready) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr('Could not load ad. Try again later.'))),
        );
      }
      if (mounted) _updateState(() => _rewardBusy = false);
      return;
    }

    final unlocked = await _controller.showRewardedToUnlock();
    if (!unlocked) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr('Watch the full ad to unlock.'))),
        );
      }
      if (mounted) _updateState(() => _rewardBusy = false);
      return;
    }

    final ok = await action();
    if (!ok) {
      if (mounted) {
        _showSnack(failureMessage);
        _updateState(() => _rewardBusy = false);
      }
      return;
    }

    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(successMessage)));
      _updateState(() => _rewardBusy = false);
    }
  }

  Future<void> _showSkipGate({String? taskId}) async {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final choice = await showDialog<_SkipChoice>(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const SparkIconTile(icon: Icons.fast_forward_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _tr('Skip limit reached'),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          Navigator.of(context).pop(_SkipChoice.cancel),
                      icon: const Icon(Icons.close_rounded),
                      splashRadius: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _tr(
                    'You can skip 1 task per day on the free plan. Unlock more skips or go Premium.',
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: HomeCardStyle.secondaryForeground(scheme),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(_SkipChoice.premium),
                    icon: const Icon(Icons.star_rounded),
                    label: Text(_tr('Go Premium')),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(_SkipChoice.rewarded),
                    icon: const Icon(Icons.play_circle_fill_rounded),
                    label: Text(_tr('Watch ad for skip')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (choice == null || choice == _SkipChoice.cancel) return;
    if (choice == _SkipChoice.premium) {
      await _openSubscribeSheet();
      return;
    }

    await _runRewardedAction(
      action: () => _skipOneTask(bypassLimit: true, taskId: taskId),
      successMessage: _tr('Task skipped.'),
      failureMessage: _tr('No extra tasks available.'),
    );
  }

  Future<bool> _skipOneTask({bool bypassLimit = true, String? taskId}) async {
    final dateKey = _todayKey();
    final skipCount = await _repo.getSkipCount(dateKey);
    final maxSkips = _premiumActive ? _HomeScreenState._maxSkipsPerDay : 1;
    if (!bypassLimit && skipCount >= maxSkips) {
      if (!_premiumActive) {
        await _showSkipGate(taskId: taskId);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr('Daily skip limit reached.'))),
        );
      }
      return false;
    }

    if (_today.isEmpty) return false;

    int idx;
    if (taskId != null) {
      idx = _today.indexWhere((t) => t.id == taskId);
      if (idx == -1) return false;
    } else {
      final targetIndex = _today.indexWhere((t) => _completed[t.id] != true);
      idx = targetIndex == -1 ? 0 : targetIndex;
    }
    final removed = _today[idx];

    final pool = await _loadEffectivePool();
    final lastSeenDate = await _repo.getLastSeenDate();
    final lastSeenIds = await _repo.getLastSeenTaskIds();
    final avoidIds = lastSeenDate == _todayKey()
        ? lastSeenIds.toSet()
        : <String>{};
    final currentIds = _today.map((t) => t.id).toSet();

    final picked = _controller.pickTasksNoRepeat(
      pool: pool,
      count: 1,
      seedKey: 'skip_${DateTime.now().millisecondsSinceEpoch}',
      avoidIds: currentIds.union(avoidIds),
    );

    if (picked.isEmpty) return false;

    final updated = [..._today]..removeAt(idx);
    updated.insert(idx, picked.first.newAssignment());
    await _repo.saveSelectedTasks(updated);
    await _controller.updateLastSeen(
      dateKey: _todayKey(),
      tasks: [picked.first],
    );
    await _repo.incrementSkipCount(dateKey);

    if (!mounted) return false;
    _updateState(() {
      _today = updated;
      _completed.remove(removed.id);
    });
    _track('task_skipped', {
      'task_id': removed.id,
      'bypass_limit': bypassLimit,
      'premium_active': _premiumActive,
    });
    return true;
  }

  // ignore: unused_element
  Future<bool> _addExtraTask() async {
    final pool = await _loadEffectivePool();
    final lastSeenDate = await _repo.getLastSeenDate();
    final lastSeenIds = await _repo.getLastSeenTaskIds();
    final avoidIds = lastSeenDate == _todayKey()
        ? lastSeenIds.toSet()
        : <String>{};
    final currentIds = _today.map((t) => t.id).toSet();

    final picked = _controller.pickTasksNoRepeat(
      pool: pool,
      count: 1,
      seedKey: 'extra_${DateTime.now().millisecondsSinceEpoch}',
      avoidIds: currentIds.union(avoidIds),
    );

    if (picked.isEmpty) return false;

    final updated = [..._today, picked.first.newAssignment()];
    await _repo.saveSelectedTasks(updated);
    await _controller.updateLastSeen(
      dateKey: _todayKey(),
      tasks: [picked.first],
    );

    if (!mounted) return false;
    _updateState(() {
      _today = updated;
      _completed[picked.first.id] = false;
    });
    return true;
  }

  Future<bool> _canRecoverStreak() async {
    final lastDone = _parseDateKeyOrNull(await _repo.getLastCompletedDate());
    if (lastDone == null) return false;
    if (_dateDiffDays(lastDone, DateTime.now()) <= 1) return false;
    return await _repo.getStreakCount() > 0;
  }

  Future<bool> _recoverStreak() async {
    if (!await _canRecoverStreak()) return false;
    final now = DateTime.now();
    await _repo.setLastCompletedDate(
      DateFormat(
        'yyyy-MM-dd',
      ).format(DateTime(now.year, now.month, now.day - 1)),
    );
    final streak = await _repo.getStreakCount();
    if (mounted) _updateState(() => _streak = streak);
    return true;
  }

  Future<Uint8List> _captureShareBytes({GlobalKey? previewKey}) async {
    await WidgetsBinding.instance.endOfFrame;
    final key = previewKey ?? _sharePreviewKey;
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      throw StateError('Share card is not ready yet.');
    }
    final image = await boundary.toImage(pixelRatio: 3);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      throw StateError('Unable to capture share image.');
    }
    return byteData.buffer.asUint8List();
  }

  Future<File> _writeShareImage({
    GlobalKey? previewKey,
    String filePrefix = 'sparkio_share',
  }) async {
    final bytes = await _captureShareBytes(previewKey: previewKey);
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/${filePrefix}_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_tr(message))));
  }

  Future<bool> _shareImage({
    String? hint,
    GlobalKey? previewKey,
    String filePrefix = 'sparkio_streak',
    String? shareText,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 20));
      final file = await _writeShareImage(
        previewKey: previewKey,
        filePrefix: filePrefix,
      );
      final baseText = _tr('My Sparkio streak: {count} days.', {
        'count': _streak,
      });
      final text = shareText ?? (hint == null ? baseText : '$baseText ($hint)');
      await Share.shareXFiles([XFile(file.path)], text: text);
      return true;
    } catch (_) {
      if (mounted) _showSnack(_tr('Unable to share right now.'));
      return false;
    }
  }

  Future<void> _openShareSheet() async {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          decoration: HomeCardStyle.sheet(scheme),
          child: SafeArea(
            top: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SparkSheetHandle(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _tr('Share your streak'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      splashRadius: 18,
                    ),
                  ],
                ),
                Text(
                  _tr('Your progress, ready for stories.'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: HomeCardStyle.secondaryForeground(scheme),
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: HomeCardStyle.heroBorderRadius,
                  child: AspectRatio(
                    aspectRatio: 9 / 16,
                    child: RepaintBoundary(
                      key: _sharePreviewKey,
                      child: FittedBox(
                        fit: BoxFit.cover,
                        child: SizedBox(
                          width: 360,
                          height: 640,
                          child: StreakShareCard(
                            streak: _streak,
                            doneCount: _today
                                .where((t) => _completed[t.id] == true)
                                .length,
                            totalCount: _dailyGoal(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _shareImage,
                    icon: const Icon(Icons.ios_share_rounded, size: 20),
                    label: Text(_tr('Share')),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<String> _resolveAddTaskCtaVariant() async {
    final existing = await _repo.getAddTaskCtaVariant();
    if (existing != null) return existing;

    const variants = ['a', 'b', 'c'];
    final picked = variants[Random().nextInt(variants.length)];
    await _repo.setAddTaskCtaVariant(picked);
    _track('add_task_cta_variant_assigned', {'variant': picked});
    return picked;
  }

  Map<String, String> _addTaskCtaCopy(String variant) {
    switch (variant) {
      case 'a':
        return {
          'label': '\uD83D\uDD25 ${_tr('Start My Streak')}',
          'subtitle': _tr('Takes less than 5 seconds'),
        };
      case 'b':
        return {
          'label': '\u26A1 ${_tr('Create My Spark')}',
          'subtitle': _tr('Takes less than 5 seconds'),
        };
      case 'c':
        return {
          'label': '\u2728 ${_tr('Begin Today')}',
          'subtitle': _tr('Takes less than 5 seconds'),
        };
      default:
        return {
          'label': '\u26A1 ${_tr('Create My Spark')}',
          'subtitle': _tr('Takes less than 5 seconds'),
        };
    }
  }

  Future<void> _openAddTaskSheet() async {
    final ctaVariant = await _resolveAddTaskCtaVariant();
    final ctaCopy = _addTaskCtaCopy(ctaVariant);
    final creatorCatalog = await _controller.getCreatorPackCatalog(
      sort: CreatorPackCatalogSort.popular,
      currentLevel: _level,
    );
    final savedCreatorPackIds = await _repo.getSavedCreatorPackIds();
    final creatorPackRatings = await _repo.getCreatorPackRatings();
    final creatorPacks = creatorCatalog
        .map(
          (pack) => TaskAddSheetCreatorPack(
            id: pack.id,
            title: pack.title,
            creatorName: pack.creatorName,
            description: pack.description,
            toneKey: pack.toneKey,
            installs: pack.installs,
            rating: pack.rating,
            ratingCount: pack.ratingCount,
            isNew: pack.isNew,
            forYouScore: pack.forYouScore,
            releaseOrder: pack.releaseOrder,
            requiredLevel: pack.requiredLevel,
            isUnlocked: pack.isUnlocked,
            isSaved: savedCreatorPackIds.contains(pack.id),
            userRating: creatorPackRatings[pack.id],
          ),
        )
        .toList(growable: false);
    final freeSparkSlotLimit = await _repo.getFreeSparkSlotLimit(
      premiumActive: false,
    );
    unawaited(
      AnalyticsService.instance.setUserProperty(
        name: 'add_task_cta_variant',
        value: ctaVariant,
      ),
    );
    final freeSparkLeft = (freeSparkSlotLimit - _dailyAddCount).clamp(
      0,
      freeSparkSlotLimit,
    );
    final sparkWord = _tr(freeSparkLeft == 1 ? 'spark' : 'sparks');
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      enableDrag: true,
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.2),
      builder: (dialogContext) {
        return TaskAddSheet(
          canAddTask: _premiumActive || _dailyAddCount < freeSparkSlotLimit,
          addLimitLabel: _premiumActive
              ? _tr('Premium: Unlimited Sparks')
              : freeSparkLeft > 0
              ? _tr('Free Plan: {count} {unit} left', {
                  'count': freeSparkLeft,
                  'unit': sparkWord,
                })
              : _tr('Go Unlimited'),
          initialCategory: _customCategory,
          initialDifficulty: _customDifficulty,
          initialDurationMinutes: _customDuration,
          premiumActive: _premiumActive,
          onAdd: _addCustomTask,
          onGenerateAi: _generateAiTask,
          onApplyPack: _applyTaskPack,
          onApplyCreatorPack: _applyCreatorPack,
          onSetCreatorPackSaved: _setCreatorPackSaved,
          onSetCreatorPackRating: _setCreatorPackRating,
          creatorPacks: creatorPacks,
          onOpenPremium: _openSubscribeSheet,
          ctaVariant: ctaVariant,
          ctaLabel: ctaCopy['label']!,
          ctaSubtitle: ctaCopy['subtitle']!,
          onCtaEvent: (event, variant) {
            _track('add_task_cta_$event', {'variant': variant});
          },
        );
      },
    );
  }

  Future<void> _openLanguagePicker() async {
    final l10n = context.l10n;
    final currentSelection = LocaleService.instance.locale.value;
    final effectiveLocale = Localizations.localeOf(context);
    final systemLabel =
        '${l10n.followSystem} · ${l10n.languageDisplayName(effectiveLocale.languageCode)}';

    Future<void> selectLocale(Locale? locale) async {
      await LocaleService.instance.setLocale(locale);
      if (mounted) {
        Navigator.of(context, rootNavigator: true).maybePop();
      }
    }

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        final scheme = theme.colorScheme;

        Widget optionTile({
          required String title,
          required String subtitle,
          required bool selected,
          required VoidCallback onTap,
        }) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: HomeCardStyle.borderRadius,
                child: Ink(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: selected
                      ? HomeCardStyle.decoration(scheme).copyWith(
                          border: Border.all(
                            color: HomeCardStyle.brandForeground(scheme),
                            width: 1.5,
                          ),
                        )
                      : HomeCardStyle.decoration(scheme),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: HomeCardStyle.secondaryForeground(
                                  scheme,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                        color: selected
                            ? HomeCardStyle.brandForeground(scheme)
                            : scheme.outline,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              decoration: HomeCardStyle.sheet(
                scheme,
              ).copyWith(borderRadius: HomeCardStyle.heroBorderRadius),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SparkSheetHandle(),
                    Text(
                      l10n.chooseLanguage,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onSurface,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.chooseLanguageSubtitle,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: HomeCardStyle.secondaryForeground(scheme),
                      ),
                    ),
                    const SizedBox(height: 18),
                    optionTile(
                      title: l10n.followSystem,
                      subtitle: systemLabel,
                      selected: currentSelection == null,
                      onTap: () => selectLocale(null),
                    ),
                    optionTile(
                      title: l10n.languageDisplayName('en'),
                      subtitle: 'English',
                      selected: currentSelection?.languageCode == 'en',
                      onTap: () => selectLocale(const Locale('en')),
                    ),
                    optionTile(
                      title: l10n.languageDisplayName('tr'),
                      subtitle: 'Türkçe',
                      selected: currentSelection?.languageCode == 'tr',
                      onTap: () => selectLocale(const Locale('tr')),
                    ),
                    optionTile(
                      title: l10n.languageDisplayName('es'),
                      subtitle: 'Español',
                      selected: currentSelection?.languageCode == 'es',
                      onTap: () => selectLocale(const Locale('es')),
                    ),
                    optionTile(
                      title: l10n.languageDisplayName('de'),
                      subtitle: 'Deutsch',
                      selected: currentSelection?.languageCode == 'de',
                      onTap: () => selectLocale(const Locale('de')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openTodayPlanSheet({
    required List<Task> doneTasks,
    required Task? nextTask,
    required List<Task> laterTasks,
  }) async {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = context.l10n;
    var laterExpanded = false;

    String durationLabel(Task task) {
      final totalSeconds = task.totalDurationSeconds.clamp(1, 360000);
      if (totalSeconds < 60) return '~ $totalSeconds ${l10n.tr('seconds')}';
      if (totalSeconds % 60 == 0) {
        final mins = totalSeconds ~/ 60;
        return mins == 1 ? '1 ${l10n.tr('min')}' : '$mins ${l10n.tr('min')}';
      }
      final mins = totalSeconds ~/ 60;
      final secs = totalSeconds % 60;
      return '~ $mins ${l10n.tr('min')} $secs ${l10n.tr('seconds')}';
    }

    final secondary = HomeCardStyle.secondaryForeground(scheme);

    Widget taskRow(
      Task task, {
      String? label,
      String? helper,
      bool done = false,
    }) {
      final tone = TaskCategoryStyle.tone(scheme, task.category);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: tone.withOpacity(0.14),
              ),
              child: done
                  ? Icon(Icons.check_rounded, size: 20, color: tone)
                  : TaskCategoryStyle.iconWidget(
                      task.category,
                      size: 20,
                      color: tone,
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null)
                    Text(
                      label,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: tone,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  Text(
                    _repo.localizeTaskTitleForCurrentLocale(
                      task.title,
                      category: task.category,
                      taskId: task.id,
                    ),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: done ? secondary : scheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${durationLabel(task)} · +${task.xpReward} XP',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondary,
                    ),
                  ),
                  if (helper != null)
                    Text(
                      helper,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: secondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    Widget taskCard(List<Widget> rows) => SparkCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0)
              Divider(
                height: 1,
                thickness: 1,
                indent: 52,
                color: scheme.outline.withOpacity(0.5),
              ),
            row,
          ],
        ],
      ),
    );

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  decoration: HomeCardStyle.sheet(
                    scheme,
                  ).copyWith(borderRadius: HomeCardStyle.heroBorderRadius),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SparkSheetHandle(),
                      Text(
                        l10n.tr("Today's rhythm"),
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onSurface,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Flexible(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (nextTask != null)
                                taskCard([
                                  taskRow(
                                    nextTask,
                                    label: l10n.tr('Now'),
                                    helper: l10n.tr('Start small.'),
                                  ),
                                ]),
                              if (doneTasks.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                taskCard([
                                  for (final task in doneTasks)
                                    taskRow(
                                      task,
                                      label: l10n.tr('Done'),
                                      done: true,
                                    ),
                                ]),
                              ],
                              if (laterTasks.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                InkWell(
                                  onTap: () => setModalState(
                                    () => laterExpanded = !laterExpanded,
                                  ),
                                  borderRadius: HomeCardStyle.innerBorderRadius,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 12,
                                    ),
                                    child: Row(
                                      children: [
                                        Text(
                                          l10n.tr('Later'),
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                color: scheme.onSurface,
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            laterExpanded
                                                ? l10n.tr(
                                                    'Optional - no pressure.',
                                                  )
                                                : l10n.trf('{count} optional', {
                                                    'count': laterTasks.length,
                                                  }),
                                            style: theme.textTheme.bodySmall
                                                ?.copyWith(color: secondary),
                                          ),
                                        ),
                                        Icon(
                                          laterExpanded
                                              ? Icons.keyboard_arrow_up_rounded
                                              : Icons
                                                    .keyboard_arrow_down_rounded,
                                          size: 20,
                                          color: scheme.onSurfaceVariant,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (laterExpanded)
                                  taskCard([
                                    for (final task in laterTasks)
                                      taskRow(task),
                                  ]),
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
          },
        );
      },
    );
  }

  Future<void> _openSubscribeSheet() async {
    final wasPremium = _premiumActive;
    _track('premium_purchase_opened');
    // Retries when the store was unreachable at launch.
    unawaited(IapService.instance.init());
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return const PremiumPurchaseSheet();
      },
    );
    final status = await _controller.loadPremiumStatus();
    if (!mounted) return;
    _updateState(() {
      _premiumActive = status.premiumActive;
      _premiumUntil = status.premiumUntil;
      _noAdsUntil = status.noAdsUntil;
    });
    if (!wasPremium && _premiumActive) {
      _track('premium_purchased', {'source': 'iap'});
      _track('premium_purchase_success');
      _trackMany(
        ['premium_started', 'subscription_started'],
        {'source': 'iap'},
      );
    }
    await _syncPremiumTopics(_premiumActive);
  }

  Future<void> _openPremiumPerksSheet() async {
    final noAdsActive = _noAdsUntil?.isAfter(DateTime.now()) ?? false;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: PremiumPerksSheet(
            rewardBusy: _rewardBusy,
            premiumActive: _premiumActive,
            noAdsActive: noAdsActive,
            premiumStatus: _formatRemaining(_premiumUntil),
            noAdsStatus: _formatRemaining(_noAdsUntil),
            onWatchPremium: () {
              unawaited(
                _watchAdForReward(
                  duration: const Duration(minutes: 30),
                  noAds: false,
                ),
              );
            },
            onWatchNoAds: () {
              unawaited(
                _watchAdForReward(
                  duration: const Duration(days: 1),
                  noAds: true,
                ),
              );
            },
            onOpenSubscribe: () {
              Navigator.of(sheetContext).pop();
              unawaited(
                Future<void>.delayed(
                  const Duration(milliseconds: 180),
                  _openSubscribeSheet,
                ),
              );
            },
            onExtraTask: () {
              unawaited(
                _runRewardedAction(
                  action: _addExtraTask,
                  successMessage: _tr('Extra task added.'),
                  failureMessage: _tr('No extra tasks available.'),
                ),
              );
            },
            onRecoverStreak: () {
              unawaited(
                _runRewardedAction(
                  action: _recoverStreak,
                  successMessage: _tr('Streak recovered.'),
                  failureMessage: _tr('There is no missed streak to recover.'),
                  isEligible: _canRecoverStreak,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _toggle(Task t) async {
    final dateKey = _calendar.loadedPeriod?.dayKey;
    await _calendar.check();
    if (!mounted ||
        !_calendar.isCurrent ||
        dateKey != _calendar.loadedPeriod?.dayKey) {
      return;
    }
    if (_completed[t.id] == true) {
      return;
    }
    if (kDebugMode && _debugInstantComplete) {
      await _completeCalendarTask(t, dateKey: dateKey);
    } else {
      await _startTaskTimer(t);
    }
  }

  void _queueRecordedAllDoneFeedback(
    TaskCompletionCommit commit, {
    required int previousStreak,
    required List<Future<void> Function()> feedback,
  }) {
    if (!commit.allDoneHandled) return;
    feedback.add(() async {
      final nextBestSuggestion = _lightDayActive
          ? null
          : await _resolveNextBestSparkSuggestion();
      if (!_canShowCompletionFeedback(commit.dateKey)) return;
      await _showAllDoneCelebration(nextBestSuggestion: nextBestSuggestion);
    });

    final newStreak = commit.streak;
    if (newStreak == null) return;
    _track('streak_updated', {'new_streak': newStreak, 'was_all_done': true});
    if (newStreak > previousStreak) {
      _track('streak_incremented', {'new_streak': newStreak});
    }
    final streakBadges = commit.streakBadges;
    if (mounted && streakBadges.isNotEmpty) {
      _updateState(() => _earnedBadgesCount += streakBadges.length);
      feedback.add(() => _showBadgeUnlocked(streakBadges.first));
      feedback.add(() => _maybePromptForRating(trigger: 'badge_unlock'));
    }
    if (!mounted) return;
    _updateState(() => _streak = newStreak);
    if (newStreak >= 7 && previousStreak < 7) {
      feedback.add(() => _maybePromptForRating(trigger: 'streak_7'));
    }
  }

  Future<void> _completeTaskImmediately(Task t) async {
    _updateState(() => _completed[t.id] = true);
    await _repo.saveCompletedMap(_completed);
  }

  Future<void> _showAllDoneCelebration({
    _NextBestSparkSuggestion? nextBestSuggestion,
  }) async {
    if (!mounted) return;
    final streakCount = _streak;
    await showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: context.l10n.tr('All done for today'),
      barrierColor: Colors.black.withOpacity(0.75),
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => const SizedBox.shrink(),
      transitionBuilder: (ctx, animation, _, _) {
        final scale = Tween<double>(begin: 0.92, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: scale,
            child: _AllDoneOverlay(
              streakCount: streakCount,
              nextBestSuggestion: nextBestSuggestion,
              onStartNextBestSpark: () async {
                final started = await _addAndStartNextBestSpark(
                  suggestion: nextBestSuggestion,
                );
                if (!started || !mounted) return;
                Navigator.of(ctx).maybePop();
              },
              onViewStats: () {
                Navigator.of(ctx).maybePop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => StatsScreen(currentLevel: _level),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _showBadgeUnlocked(String badgeId) async {
    if (!mounted) return;
    final info = _badgeInfo(badgeId);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: _tr('Badge unlocked'),
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, _, _) {
        return Center(child: HomeBadgeUnlockOverlay(info: info));
      },
      transitionBuilder: (context, animation, _, child) {
        final scale = Tween<double>(begin: 0.92, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: scale, child: child),
        );
      },
    );
  }

  String _levelTitleForUi(int level) {
    return context.l10n.levelTitle(level);
  }

  Future<void> _showLevelUpOverlay({
    required int previousLevel,
    required XpProgress progress,
  }) async {
    if (!mounted) return;
    final newLevel = progress.level;
    final levelTitle = _levelTitleForUi(newLevel);
    final unlockedFeature = newLevel == LevelUnlocks.themeSwitcherLevel
        ? null
        : LevelUnlocks.unlockForLevel(newLevel);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: _tr('Level up'),
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (dialogContext, _, _) {
        return Center(
          child: _LevelUpOverlayCard(
            previousLevel: previousLevel,
            newLevel: newLevel,
            levelTitle: levelTitle,
            totalXp: progress.totalXp,
            xpInLevel: progress.xpInLevel,
            xpToNextLevel: progress.xpToNextLevel,
            unlockedFeature: unlockedFeature,
            onClose: () => Navigator.of(dialogContext).maybePop(),
          ),
        );
      },
      transitionBuilder: (context, animation, _, child) {
        final slide = Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }

  BadgeInfo _badgeInfo(String id) {
    switch (id) {
      case 'total_10':
        return const BadgeInfo(
          id: 'total_10',
          label: '10 tasks',
          description: 'Complete 10 total tasks.',
          icon: Icons.bolt_rounded,
          color: Color(0xFF60A5FA),
        );
      case 'total_50':
        return const BadgeInfo(
          id: 'total_50',
          label: '50 tasks',
          description: 'Complete 50 total tasks.',
          icon: Icons.emoji_events_rounded,
          color: Color(0xFFFBBF24),
        );
      case 'total_100':
        return const BadgeInfo(
          id: 'total_100',
          label: '100 tasks',
          description: 'Complete 100 total tasks.',
          icon: Icons.workspace_premium_rounded,
          color: Color(0xFFFB7185),
        );
      case 'streak_3':
        return const BadgeInfo(
          id: 'streak_3',
          label: '3-day streak',
          description: 'Finish tasks 3 days in a row.',
          icon: Icons.local_fire_department_rounded,
          color: Color(0xFFF97316),
        );
      case 'streak_7':
        return const BadgeInfo(
          id: 'streak_7',
          label: '7-day streak',
          description: 'Keep a 7 day streak.',
          icon: Icons.whatshot_rounded,
          color: Color(0xFFEF4444),
        );
      case 'cat_mind_10':
        return const BadgeInfo(
          id: 'cat_mind_10',
          label: 'Mind x10',
          description: 'Complete 10 Mind tasks.',
          icon: Icons.psychology_rounded,
          color: Color(0xFF8B5CF6),
        );
      case 'cat_body_10':
        return const BadgeInfo(
          id: 'cat_body_10',
          label: 'Body x10',
          description: 'Complete 10 Body tasks.',
          icon: Icons.fitness_center_rounded,
          color: Color(0xFFF97316),
        );
      case 'cat_growth_10':
        return const BadgeInfo(
          id: 'cat_growth_10',
          label: 'Growth x10',
          description: 'Complete 10 Growth tasks.',
          icon: Icons.trending_up_rounded,
          color: Color(0xFF22C55E),
        );
      case 'cat_calm_10':
        return const BadgeInfo(
          id: 'cat_calm_10',
          label: 'Calm x10',
          description: 'Complete 10 Calm tasks.',
          icon: Icons.spa_rounded,
          color: Color(0xFF06B6D4),
        );
      case 'cat_health_10':
        return const BadgeInfo(
          id: 'cat_health_10',
          label: 'Health x10',
          description: 'Complete 10 Health tasks.',
          icon: Icons.favorite_rounded,
          color: Color(0xFF3B82F6),
        );
      default:
        return const BadgeInfo(
          id: 'unknown',
          label: 'New badge',
          description: 'You unlocked a new badge.',
          icon: Icons.emoji_events_rounded,
          color: Color(0xFF60A5FA),
        );
    }
  }

  Future<void> _startTaskTimer(Task task) async {
    final dayKey = _calendar.loadedPeriod?.dayKey;
    await _runCalendarAction(dayKey, (_) async {
      if (!mounted ||
          task.assignmentId == null ||
          !_today.any((item) => identical(item, task))) {
        return;
      }
      await _startTaskTimerForDay(task, dayKey!);
    });
  }

  Future<void> _startTaskTimerForDay(Task task, String dayKey) async {
    final duration = Duration(seconds: task.totalDurationSeconds);
    final notificationId = _taskTimerNotificationId(task.id);
    if (_activeTimerTask != null && !task.hasSameAssignment(_activeTimerTask)) {
      await _cancelTaskTimer(_activeTimerTask!);
    }
    _activeTimerTicker?.cancel();
    final endAt = DateTime.now().add(duration);
    _updateState(() {
      _activeTimerTask = task;
      _activeTimerDateKey = dayKey;
      _activeTimerRemaining = duration;
      _activeTimerFinished = false;
      _activeTimerPaused = false;
      if (_flowModeEnabled) {
        _flowAssignmentId = task.assignmentId;
        _flowMomentumPrompt = false;
      }
    });
    if (_awaitingSecondAction &&
        _pendingCompletionTaskId != null &&
        _pendingCompletionTaskId != task.id) {
      final elapsedSec = _pendingCompletionAt == null
          ? null
          : DateTime.now().difference(_pendingCompletionAt!).inSeconds;
      _track('completion_second_action_started', {
        'chain_id': _pendingCompletionChainId,
        'completed_today_at_entry': _pendingCompletionDoneCount,
        'elapsed_sec': ?elapsedSec,
        'task_id': task.id,
      });
      _updateState(() {
        _awaitingSecondAction = false;
        _pendingCompletionChainId = null;
        _pendingCompletionTaskId = null;
        _pendingCompletionAt = null;
        _pendingCompletionDoneCount = 0;
      });
    }
    _track('task_started', {
      'task_id': task.id,
      'category': task.category,
      'duration_min': task.durationMinutes,
      'duration_sec': task.totalDurationSeconds,
      'difficulty': task.difficulty,
    });
    await _repo.saveActiveTaskTimer(
      taskId: task.id,
      assignmentId: task.assignmentId,
      taskTitle: task.title,
      endAt: endAt,
      dateKey: dayKey,
    );

    _startActiveTimerTicker(
      task: task,
      endAt: endAt,
      notificationId: notificationId,
    );

    _scheduleTaskTimerFinishNotificationBestEffort(
      task: task,
      duration: duration,
      notificationId: notificationId,
      showSnackBarOnFailure: true,
    );

    _showTaskTimerOngoingBestEffort(task: task, remaining: duration);
    unawaited(_syncHomeWidgetSnapshot());
  }

  // The writer has already removed the inline timer's persistent record.
  // Keep platform cleanup best-effort and separate from its storage result.
  Future<void> _finishRecordedTaskTimer(Task task) async {
    _activeTimerTicker?.cancel();
    if (mounted) {
      _updateState(() {
        _activeTimerTask = null;
        _activeTimerDateKey = null;
        _activeTimerRemaining = Duration.zero;
        _activeTimerFinished = false;
        _activeTimerPaused = false;
      });
    }
    for (final cleanup in <Future<void> Function()>[
      () => NotificationService.instance.cancelTaskTimer(
        _taskTimerNotificationId(task.id),
      ),
      NotificationService.instance.cancelTaskTimerOngoing,
      _syncHomeWidgetSnapshot,
    ]) {
      try {
        await cleanup();
      } catch (error) {
        _log('Recorded timer cleanup failed: $error');
      }
    }
  }

  Future<void> _cancelTaskTimer(Task task) async {
    final notificationId = _taskTimerNotificationId(task.id);
    await NotificationService.instance.cancelTaskTimer(notificationId);
    await NotificationService.instance.cancelTaskTimerOngoing();
    await _repo.clearActiveTaskTimer();
    _activeTimerTicker?.cancel();
    if (!mounted) return;
    _updateState(() {
      _activeTimerTask = null;
      _activeTimerDateKey = null;
      _activeTimerRemaining = Duration.zero;
      _activeTimerFinished = false;
      _activeTimerPaused = false;
    });
    unawaited(_syncHomeWidgetSnapshot());
  }

  Future<void> _pauseTaskTimer(Task task) async {
    await _runCalendarAction(
      _activeTimerDateKey,
      (_) => _pauseTaskTimerForDay(task),
    );
  }

  Future<void> _pauseTaskTimerForDay(Task task) async {
    if (!task.hasSameAssignment(_activeTimerTask)) return;
    if (_activeTimerFinished || _activeTimerPaused) return;
    final notificationId = _taskTimerNotificationId(task.id);
    _activeTimerTicker?.cancel();
    await NotificationService.instance.cancelTaskTimer(notificationId);
    await NotificationService.instance.cancelTaskTimerOngoing();
    await _repo.clearActiveTaskTimer();
    if (!mounted) return;
    _updateState(() => _activeTimerPaused = true);
    _track('task_timer_paused', {'task_id': task.id});
    unawaited(_syncHomeWidgetSnapshot());
  }

  Future<void> _resumeTaskTimer(Task task) async {
    await _runCalendarAction(
      _activeTimerDateKey,
      (_) => _resumeTaskTimerForDay(task),
    );
  }

  Future<void> _resumeTaskTimerForDay(Task task) async {
    if (!task.hasSameAssignment(_activeTimerTask)) return;
    if (_activeTimerFinished || !_activeTimerPaused) return;
    final remaining = _activeTimerRemaining;
    if (remaining <= Duration.zero) return;
    final notificationId = _taskTimerNotificationId(task.id);
    final endAt = DateTime.now().add(remaining);
    if (mounted) {
      _updateState(() => _activeTimerPaused = false);
    } else {
      _activeTimerPaused = false;
    }
    await _repo.saveActiveTaskTimer(
      taskId: task.id,
      assignmentId: task.assignmentId,
      taskTitle: task.title,
      endAt: endAt,
      dateKey: _activeTimerDateKey,
    );
    _startActiveTimerTicker(
      task: task,
      endAt: endAt,
      notificationId: notificationId,
    );
    _scheduleTaskTimerFinishNotificationBestEffort(
      task: task,
      duration: remaining,
      notificationId: notificationId,
      logContext: 'resume',
    );
    _showTaskTimerOngoingBestEffort(task: task, remaining: remaining);
    _track('task_timer_resumed', {'task_id': task.id});
    unawaited(_syncHomeWidgetSnapshot());
  }

  List<Future<void> Function()> _applyRecordedTask(
    Task task,
    TaskCompletionCommit commit, {
    required bool completedFromTimer,
    required int xpReward,
  }) {
    final feedback = <Future<void> Function()>[];
    final weekKey = commit.weekKey;
    final previousStreak = _streak;
    final beforeWeekDone = _weeklyDoneTotal();
    final weekTarget = _weeklyTargetTotal();
    final categoryTarget = _weeklyTargets[task.category] ?? 0;
    final weeklyDoneForOverlay = (weekTarget > 0 && categoryTarget > 0)
        ? beforeWeekDone + 1
        : null;
    final previousLevel = _level;
    feedback.add(HapticFeedback.lightImpact);
    final xpProgress = commit.xp;
    final newDaily = commit.dailyCompleted;
    final remainingActionCount = _today
        .where((item) => _completed[item.id] != true)
        .length;
    // Enough for a light day: do not ask for a second task.
    final secondStepSuggestion = _lightDayActive
        ? null
        : _nextMicroStepSuggestion(completedTaskId: task.id);
    final completionChainId =
        '${DateTime.now().millisecondsSinceEpoch}_${task.id}';
    if (mounted) {
      _updateState(() {
        _todayCompleted = newDaily;
        _dailySparkHistory = {..._dailySparkHistory, commit.dateKey: newDaily};
        _taskCelebrationSerial++;
        _totalXp = xpProgress.totalXp;
        _level = xpProgress.level;
        _xpInLevel = xpProgress.xpInLevel;
        _xpToNextLevel = xpProgress.xpToNextLevel;
        _awaitingSecondAction = remainingActionCount > 0;
        _pendingCompletionChainId = completionChainId;
        _pendingCompletionTaskId = task.id;
        _pendingCompletionAt = DateTime.now();
        _pendingCompletionDoneCount = newDaily;
      });
    }
    feedback.add(
      () => _showTaskCompletionMomentum(
        task: task,
        completedToday: newDaily,
        completionChainId: completionChainId,
        remainingActionCount: remainingActionCount,
        secondStepSuggestion: secondStepSuggestion,
        weeklyDoneTotal: weeklyDoneForOverlay,
        weeklyTargetTotal: weekTarget > 0 ? weekTarget : null,
      ),
    );
    _applyChallengeCompletionFeedback(
      commit.challenge,
      feedback: feedback,
      fromTaskCompletion: true,
    );
    if (mounted) {
      _updateState(() => _lastCompletedTaskTitle = task.title);
    } else {
      _lastCompletedTaskTitle = task.title;
    }
    final total = commit.totalCompleted;
    if (mounted) {
      _updateState(() => _totalSparksLit = total);
    }
    if (total == 1) {
      _trackMany(
        ['funnel_first_spark', 'first_task_completed'],
        {
          'task_id': task.id,
          'category': task.category,
          'duration_sec': task.totalDurationSeconds,
        },
      );
    }
    final newBadges = commit.badges;
    final progress = commit.weeklyProgress;
    if (progress != null) {
      final visibleDone = _filterWeeklyDoneByTargets(
        done: progress.done,
        targets: _weeklyTargets,
      );
      if (mounted) {
        _updateState(() {
          _weeklyWeekKey = weekKey;
          _weeklyDone = visibleDone;
        });
      }
      final afterWeekDone = visibleDone.values.fold<int>(
        0,
        (sum, value) => sum + value,
      );
      _track('weekly_progress_updated', {
        'week_key': weekKey,
        'category': task.category,
        'done_total': afterWeekDone,
        'target_total': weekTarget,
      });
      if (weekTarget > 0 &&
          beforeWeekDone < weekTarget &&
          afterWeekDone >= weekTarget) {
        _track('weekly_goal_hit', {
          'week_key': weekKey,
          'target_total': weekTarget,
          'done_total': afterWeekDone,
        });
        _showWeeklyPlanInAppNotice(
          doneTotal: afterWeekDone,
          targetTotal: weekTarget,
          completed: true,
        );
      } else if (weekTarget > 0 &&
          beforeWeekDone < weekTarget &&
          afterWeekDone < weekTarget) {
        _showWeeklyPlanInAppNotice(
          doneTotal: afterWeekDone,
          targetTotal: weekTarget,
          completed: false,
        );
      }
    }
    _track('task_completed', {
      'task_id': task.id,
      'category': task.category,
      'duration_min': task.durationMinutes,
      'duration_sec': task.totalDurationSeconds,
      'from_timer': completedFromTimer,
      'xp_earned': xpReward,
      'xp_total': xpProgress.totalXp,
      'level': xpProgress.level,
    });
    if (task.isCustom && !task.isSpecial) {
      _track('habit_completed', {
        'task_id': task.id,
        'category': task.category,
        'difficulty': task.difficulty,
        'duration_sec': task.totalDurationSeconds,
        'ai_suggested': task.aiSuggested,
        'from_timer': completedFromTimer,
      });
    }
    if (xpProgress.level == previousLevel && newBadges.isEmpty) {
      feedback.add(
        () => _controller.showInterstitialAfterTaskCompletion(
          dateKey: _todayKey(),
          completedToday: newDaily,
        ),
      );
    }
    if (xpProgress.level > previousLevel) {
      _track('level_up', {
        'previous_level': previousLevel,
        'new_level': xpProgress.level,
        'total_xp': xpProgress.totalXp,
      });
      if (mounted) {
        feedback.add(
          () => _showLevelUpOverlay(
            previousLevel: previousLevel,
            progress: xpProgress,
          ),
        );
      }
    }
    if (mounted && newBadges.isNotEmpty) {
      _updateState(() => _earnedBadgesCount += newBadges.length);
      feedback.add(() => _showBadgeUnlocked(newBadges.first));
      feedback.add(() => _maybePromptForRating(trigger: 'badge_unlock'));
    }
    final ms = commit.categoryStreak;
    if (ms != null) {
      final isMilestone =
          ms == 3 || ms == 5 || ms == 10 || ms == 15 || ms == 30;

      if (isMilestone && mounted) {
        feedback.add(() async {
          final l10n = context.l10n;
          final notice = ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n.trf('Category streak milestone: {category}, {count}', {
                  'category': l10n.categoryBadgeLabel(task.category),
                  'count': ms,
                }),
              ),
              backgroundColor: Theme.of(context).colorScheme.primary,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 4),
            ),
          );
          _track('category_streak_milestone', {
            'category': task.category,
            'streak': ms,
          });
          await notice.closed;
        });
      }
    }
    _queueRecordedAllDoneFeedback(
      commit,
      previousStreak: previousStreak,
      feedback: feedback,
    );
    return feedback;
  }

  int _taskTimerNotificationId(String taskId) {
    // Avoid collisions with fixed notification IDs (e.g. daily reminder, ongoing timer).
    final h = taskId.hashCode & 0x7fffffff;
    return 300000 + (h % 100000);
  }

  Future<FocusSession?> _readResumableFocusSession(
    List<Task> tasks,
    Map<String, bool> completed,
    String dayKey,
  ) async {
    // Only restore an exact current-day assignment. Legacy sessions remain
    // stored, but neither a matching task ID nor a deadline can bind them.
    FocusSession? pausedSession;
    for (final task in tasks) {
      final assignmentId = task.assignmentId;
      if (assignmentId == null ||
          completed[task.id] == true ||
          tasks.where((item) => item.assignmentId == assignmentId).length !=
              1) {
        continue;
      }
      final saved = await _repo.getFocusSession(
        taskId: task.id,
        assignmentId: assignmentId,
        dateKey: dayKey,
      );
      if (saved == null) continue;
      if (!saved.isPaused) return saved;
      pausedSession ??= saved;
    }
    return pausedSession;
  }

  Future<void> _refreshResumableFocusSession() async {
    final dayKey = _calendar.loadedPeriod?.dayKey;
    if (dayKey == null || !_calendar.isCurrent) return;
    final session = await _readResumableFocusSession(
      _today,
      _completed,
      dayKey,
    );
    if (!mounted ||
        !_calendar.isCurrent ||
        dayKey != _calendar.loadedPeriod?.dayKey) {
      return;
    }
    _updateState(() => _resumableFocusSession = session);
    _startFocusResumeTicker();
  }

  void _startFocusResumeTicker() {
    _focusResumeTicker?.cancel();
    final session = _resumableFocusSession;
    if (session == null ||
        session.isPaused ||
        session.remainingAt(DateTime.now()) == 0) {
      return;
    }
    // Presentation only: expiry never completes a task or grants rewards.
    _focusResumeTicker = Timer.periodic(const Duration(seconds: 1), (ticker) {
      if (!mounted ||
          !_calendar.isCurrent ||
          session.dateKey != _calendar.loadedPeriod?.dayKey) {
        ticker.cancel();
        return;
      }
      _updateState(() {});
      if (session.remainingAt(DateTime.now()) == 0) ticker.cancel();
    });
  }

  Future<void> _restoreActiveTimerIfNeeded() async {
    try {
      final saved = await _repo.getActiveTaskTimer();
      if (saved == null) {
        await _syncHomeWidgetSnapshot();
        return;
      }

      // Legacy timers have no trustworthy start day; never infer it from endAt.
      if (!_calendar.isCurrent ||
          !saved.belongsToDay(_calendar.loadedPeriod?.dayKey ?? '')) {
        _log(
          'Timer retained without restoring: missing or different start day.',
        );
        await _notifications.cancelTaskTimer(
          _taskTimerNotificationId(saved.taskId),
        );
        await _notifications.cancelTaskTimerOngoing();
        return;
      }
      final matches = _today
          .where(
            (task) =>
                saved.assignmentId != null &&
                task.assignmentId == saved.assignmentId &&
                task.id == saved.taskId,
          )
          .toList();
      if (matches.length != 1) {
        _log(
          'Timer retained without restoring: assignment is not uniquely matched.',
        );
        await NotificationService.instance.cancelTaskTimer(
          _taskTimerNotificationId(saved.taskId),
        );
        await NotificationService.instance.cancelTaskTimerOngoing();
        await _syncHomeWidgetSnapshot();
        return;
      }
      final matchedTask = matches.single;
      _activeTimerDateKey = saved.dateKey;
      final notificationId = _taskTimerNotificationId(matchedTask.id);
      final remaining = saved.endAt.difference(DateTime.now());
      _activeTimerTicker?.cancel();

      if (remaining <= Duration.zero) {
        _updateState(() {
          _activeTimerTask = matchedTask;
          _activeTimerRemaining = Duration.zero;
          _activeTimerFinished = true;
          _activeTimerPaused = false;
        });
        await NotificationService.instance.cancelTaskTimer(notificationId);
        await NotificationService.instance.cancelTaskTimerOngoing();
        await _syncHomeWidgetSnapshot();
        return;
      }

      _updateState(() {
        _activeTimerTask = matchedTask;
        _activeTimerRemaining = remaining;
        _activeTimerFinished = false;
        _activeTimerPaused = false;
      });
      _track('task_timer_restored', {
        'task_id': matchedTask.id,
        'remaining_sec': remaining.inSeconds,
      });

      _startActiveTimerTicker(
        task: matchedTask,
        endAt: saved.endAt,
        notificationId: notificationId,
      );
      _scheduleTaskTimerFinishNotificationBestEffort(
        task: matchedTask,
        duration: remaining,
        notificationId: notificationId,
        logContext: 'restore',
      );
      _showTaskTimerOngoingBestEffort(task: matchedTask, remaining: remaining);
      await _syncHomeWidgetSnapshot();
    } catch (e) {
      _log('TIMER: restore failed: $e');
    }
  }

  String _taskTimerFinishedBody(Task task) {
    return _tr('{task} is ready to mark done.', {'task': task.title});
  }

  bool _isAppResumedForLocalNotifications() {
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    return lifecycleState == null ||
        lifecycleState == AppLifecycleState.resumed;
  }

  void _scheduleTaskTimerFinishNotificationBestEffort({
    required Task task,
    required Duration duration,
    required int notificationId,
    bool showSnackBarOnFailure = false,
    String logContext = '',
  }) {
    if (duration <= Duration.zero) return;
    unawaited(() async {
      try {
        await NotificationService.instance.cancelTaskTimer(notificationId);
        await NotificationService.instance.scheduleTaskTimer(
          notificationId: notificationId,
          title: _tr('Task timer finished'),
          body: _taskTimerFinishedBody(task),
          duration: duration,
        );
      } catch (e) {
        final contextLabel = logContext.isEmpty ? '' : ' ($logContext)';
        _log('NOTI: scheduleTaskTimer$contextLabel failed: $e');
        if (showSnackBarOnFailure && mounted) {
          final scheme = Theme.of(context).colorScheme;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(_tr('Timer notification could not be scheduled.')),
              backgroundColor: scheme.error,
            ),
          );
        }
      }
    }());
  }

  void _startActiveTimerTicker({
    required Task task,
    required DateTime endAt,
    required int notificationId,
  }) {
    // Keep UI timer in sync and fire completion notification when app is active.
    _activeTimerTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (!_calendar.isCurrent ||
          _activeTimerDateKey != _calendar.loadedPeriod?.dayKey) {
        _activeTimerTicker?.cancel();
        unawaited(_calendar.check());
        return;
      }
      final remaining = endAt.difference(DateTime.now());
      if (remaining <= Duration.zero) {
        _updateState(() {
          _activeTimerRemaining = Duration.zero;
          _activeTimerFinished = true;
          _activeTimerPaused = false;
        });
        final shouldShowImmediateCompletionNotification =
            _isAppResumedForLocalNotifications() && !_flowModeEnabled;
        unawaited(NotificationService.instance.cancelTaskTimerOngoing());
        if (shouldShowImmediateCompletionNotification || _flowModeEnabled) {
          unawaited(
            NotificationService.instance.cancelTaskTimer(notificationId),
          );
        }
        if (_flowModeEnabled) {
          _activeTimerTicker?.cancel();
          unawaited(_completeFlowTaskAfterTimer(task));
          return;
        }
        if (shouldShowImmediateCompletionNotification) {
          unawaited(
            NotificationService.instance.showTaskTimerNotification(
              title: _tr('Task timer finished'),
              body: _taskTimerFinishedBody(task),
            ),
          );
        }
        _track('task_timer_finished', {
          'task_id': task.id,
          'duration_min': task.durationMinutes,
          'duration_sec': task.totalDurationSeconds,
        });
        _track('timer_finished', {
          'task_id': task.id,
          'duration_min': task.durationMinutes,
          'duration_sec': task.totalDurationSeconds,
        });
        unawaited(_syncHomeWidgetSnapshot());
        _activeTimerTicker?.cancel();
        return;
      }
      _updateState(() => _activeTimerRemaining = remaining);
      if (remaining.inSeconds <= 60 || remaining.inSeconds % 5 == 0) {
        _showTaskTimerOngoingBestEffort(task: task, remaining: remaining);
      }
      if (remaining.inSeconds % 15 == 0) {
        unawaited(_syncHomeWidgetSnapshot());
      }
    });
  }

  void _showTaskTimerOngoingBestEffort({
    required Task task,
    required Duration remaining,
  }) {
    final total = Duration(seconds: task.totalDurationSeconds);
    unawaited(() async {
      try {
        await NotificationService.instance.showTaskTimerOngoing(
          taskTitle: task.title,
          remaining: remaining,
          total: total,
        );
      } catch (e) {
        _log('NOTI: showTaskTimerOngoing failed: $e');
      }
    }());
  }

  Future<void> _refreshTasks() async {
    await _calendar.check();
    if (!mounted || !_calendar.isCurrent) return;
    final scheme = Theme.of(context).colorScheme;
    final dateKey = _todayKey();
    final refreshCount = await _repo.getRefreshCount(dateKey);
    if (refreshCount >= _HomeScreenState._maxRefreshPerDay) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr('Daily refresh limit reached.'))),
        );
      }
      return;
    }

    _log(" REFRESH: Starting...");

    if (_refreshing) {
      _log(" REFRESH: Already refreshing...");
      return;
    }

    final premiumNow = await _premium.isPremiumActive();
    if (mounted && premiumNow != _premiumActive) {
      _updateState(() => _premiumActive = premiumNow);
      await _syncPremiumTopics(_premiumActive);
    }

    if (premiumNow) {
      await _performRefresh(
        scheme: scheme,
        dateKey: dateKey,
        premiumActive: premiumNow,
        refreshCount: refreshCount,
      );
      return;
    }

    final choice = await showDialog<_RefreshChoice>(
      context: context,
      builder: (context) {
        final theme = Theme.of(context);
        final secondary = HomeCardStyle.secondaryForeground(theme.colorScheme);
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const SparkIconTile(icon: Icons.auto_awesome_rounded),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _tr('Start a new set'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () =>
                          Navigator.of(context).pop(_RefreshChoice.cancel),
                      tooltip: _tr('Close'),
                      icon: const Icon(Icons.close_rounded, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  _tr('Take a fresh moment.'),
                  style: theme.textTheme.bodyMedium?.copyWith(color: secondary),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: HomeCardStyle.inset(theme.colorScheme),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: secondary,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _tr('Includes a bonus task with Premium.'),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pop(_RefreshChoice.premium),
                  icon: const Icon(Icons.workspace_premium_rounded, size: 18),
                  label: Text(_tr('Continue with Premium')),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pop(_RefreshChoice.rewarded),
                  icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                  label: Text(_tr('Watch a short ad')),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (choice == null || choice == _RefreshChoice.cancel) {
      return;
    }

    if (choice == _RefreshChoice.premium) {
      await _openSubscribeSheet();
      return;
    }

    _updateState(() => _refreshing = true);

    if (!_adService.rewardedReady) {
      _log(" REFRESH: Waiting for ad to load...");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr("Loading ad, please wait...")),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }

    final ready = await _controller.ensureRewardedReady();
    if (!ready) {
      _log(" REFRESH: Ad failed to load after waiting");
      _updateState(() => _refreshing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr("Couldn't load ad. Please try again.")),
            backgroundColor: scheme.error,
          ),
        );
      }
      return;
    }

    _log(" REFRESH: Showing rewarded ad...");
    final unlocked = await _controller.showRewardedToUnlock();
    _log(" REFRESH: Ad result = $unlocked");

    if (!unlocked) {
      _log(" REFRESH: User didn't complete ad");
      _updateState(() => _refreshing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr("Watch the complete ad to unlock new tasks.")),
          ),
        );
      }
      return;
    }

    await _performRefresh(
      scheme: scheme,
      dateKey: dateKey,
      premiumActive: false,
      refreshCount: refreshCount,
    );
  }

  Future<void> _performRefresh({
    required ColorScheme scheme,
    required String dateKey,
    required bool premiumActive,
    required int refreshCount,
  }) async {
    await _runCalendarAction(
      dateKey,
      (_) => _performRefreshForDay(
        scheme: scheme,
        dateKey: dateKey,
        premiumActive: premiumActive,
        refreshCount: refreshCount,
      ),
    );
    if (mounted) _updateState(() => _refreshing = false);
  }

  Future<void> _performRefreshForDay({
    required ColorScheme scheme,
    required String dateKey,
    required bool premiumActive,
    required int refreshCount,
  }) async {
    _log(" REFRESH: Loading new tasks...");
    final pool = await _repo.loadPool();
    final poolError = _repo.lastPoolError;
    if (poolError != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_tr(poolError))));
    }
    final lastSeenDate = await _repo.getLastSeenDate();
    final lastSeenIds = await _repo.getLastSeenTaskIds();
    _log(" REFRESH: Pool size = ${pool.length}");

    final effectivePool = premiumActive
        ? pool
        : pool.where((t) => !t.premiumOnly).toList();
    if (effectivePool.isEmpty) {
      _updateState(() => _refreshing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_tr('No tasks available right now.'))),
        );
      }
      return;
    }

    final currentIds = _today.map((t) => t.id).toSet();
    final adaptivePlan = await _controller.resolveAdaptiveDailyPlan(days: 7);
    final adaptiveCount = adaptivePlan.taskCount.clamp(2, 5);
    // Avoid repeating tasks from earlier refreshes for the first 2 refreshes.
    final avoidIds = (lastSeenDate == dateKey && refreshCount < 2)
        ? lastSeenIds.toSet()
        : <String>{};
    _log(" REFRESH: Current task IDs = $currentIds");

    List<Task> availablePool = effectivePool
        .where((t) => !currentIds.contains(t.id))
        .where((t) => !avoidIds.contains(t.id))
        .toList();
    if (availablePool.length < adaptiveCount) {
      // Relax filters to avoid empty refresh.
      availablePool = effectivePool
          .where((t) => !avoidIds.contains(t.id))
          .toList();
    }
    if (availablePool.length < adaptiveCount) {
      availablePool = effectivePool.toList();
    }
    _log(" REFRESH: Available pool size = ${availablePool.length}");

    if (availablePool.isEmpty) {
      _updateState(() => _refreshing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr("Not enough tasks available right now.")),
            backgroundColor: scheme.secondary,
          ),
        );
      }
      return;
    }

    final picked = _controller.pickDailyTasks(
      pool: availablePool,
      count: min(adaptiveCount, availablePool.length),
      seedKey: 'refresh_${DateTime.now().millisecondsSinceEpoch}',
      weeklyTargets: _weeklyTargets.isEmpty ? null : _weeklyTargets,
      weeklyDone: _weeklyDone.isEmpty ? null : _weeklyDone,
    );
    final adaptiveDelta = adaptivePlan.difficultyDelta;
    final adapted = _controller.applyDifficultyDelta(
      tasks: picked,
      delta: adaptiveDelta,
    );
    if (adaptiveDelta != 0) {
      _track('difficulty_adapted', {
        'source': 'refresh',
        'completion_rate': double.parse(
          adaptivePlan.completionRate.toStringAsFixed(3),
        ),
        'delta': adaptiveDelta,
        'target_task_count': adaptiveCount,
      });
    }

    final special = Task(
      id: 'special_${DateTime.now().millisecondsSinceEpoch}',
      title: _repo.localizeTaskTitleForCurrentLocale(
        'Special Spark: try something new today',
        category: 'growth',
      ),
      category: 'growth',
      isSpecial: true,
      aiSuggested: true,
      difficulty: 'medium',
      durationMinutes: 7,
    );

    final pickedWithSpecial = [
      ...adapted,
      special,
    ].map((task) => task.newAssignment()).toList();

    _log(
      " REFRESH: Picked task IDs = ${pickedWithSpecial.map((t) => t.id).toList()}",
    );

    // The running timer belongs to a task that is about to disappear.
    final replacedTimerTask = _activeTimerTask;
    if (replacedTimerTask != null) await _cancelTaskTimer(replacedTimerTask);

    await _repo.saveSelectedTasks(pickedWithSpecial);
    await _repo.clearCompleted();
    await _controller.updateLastSeen(
      dateKey: dateKey,
      tasks: pickedWithSpecial,
    );
    await _repo.incrementRefreshCount(dateKey);
    _log(" REFRESH: Saved to repository");

    if (!mounted) {
      _log(" REFRESH: Widget not mounted");
      return;
    }

    _updateState(() {
      _today = pickedWithSpecial;
      _completed = {};
      _syncCompletedMap();
      _adaptiveDifficultyDelta = adaptiveDelta;
      _refreshing = false;
    });
    await _prepareStreakRescuePlan();
    unawaited(_syncHomeWidgetSnapshot());

    _log(" REFRESH: UI updated with new tasks");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _tr('New tasks loaded! ({count})', {
            'count': pickedWithSpecial.length,
          }),
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: scheme.primary,
      ),
    );
  }

  Future<void> _sendTestNotification() async {
    final scheme = Theme.of(context).colorScheme;
    try {
      final error = await NotificationService.instance.showTestNotification();
      if (mounted) {
        if (error == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Test notification sent.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error), backgroundColor: scheme.error),
          );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unable to send test notification.'),
            backgroundColor: scheme.error,
          ),
        );
      }
    }
  }

  Future<void> _sendTaskTimerTest() async {
    final scheme = Theme.of(context).colorScheme;
    try {
      await NotificationService.instance.scheduleTaskTimer(
        notificationId: 990001,
        title: 'SPARKIO',
        body: 'Task timer finished. Nice work!',
        duration: const Duration(seconds: 30),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task timer test scheduled (30s).')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unable to schedule task timer test.'),
            backgroundColor: scheme.error,
          ),
        );
      }
    }
  }

  Future<void> _debugAddThreeTasks() async {
    final scheme = Theme.of(context).colorScheme;
    try {
      final pool = await _loadEffectivePool();
      final lastSeenDate = await _repo.getLastSeenDate();
      final lastSeenIds = await _repo.getLastSeenTaskIds();
      final avoidIds = lastSeenDate == _todayKey()
          ? lastSeenIds.toSet()
          : <String>{};
      final currentIds = _today.map((t) => t.id).toSet();
      final picked = _controller.pickTasksNoRepeat(
        pool: pool,
        count: 3,
        seedKey: 'debug_add_${DateTime.now().millisecondsSinceEpoch}',
        avoidIds: currentIds.union(avoidIds),
      );

      if (picked.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No extra tasks available.')),
          );
        }
        return;
      }

      final updated = [
        ..._today,
        ...picked.map((task) => task.newAssignment()),
      ];
      await _repo.saveSelectedTasks(updated);
      await _controller.updateLastSeen(dateKey: _todayKey(), tasks: picked);

      if (!mounted) return;
      _updateState(() {
        _today = updated;
        for (final task in picked) {
          _completed[task.id] = false;
        }
      });
      unawaited(_syncHomeWidgetSnapshot());
      _track('debug_add_tasks', {'count': picked.length});
      final noun = picked.length == 1 ? 'task' : 'tasks';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${picked.length} debug $noun added.')),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Unable to add debug tasks.'),
            backgroundColor: scheme.error,
          ),
        );
      }
    }
  }

  Future<void> _ensureProfileNamePrompt({bool forceIfMissing = false}) async {
    if (!mounted) return;
    final existing = await _repo.getProfileName();
    if (!forceIfMissing && existing != null) return;
    if ((existing ?? '').isNotEmpty) {
      if (_profileName != existing) {
        _updateState(() => _profileName = existing!);
      }
      return;
    }
    await _openProfileEditor(forceRequired: true);
  }

  Future<void> _openProfileEditor({bool forceRequired = false}) async {
    if (!mounted) return;
    var draftName = _profileName;
    final formKey = GlobalKey<FormState>();
    final saved = await showDialog<String>(
      context: context,
      barrierDismissible: !forceRequired,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);

        void submit() {
          if (!(formKey.currentState?.validate() ?? false)) return;
          Navigator.of(dialogContext).pop(draftName.trim());
        }

        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const SparkIconTile(
                        icon: Icons.auto_awesome_rounded,
                        size: 48,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _tr('What should we call you?'),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _tr('We use this name across your Sparkio experience.'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: HomeCardStyle.secondaryForeground(
                        theme.colorScheme,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Form(
                    key: formKey,
                    child: TextFormField(
                      initialValue: draftName,
                      autofocus: true,
                      enableInteractiveSelection: false,
                      textCapitalization: TextCapitalization.words,
                      maxLength: 24,
                      decoration: InputDecoration(
                        hintText: context.l10n.tr('Enter your first name'),
                        counterText: '',
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        if (text.isEmpty) {
                          return context.l10n.tr('Please enter your name');
                        }
                        if (text.length < 2) {
                          return context.l10n.tr('Name is too short');
                        }
                        return null;
                      },
                      onChanged: (value) => draftName = value,
                      onFieldSubmitted: (_) => submit(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: submit,
                    child: Text(context.l10n.tr('Done button')),
                  ),
                  if (!forceRequired) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: () => Navigator.of(dialogContext).maybePop(),
                      child: Text(context.l10n.tr('Cancel')),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );

    if (saved == null || saved.trim().isEmpty) return;
    final normalized = TaskRepository.sanitizeProfileName(saved);
    if (normalized.isEmpty) return;
    await _repo.setProfileName(normalized);
    if (!mounted) return;
    _updateState(() => _profileName = normalized);
  }
}

enum _RatePromptAction { later, rateNow }

class _DrawnCheckIcon extends StatelessWidget {
  const _DrawnCheckIcon({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = Curves.easeOut.transform(progress.clamp(0.0, 1.0));
    return SizedBox(
      width: 26,
      height: 26,
      child: Align(
        alignment: Alignment.centerLeft,
        widthFactor: t,
        child: Icon(Icons.check_rounded, size: 24, color: color),
      ),
    );
  }
}

class _SoftBurstPainter extends CustomPainter {
  const _SoftBurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final t = Curves.easeOut.transform(progress.clamp(0.0, 1.0));
    if (t <= 0) return;
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..style = PaintingStyle.fill;
    const count = 9;
    for (var i = 0; i < count; i++) {
      final angle = (pi * 2 / count) * i;
      final distance = ui.lerpDouble(8, 26, t)!;
      final dot = Offset(
        center.dx + cos(angle) * distance,
        center.dy + sin(angle) * distance,
      );
      final dotSize = ui.lerpDouble(3.4, 1.2, t)!;
      paint.color = color.withOpacity((1 - t) * 0.22);
      canvas.drawCircle(dot, dotSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SoftBurstPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _MomentumRing extends StatelessWidget {
  const _MomentumRing({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final p = progress.clamp(0.0, 1.0);
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 52,
            height: 52,
            child: CircularProgressIndicator(
              value: p,
              strokeWidth: 4.5,
              backgroundColor: color.withOpacity(0.16),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          Icon(
            Icons.bolt_rounded,
            size: 18,
            color: Color.alphaBlend(color.withOpacity(0.2), scheme.onSurface),
          ),
        ],
      ),
    );
  }
}

class _LevelUpOverlayCard extends StatelessWidget {
  const _LevelUpOverlayCard({
    required this.previousLevel,
    required this.newLevel,
    required this.levelTitle,
    required this.totalXp,
    required this.xpInLevel,
    required this.xpToNextLevel,
    required this.unlockedFeature,
    required this.onClose,
  });

  final int previousLevel;
  final int newLevel;
  final String levelTitle;
  final int totalXp;
  final int xpInLevel;
  final int xpToNextLevel;
  final String? unlockedFeature;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final safeXpToNext = xpToNextLevel <= 0 ? 1 : xpToNextLevel;
    final clampedInLevel = xpInLevel.clamp(0, safeXpToNext);
    final unlocks = [
      if (unlockedFeature != null)
        _tr('Unlocked: {feature}', {'feature': _tr(unlockedFeature!)}),
      if (previousLevel < LevelUnlocks.themeSwitcherLevel &&
          newLevel >= LevelUnlocks.themeSwitcherLevel)
        context.l10n.darkThemeUnlockedMessage,
    ];

    return SizedBox(
      width: min(MediaQuery.of(context).size.width - 32, 360),
      child: SparkHeroCard(
        child: Builder(
          builder: (context) {
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 88),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_tr('Lv {level}', {'level': previousLevel})} → $newLevel',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tr('Level up'),
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _tr('You reached level {level} · {title}', {
                    'level': newLevel,
                    'title': levelTitle,
                  }),
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _tr('Total XP: {xp}', {'xp': totalXp}),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                for (final unlock in unlocks) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      borderRadius: HomeCardStyle.innerBorderRadius,
                      color: Colors.white.withOpacity(0.12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.lock_open_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            unlock,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SparkProgressBar(value: clampedInLevel / safeXpToNext),
                const SizedBox(height: 6),
                Text(
                  _tr('{current}/{total} XP to next level', {
                    'current': clampedInLevel,
                    'total': safeXpToNext,
                  }),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                SparkHeroButton(label: _tr('Continue'), onPressed: onClose),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AllDoneOverlay extends StatelessWidget {
  const _AllDoneOverlay({
    required this.streakCount,
    required this.onViewStats,
    this.nextBestSuggestion,
    this.onStartNextBestSpark,
  });

  final int streakCount;
  final VoidCallback onViewStats;
  final _NextBestSparkSuggestion? nextBestSuggestion;
  final Future<void> Function()? onStartNextBestSpark;

  @override
  Widget build(BuildContext context) {
    return _AllDoneOverlayBody(
      streakCount: streakCount,
      onViewStats: onViewStats,
      nextBestSuggestion: nextBestSuggestion,
      onStartNextBestSpark: onStartNextBestSpark,
    );
  }
}

class _AllDoneOverlayBody extends StatefulWidget {
  const _AllDoneOverlayBody({
    required this.streakCount,
    required this.onViewStats,
    this.nextBestSuggestion,
    this.onStartNextBestSpark,
  });

  final int streakCount;
  final VoidCallback onViewStats;
  final _NextBestSparkSuggestion? nextBestSuggestion;
  final Future<void> Function()? onStartNextBestSpark;

  @override
  State<_AllDoneOverlayBody> createState() => _AllDoneOverlayBodyState();
}

class _AllDoneOverlayBodyState extends State<_AllDoneOverlayBody>
    with SingleTickerProviderStateMixin {
  late final AnimationController _settleController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
  )..forward();
  late final Animation<double> _cardScale = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 0.965,
        end: 1.01,
      ).chain(CurveTween(curve: Curves.easeOutCubic)),
      weight: 58,
    ),
    TweenSequenceItem(
      tween: Tween<double>(
        begin: 1.01,
        end: 1.0,
      ).chain(CurveTween(curve: Curves.easeInOutCubic)),
      weight: 42,
    ),
  ]).animate(_settleController);
  bool _startingNextBest = false;

  Future<void> _handleStartNextBestSpark() async {
    final action = widget.onStartNextBestSpark;
    if (action == null || _startingNextBest) return;
    setState(() => _startingNextBest = true);
    await action();
    if (!mounted) return;
    setState(() => _startingNextBest = false);
  }

  @override
  void dispose() {
    _settleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 32),
        child: ScaleTransition(
          scale: _cardScale,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SparkHeroCard(
              category: 'done',
              child: Builder(
                builder: (context) {
                  final theme = Theme.of(context);
                  final scheme = theme.colorScheme;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.white.withOpacity(0.16),
                          ),
                          child: const Icon(
                            Icons.task_alt_rounded,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        l10n.tr("You're set for today."),
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        widget.streakCount > 0
                            ? '${l10n.currentStreak(widget.streakCount)}. ${l10n.tr('See you tomorrow.')}'
                            : l10n.tr('See you tomorrow.'),
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      if (widget.nextBestSuggestion != null) ...[
                        const SizedBox(height: 18),
                        _NextBestSparkCard(
                          suggestion: widget.nextBestSuggestion!,
                          onStart: _handleStartNextBestSpark,
                          busy: _startingNextBest,
                        ),
                      ],
                      const SizedBox(height: 18),
                      if (widget.nextBestSuggestion == null)
                        SparkHeroButton(
                          label: l10n.tr('Close'),
                          icon: Icons.check_rounded,
                          onPressed: () => Navigator.of(context).maybePop(),
                        )
                      else
                        TextButton.icon(
                          onPressed: () => Navigator.of(context).maybePop(),
                          icon: const Icon(Icons.check_rounded, size: 18),
                          label: Text(l10n.tr('Close')),
                        ),
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: widget.onViewStats,
                        icon: const Icon(Icons.insights_rounded, size: 18),
                        label: Text(l10n.tr('View progress')),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NextBestSparkSuggestion {
  const _NextBestSparkSuggestion({required this.task, required this.reason});

  final Task task;
  final String reason;
}

class _NextBestSparkCard extends StatelessWidget {
  const _NextBestSparkCard({
    required this.suggestion,
    required this.onStart,
    required this.busy,
  });

  final _NextBestSparkSuggestion suggestion;
  final VoidCallback onStart;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final durationSec = suggestion.task.totalDurationSeconds;
    final durationLabel = durationSec >= 60
        ? l10n.minuteShortLabel((durationSec / 60).ceil())
        : l10n.secondsLabel(durationSec);
    final localizedTitle = TaskLocalizer.localizeTitle(
      suggestion.task.title,
      localeCode: Localizations.localeOf(context).languageCode,
      category: suggestion.task.category,
      taskId: suggestion.task.id,
    );
    final xpLabel = '+${suggestion.task.xpReward} XP';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: HomeCardStyle.innerBorderRadius,
        color: Colors.white.withOpacity(0.12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.yourNextTinyStep,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withOpacity(0.14),
                ),
                child: TaskCategoryStyle.iconWidget(
                  suggestion.task.category,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.categoryBadgeLabel(suggestion.task.category),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    Text(
                      localizedTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (icon, label) in [
                (Icons.schedule_rounded, durationLabel),
                (Icons.bolt_rounded, xpLabel),
                (Icons.auto_awesome_rounded, suggestion.reason),
              ])
                SparkPill(
                  icon: icon,
                  label: label,
                  tone: Colors.white,
                  maxLines: 1,
                ),
            ],
          ),
          const SizedBox(height: 14),
          busy
              ? const SizedBox(
                  height: 48,
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : SparkHeroButton(
                  label: l10n.beginNow,
                  icon: Icons.bolt_rounded,
                  minHeight: 48,
                  onPressed: onStart,
                ),
          const SizedBox(height: 8),
          Text(
            l10n.noPressureJustMomentum,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

enum _InAppNudgeAction {
  startQuickTask,
  completeFinishedTimer,
  openWeeklyPlan,
  openMorningIntention,
  openEveningReview,
  openWeeklyClosing,
}

class _InAppNudge {
  const _InAppNudge({
    required this.id,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
    required this.action,
  });

  final String id;
  final IconData icon;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final _InAppNudgeAction action;
}

class _InAppNudgeCard extends StatelessWidget {
  const _InAppNudgeCard({
    required this.nudge,
    required this.onAction,
    required this.onDismiss,
  });

  final _InAppNudge nudge;
  final VoidCallback onAction;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
      decoration: HomeCardStyle.decoration(scheme),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SparkIconTile(icon: nudge.icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nudge.title,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  nudge.subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: HomeCardStyle.secondaryForeground(scheme),
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: onAction,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                  child: Text(nudge.ctaLabel),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onDismiss,
            icon: const Icon(Icons.close_rounded, size: 18),
            tooltip: _tr('Dismiss'),
            visualDensity: VisualDensity.compact,
            style: IconButton.styleFrom(
              foregroundColor: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
