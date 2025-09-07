/*
 * ملف animations.dart - نظام الحركات والتأثيرات المتقدمة 2025
 * 
 * يحتوي على:
 * - حركات متقدمة ومدهشة
 * - تأثيرات بصرية جذابة
 * - تنقلات سلسة وجميلة
 * - حركات نيومورفيزم وجلاس مورفيزم
 * - تأثيرات تفاعلية حديثة
 */

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// فئة الحركات والتأثيرات المتقدمة
class AppAnimations {
  AppAnimations._();

  // ===== مدد الحركات =====
  
  static const Duration ultraFast = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 200);
  static const Duration medium = Duration(milliseconds: 300);
  static const Duration slow = Duration(milliseconds: 500);
  static const Duration ultraSlow = Duration(milliseconds: 800);
  static const Duration epic = Duration(milliseconds: 1200);

  // ===== منحنيات الحركة المتقدمة =====
  
  static const Curve elasticOut = Curves.elasticOut;
  static const Curve bounceOut = Curves.bounceOut;
  static const Curve backOut = Curves.easeOutBack;
  static const Curve smoothTransition = Curves.easeInOutCubic;
  static const Curve dramaticEntry = Curves.easeOutExpo;
  static const Curve gentleFloat = Curves.easeInOutSine;

  // ===== حركات الدخول المدهشة =====
  
  /// حركة دخول من الأسفل مع ارتداد
  static List<Effect> slideUpBounce({
    Duration? duration,
    Duration? delay,
  }) => [
    SlideEffect(
      begin: const Offset(0, 1),
      end: Offset.zero,
      duration: duration ?? medium,
      delay: delay ?? Duration.zero,
      curve: bounceOut,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? medium,
      delay: delay ?? Duration.zero,
    ),
  ];

  /// حركة دخول مع تكبير وتدوير
  static List<Effect> scaleRotateEntry({
    Duration? duration,
    Duration? delay,
  }) => [
    ScaleEffect(
      begin: const Offset(0.3, 0.3),
      end: const Offset(1, 1),
      duration: duration ?? slow,
      delay: delay ?? Duration.zero,
      curve: elasticOut,
    ),
    RotateEffect(
      begin: 0.5,
      end: 0,
      duration: duration ?? slow,
      delay: delay ?? Duration.zero,
      curve: elasticOut,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? fast,
      delay: delay ?? Duration.zero,
    ),
  ];

  /// حركة دخول مع تأثير الموجة
  static List<Effect> waveEntry({
    Duration? duration,
    Duration? delay,
  }) => [
    SlideEffect(
      begin: const Offset(-1, 0),
      end: Offset.zero,
      duration: duration ?? medium,
      delay: delay ?? Duration.zero,
      curve: elasticOut,
    ),
    ScaleEffect(
      begin: const Offset(0.8, 0.8),
      end: const Offset(1, 1),
      duration: duration ?? medium,
      delay: delay ?? Duration.zero,
      curve: bounceOut,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? fast,
      delay: delay ?? Duration.zero,
    ),
  ];

  /// حركة دخول مع تأثير الانفجار
  static List<Effect> explosiveEntry({
    Duration? duration,
    Duration? delay,
  }) => [
    ScaleEffect(
      begin: const Offset(0, 0),
      end: const Offset(1.1, 1.1),
      duration: duration ?? fast,
      delay: delay ?? Duration.zero,
      curve: dramaticEntry,
    ),
    ScaleEffect(
      begin: const Offset(1.1, 1.1),
      end: const Offset(1, 1),
      duration: duration ?? fast,
      delay: (delay ?? Duration.zero) + fast,
      curve: bounceOut,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? fast,
      delay: delay ?? Duration.zero,
    ),
  ];

  // ===== حركات التفاعل =====
  
  /// حركة النقر مع تأثير النبض
  static List<Effect> tapPulse({
    Duration? duration,
  }) => [
    ScaleEffect(
      begin: const Offset(1, 1),
      end: const Offset(0.95, 0.95),
      duration: duration ?? ultraFast,
      curve: Curves.easeInOut,
    ),
    ScaleEffect(
      begin: const Offset(0.95, 0.95),
      end: const Offset(1, 1),
      duration: duration ?? ultraFast,
      delay: duration ?? ultraFast,
      curve: bounceOut,
    ),
  ];

  /// حركة التحويم مع رفع
  static List<Effect> hoverLift({
    Duration? duration,
  }) => [
    MoveEffect(
      begin: Offset.zero,
      end: const Offset(0, -8),
      duration: duration ?? medium,
      curve: gentleFloat,
    ),
    ScaleEffect(
      begin: const Offset(1, 1),
      end: const Offset(1.02, 1.02),
      duration: duration ?? medium,
      curve: gentleFloat,
    ),
  ];

  /// حركة الاهتزاز للتنبيه
  static List<Effect> shake({
    Duration? duration,
    int? count,
  }) => [
    ShakeEffect(
      duration: duration ?? medium,
      hz: count?.toDouble() ?? 4,
      offset: const Offset(5, 0),
      curve: Curves.easeInOut,
    ),
  ];

  // ===== حركات التنقل بين الصفحات =====
  
  /// تنقل مع انزلاق من اليمين
  static Widget slideFromRight({
    required Widget child,
    Duration? duration,
  }) {
    return child.animate().slideX(
      begin: 1,
      end: 0,
      duration: duration ?? medium,
      curve: smoothTransition,
    ).fadeIn(
      duration: duration ?? fast,
    );
  }

  /// تنقل مع انزلاق من اليسار
  static Widget slideFromLeft({
    required Widget child,
    Duration? duration,
  }) {
    return child.animate().slideX(
      begin: -1,
      end: 0,
      duration: duration ?? medium,
      curve: smoothTransition,
    ).fadeIn(
      duration: duration ?? fast,
    );
  }

  /// تنقل مع تأثير التلاشي والتكبير
  static Widget fadeScale({
    required Widget child,
    Duration? duration,
  }) {
    return child.animate().fadeIn(
      duration: duration ?? medium,
      curve: smoothTransition,
    ).scale(
      begin: const Offset(0.8, 0.8),
      end: const Offset(1, 1),
      duration: duration ?? medium,
      curve: elasticOut,
    );
  }

  /// تنقل مع تأثير الدوران
  static Widget rotateTransition({
    required Widget child,
    Duration? duration,
  }) {
    return child.animate().rotate(
      begin: 0.1,
      end: 0,
      duration: duration ?? slow,
      curve: elasticOut,
    ).fadeIn(
      duration: duration ?? fast,
    ).scale(
      begin: const Offset(0.9, 0.9),
      end: const Offset(1, 1),
      duration: duration ?? slow,
      curve: elasticOut,
    );
  }

  // ===== حركات القوائم والشبكات =====
  
  /// حركة ظهور العناصر بالتتابع
  static List<Effect> staggeredListEntry({
    required int index,
    Duration? duration,
    Duration? staggerDelay,
  }) => [
    SlideEffect(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
      duration: duration ?? medium,
      delay: (staggerDelay ?? const Duration(milliseconds: 100)) * index,
      curve: smoothTransition,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? medium,
      delay: (staggerDelay ?? const Duration(milliseconds: 100)) * index,
    ),
  ];

  /// حركة ظهور البطاقات مع تأثير الموجة
  static List<Effect> cardWaveEntry({
    required int index,
    Duration? duration,
  }) => [
    ScaleEffect(
      begin: const Offset(0.8, 0.8),
      end: const Offset(1, 1),
      duration: duration ?? slow,
      delay: Duration(milliseconds: index * 150),
      curve: elasticOut,
    ),
    SlideEffect(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
      duration: duration ?? medium,
      delay: Duration(milliseconds: index * 150),
      curve: bounceOut,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? fast,
      delay: Duration(milliseconds: index * 150),
    ),
  ];

  // ===== حركات خاصة بالأزرار =====
  
  /// حركة زر مع تأثير الموجة
  static List<Effect> buttonRipple({
    Duration? duration,
  }) => [
    ScaleEffect(
      begin: const Offset(1, 1),
      end: const Offset(1.05, 1.05),
      duration: duration ?? ultraFast,
      curve: Curves.easeOut,
    ),
    ScaleEffect(
      begin: const Offset(1.05, 1.05),
      end: const Offset(1, 1),
      duration: duration ?? ultraFast,
      delay: duration ?? ultraFast,
      curve: Curves.easeIn,
    ),
  ];

  /// حركة زر مع تأثير النيون
  static List<Effect> neonGlow({
    Duration? duration,
  }) => [
    ShimmerEffect(
      duration: duration ?? epic,
      color: Colors.white.withOpacity(0.3),
    ),
    ScaleEffect(
      begin: const Offset(1, 1),
      end: const Offset(1.02, 1.02),
      duration: duration ?? medium,
      curve: gentleFloat,
    ),
  ];

  // ===== حركات التحميل =====
  
  /// حركة دوران للتحميل
  static List<Effect> loadingSpinner({
    Duration? duration,
  }) => [
    RotateEffect(
      begin: 0,
      end: 1,
      duration: duration ?? Duration(milliseconds: 1000),
      curve: Curves.linear,
    ),
  ];

  /// حركة نبض للتحميل
  static List<Effect> loadingPulse({
    Duration? duration,
  }) => [
    ScaleEffect(
      begin: const Offset(0.8, 0.8),
      end: const Offset(1.2, 1.2),
      duration: duration ?? Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    ),
    FadeEffect(
      begin: 0.3,
      end: 1,
      duration: duration ?? Duration(milliseconds: 800),
      curve: Curves.easeInOut,
    ),
  ];

  // ===== حركات الإشعارات =====
  
  /// حركة ظهور الإشعار من الأعلى
  static List<Effect> notificationSlideDown({
    Duration? duration,
  }) => [
    SlideEffect(
      begin: const Offset(0, -1),
      end: Offset.zero,
      duration: duration ?? medium,
      curve: bounceOut,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? fast,
    ),
  ];

  /// حركة اختفاء الإشعار
  static List<Effect> notificationSlideUp({
    Duration? duration,
  }) => [
    SlideEffect(
      begin: Offset.zero,
      end: const Offset(0, -1),
      duration: duration ?? fast,
      curve: Curves.easeInBack,
    ),
    FadeEffect(
      begin: 1,
      end: 0,
      duration: duration ?? fast,
    ),
  ];

  // ===== حركات خاصة بالمحتوى =====
  
  /// حركة كشف المحتوى
  static List<Effect> contentReveal({
    Duration? duration,
    Duration? delay,
  }) => [
    SlideEffect(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
      duration: duration ?? slow,
      delay: delay ?? Duration.zero,
      curve: dramaticEntry,
    ),
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? medium,
      delay: delay ?? Duration.zero,
    ),
    ScaleEffect(
      begin: const Offset(0.95, 0.95),
      end: const Offset(1, 1),
      duration: duration ?? slow,
      delay: delay ?? Duration.zero,
      curve: elasticOut,
    ),
  ];

  /// حركة تأثير الكتابة
  static List<Effect> typewriterEffect({
    Duration? duration,
  }) => [
    FadeEffect(
      begin: 0,
      end: 1,
      duration: duration ?? medium,
    ),
    SlideEffect(
      begin: const Offset(-0.1, 0),
      end: Offset.zero,
      duration: duration ?? medium,
      curve: Curves.easeOut,
    ),
  ];
}

