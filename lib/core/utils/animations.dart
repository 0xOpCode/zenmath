import 'package:flutter/material.dart';

class ZenAnimations {
  // Durations (all <= 400ms)
  static const Duration tapFeedback = Duration(milliseconds: 160);
  static const Duration popoverEnter = Duration(milliseconds: 250);
  static const Duration popoverExit = Duration(milliseconds: 180);
  static const Duration sheetEnter = Duration(milliseconds: 280);
  static const Duration sheetExit = Duration(milliseconds: 200);
  static const Duration pageTransition = Duration(milliseconds: 250);
  static const Duration staggerDelay = Duration(milliseconds: 35);
  static const Duration ringSettle = Duration(milliseconds: 350);

  // Editorial Curve
  static const Curve easeOutEditorial = Cubic(0.16, 1.0, 0.3, 1.0);
  static const Curve easeOutUI = easeOutEditorial;
  static const Curve easeInOutUI = easeOutEditorial;

  static bool shouldReduceMotion(
    BuildContext context, {
    bool animationsEnabled = true,
  }) {
    return !animationsEnabled || MediaQuery.disableAnimationsOf(context);
  }

  static Route<T> slideUpRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (shouldReduceMotion(context)) {
          return FadeTransition(opacity: animation, child: child);
        }
        final tween = Tween(begin: const Offset(0.0, 0.08), end: Offset.zero)
            .chain(CurveTween(curve: easeOutEditorial));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: animation.drive(tween),
            child: child,
          ),
        );
      },
      transitionDuration: pageTransition,
      reverseTransitionDuration: sheetExit,
    );
  }

  static Route<T> fadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation.drive(CurveTween(curve: easeOutEditorial)),
          child: child,
        );
      },
      transitionDuration: popoverEnter,
    );
  }
}
