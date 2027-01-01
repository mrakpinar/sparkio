import 'package:flutter/material.dart';

/// A brief entrance that keeps its progress across ordinary parent rebuilds.
class HomeCardEntrance extends StatelessWidget {
  const HomeCardEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
  });

  final Widget child;

  /// Lets rows that belong together arrive one after the other.
  final Duration delay;

  static const _length = 260;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: reduceMotion
          ? Duration.zero
          : delay + const Duration(milliseconds: _length),
      curve: Interval(
        delay.inMilliseconds / (delay.inMilliseconds + _length),
        1,
        curve: Curves.easeOutCubic,
      ),
      child: child,
      builder: (context, value, child) {
        final progress = reduceMotion ? 1.0 : value;
        return Opacity(
          opacity: progress,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - progress)),
            child: child,
          ),
        );
      },
    );
  }
}