/// فئة تأثيرات الصفحات المتقدمة
class PageTransitions {
  PageTransitions._();

  /// تنقل مع تأثير الكتاب
  static PageRouteBuilder bookFlip<T>({
    required Widget page,
    Duration? duration,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration ?? AppAnimations.slow,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = 0.0;
        const end = 1.0;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return Transform(
              alignment: Alignment.centerLeft,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateY((1 - animation.value) * 1.5),
              child: child,
            );
          },
          child: child,
        );
      },
    );
  }

  /// تنقل مع تأثير الموجة
  static PageRouteBuilder waveTransition<T>({
    required Widget page,
    Duration? duration,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration ?? AppAnimations.medium,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(CurvedAnimation(
            parent: animation,
            curve: Curves.elasticOut,
          )),
          child: child,
        );
      },
    );
  }

  /// تنقل مع تأثير التلاشي والتكبير
  static PageRouteBuilder fadeScale<T>({
    required Widget page,
    Duration? duration,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration ?? AppAnimations.medium,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.8,
              end: 1.0,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            )),
            child: child,
          ),
        );
      },
    );
  }

  /// تنقل مع تأثير الدوران ثلاثي الأبعاد
  static PageRouteBuilder rotate3D<T>({
    required Widget page,
    Duration? duration,
  }) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration ?? AppAnimations.slow,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return AnimatedBuilder(
          animation: animation,
          builder: (context, child) {
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX((1 - animation.value) * 0.5)
                ..rotateY((1 - animation.value) * 0.3),
              child: Opacity(
                opacity: animation.value,
                child: child,
              ),
            );
          },
          child: child,
        );
      },
    );
  }
}

