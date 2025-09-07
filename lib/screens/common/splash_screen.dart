/*
 * ملف splash_screen.dart - شاشة البداية (Splash Screen)
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تظهر شعار التطبيق مع رسوم متحركة جميلة
 * 2. تتحقق من حالة تسجيل الدخول للمستخدم
 * 3. تحمل البيانات الأساسية للتطبيق
 * 4. توجه المستخدم إلى الشاشة المناسبة (تسجيل دخول أو الرئيسية)
 * 5. تعرض شريط تقدم أثناء التحميل
 * 
 * هذه الشاشة تظهر لمدة 3 ثوانٍ كحد أدنى لإعطاء انطباع احترافي
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// استيراد الملفات المطلوبة
import '../../providers/auth_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/task_provider.dart';
import '../../services/user_service.dart'; // إضافة خدمة المستخدم
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';
import 'onboarding_screen.dart';
import 'main_home_screen.dart';

/*
 * كلاس SplashScreen - شاشة البداية الرئيسية
 * 
 * هذا الكلاس يرث من StatefulWidget لأنه يحتاج إلى:
 * 1. إدارة حالة الرسوم المتحركة
 * 2. تتبع حالة التحميل
 * 3. التحكم في التوقيت
 */
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

/*
 * كلاس _SplashScreenState - حالة شاشة البداية
 */
class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // ===== المتغيرات =====

  /// متحكم الرسوم المتحركة للشعار
  late AnimationController _logoAnimationController;

  /// متحكم الرسوم المتحركة للنص
  late AnimationController _textAnimationController;

  /// رسم متحرك لتكبير الشعار
  late Animation<double> _logoScaleAnimation;

  /// رسم متحرك لشفافية الشعار
  late Animation<double> _logoOpacityAnimation;

  /// رسم متحرك لانزلاق النص من الأسفل
  late Animation<Offset> _textSlideAnimation;

  /// رسم متحرك لشفافية النص
  late Animation<double> _textOpacityAnimation;

  /// حالة التحميل
  bool _isLoading = true;

  /// نسبة التقدم في التحميل
  double _progress = 0.0;

  /// رسالة التحميل الحالية
  String _loadingMessage = 'جاري التحميل...';

  /*
   * دالة initState - تستدعى عند إنشاء الشاشة
   * 
   * هذه الدالة تقوم بـ:
   * 1. إعداد متحكمات الرسوم المتحركة
   * 2. إعداد الرسوم المتحركة
   * 3. بدء عملية التحميل
   */
  @override
  void initState() {
    super.initState();
    _initializeAnimations(); // إعداد الرسوم المتحركة
    _startSplashSequence(); // بدء تسلسل شاشة البداية
  }

  /*
   * دالة _initializeAnimations - إعداد جميع الرسوم المتحركة
   */
  void _initializeAnimations() {
    // إعداد متحكم الرسوم المتحركة للشعار (مدة ثانية واحدة)
    _logoAnimationController = AnimationController(
      duration: AppConstants.animationDurationLong,
      vsync: this,
    );

    // إعداد متحكم الرسوم المتحركة للنص (مدة نصف ثانية)
    _textAnimationController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    // رسم متحرك لتكبير الشعار من 0.5 إلى 1.0
    _logoScaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: Curves.elasticOut, // منحنى مرن للحركة
      ),
    );

    // رسم متحرك لشفافية الشعار من 0.0 إلى 1.0
    _logoOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: Curves.easeIn, // منحنى سلس للظهور
      ),
    );

    // رسم متحرك لانزلاق النص من الأسفل
    _textSlideAnimation =
        Tween<Offset>(
          begin: const Offset(0, 1), // يبدأ من الأسفل
          end: Offset.zero, // ينتهي في المكان الطبيعي
        ).animate(
          CurvedAnimation(
            parent: _textAnimationController,
            curve: Curves.easeOutBack, // منحنى مع ارتداد خفيف
          ),
        );

    // رسم متحرك لشفافية النص
    _textOpacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textAnimationController, curve: Curves.easeIn),
    );
  }

  /*
   * دالة _startSplashSequence - بدء تسلسل شاشة البداية
   * 
   * هذه الدالة تنسق جميع العمليات:
   * 1. بدء الرسوم المتحركة
   * 2. محاكاة التحميل
   * 3. التحقق من حالة المستخدم
   * 4. التوجيه إلى الشاشة المناسبة
   */
  Future<void> _startSplashSequence() async {
    // بدء رسم متحرك للشعار
    _logoAnimationController.forward();

    // انتظار نصف ثانية ثم بدء رسم متحرك للنص
    await Future.delayed(const Duration(milliseconds: 500));
    _textAnimationController.forward();

    // بدء عملية التحميل المحاكية
    await _simulateLoading();

    // التحقق من حالة المستخدم والتوجيه
    await _checkUserStatusAndNavigate();
  }

  /*
   * دالة _simulateLoading - محاكاة عملية التحميل
   * 
   * هذه الدالة تحاكي تحميل البيانات مع عرض التقدم
   */
  Future<void> _simulateLoading() async {
    // قائمة رسائل التحميل
    final loadingSteps = [
      'تهيئة التطبيق...',
      'تحميل البيانات...',
      'التحقق من الاتصال...',
      'إعداد الواجهة...',
      'جاري الانتهاء...',
    ];

    // تنفيذ كل خطوة تحميل
    for (int i = 0; i < loadingSteps.length; i++) {
      setState(() {
        _loadingMessage = loadingSteps[i]; // تحديث رسالة التحميل
        _progress = (i + 1) / loadingSteps.length; // تحديث نسبة التقدم
      });

      // انتظار 400 مللي ثانية بين كل خطوة
      await Future.delayed(const Duration(milliseconds: 400));
    }

    // انتظار إضافي لضمان ظهور الشاشة لمدة كافية
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isLoading = false; // انتهاء التحميل
    });
  }

  /*
   * دالة _checkUserStatusAndNavigate - التحقق من حالة المستخدم والتوجيه
   */
  Future<void> _checkUserStatusAndNavigate() async {
    try {
      // الحصول على مزود المصادقة
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );
      final appointmentProvider = Provider.of<AppointmentProvider>(
        context,
        listen: false,
      );
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);

      // تحميل البيانات العامة من Firebase
      await _loadPublicData(courseProvider, appointmentProvider, taskProvider);

      // التحقق من حالة تسجيل الدخول
      await authProvider.checkAuthStatus();

      // انتظار قصير للتأثير البصري
      await Future.delayed(const Duration(milliseconds: 300));

      // التوجيه بناءً على حالة المستخدم
      if (!mounted) return; // التأكد من أن الشاشة ما زالت موجودة

      if (authProvider.isAuthenticated) {
        // إشعار مقدمي الخدمات بتغيير حالة المستخدم
        UserService.notifyProvidersOfUserChange(context);

        // المستخدم مسجل دخول - الانتقال للشاشة الرئيسية
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                MainHomeScreen(), // Remove const
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  // رسم متحرك للانتقال (تلاشي)
                  return FadeTransition(opacity: animation, child: child);
                },
            transitionDuration: AppConstants.animationDurationMedium,
          ),
        );
      } else {
        // للمطور: تسجيل دخول تجريبي كمستخدم مجهول
        // في الإنتاج، يجب إزالة هذا الكود
        if (kDebugMode) {
          final success = await authProvider.signInAnonymously();
          if (success) {
            // إشعار مقدمي الخدمات بتغيير حالة المستخدم
            UserService.notifyProvidersOfUserChange(context);

            Navigator.of(context).pushReplacement(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    MainHomeScreen(), // Remove const
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return FadeTransition(opacity: animation, child: child);
                    },
                transitionDuration: AppConstants.animationDurationMedium,
              ),
            );
            return;
          }
        }

        // المستخدم غير مسجل دخول - التحقق من عرض التعريف
        final hasSeenOnboarding = await authProvider.hasSeenOnboarding();

        if (hasSeenOnboarding) {
          // عرض شاشة تسجيل الدخول
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const LoginScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
              transitionDuration: AppConstants.animationDurationMedium,
            ),
          );
        } else {
          // عرض شاشات التعريف بالتطبيق
          Navigator.of(context).pushReplacement(
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) =>
                  const OnboardingScreen(),
              transitionsBuilder:
                  (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.0, 1.0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
              transitionDuration: AppConstants.animationDurationMedium,
            ),
          );
        }
      }
    } catch (e) {
      // في حالة حدوث خطأ، الانتقال لشاشة تسجيل الدخول
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  /*
   * دالة _loadPublicData - تحميل البيانات العامة من Firebase
   */
  Future<void> _loadPublicData(
    CourseProvider courseProvider,
    AppointmentProvider appointmentProvider,
    TaskProvider taskProvider,
  ) async {
    try {
      // تحميل جميع الدورات المتاحة
      await courseProvider.loadAllCourses();

      // تحميل مقدمي الخدمات
      await appointmentProvider.loadServiceProviders();

      // تحميل المهام العامة (إذا كانت موجودة)
      // يمكنك إضافة تحميل بيانات إضافية هنا

      debugPrint('✅ تم تحميل البيانات العامة من Firebase بنجاح');
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        // Even with permission denied, try to load public data
        debugPrint('تحذير في الصلاحيات: ${e.message}');
        try {
          // Try to load public courses without authentication
          await courseProvider.loadAllCourses();

          // Try to load public service providers without authentication
          await appointmentProvider.loadServiceProviders();
        } catch (publicError) {
          debugPrint('خطأ في تحميل البيانات العامة: $publicError');
          // لا نوقف التطبيق بسبب خطأ في تحميل البيانات
        }
      } else {
        debugPrint('❌ خطأ في تحميل البيانات العامة: $e');
        // لا نوقف التطبيق بسبب خطأ في تحميل البيانات
      }
    } catch (e) {
      debugPrint('❌ خطأ في تحميل البيانات العامة: $e');
      // لا نوقف التطبيق بسبب خطأ في تحميل البيانات
    }
  }

  /*
   * دالة dispose - تنظيف الموارد عند إغلاق الشاشة
   */
  @override
  void dispose() {
    _logoAnimationController.dispose(); // تنظيف متحكم رسوم الشعار
    _textAnimationController.dispose(); // تنظيف متحكم رسوم النص
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الشاشة
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // خلفية متدرجة جميلة
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Column(
                children: [
                  // المساحة العلوية
                  const Spacer(flex: 2),

                  // منطقة الشعار والعنوان
                  Expanded(
                    flex: 3,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // الشعار مع الرسوم المتحركة
                        AnimatedBuilder(
                          animation: _logoAnimationController,
                          builder: (context, child) {
                            return Transform.scale(
                              scale: _logoScaleAnimation.value,
                              child: Opacity(
                                opacity: _logoOpacityAnimation.value,
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: AppColors.primaryGradient,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryColor
                                            .withOpacity(0.3),
                                        blurRadius: 20,
                                        spreadRadius: 5,
                                      ),
                                    ],
                                  ),
                                  child: const Icon(
                                    Icons.school_rounded,
                                    size: 60,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: AppConstants.spacingLarge),

                        // عنوان التطبيق مع الرسوم المتحركة
                        AnimatedBuilder(
                          animation: _textAnimationController,
                          builder: (context, child) {
                            return SlideTransition(
                              position: _textSlideAnimation,
                              child: Opacity(
                                opacity: _textOpacityAnimation.value,
                                child: Column(
                                  children: [
                                    // اسم التطبيق
                                    Text(
                                      AppConstants.appName,
                                      style: AppTextStyles.headlineLarge
                                          .copyWith(
                                            color: AppColors.primaryColor,
                                            fontWeight: FontWeight.bold,
                                          ),
                                      textAlign: TextAlign.center,
                                    ),

                                    const SizedBox(
                                      height: AppConstants.spacingSmall,
                                    ),

                                    // وصف التطبيق
                                    Text(
                                      AppConstants.appDescription,
                                      style: AppTextStyles.bodyMedium.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),

                  // منطقة التحميل
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // عرض التحميل إذا كان نشطاً
                        if (_isLoading) ...[
                          // شريط التقدم
                          Container(
                            width: constraints.maxWidth * 0.6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: AppColors.grey300,
                              borderRadius: BorderRadius.circular(3),
                            ),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: _progress,
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppConstants.spacingMedium),

                          // رسالة التحميل
                          Text(
                            _loadingMessage,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),

                          const SizedBox(height: AppConstants.spacingSmall),

                          // نسبة التقدم
                          Text(
                            '${(_progress * 100).toInt()}%',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ] else ...[
                          // رسالة الانتهاء
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: AppColors.success,
                                size: AppConstants.iconSizeSmall,
                              ),
                              const SizedBox(width: AppConstants.spacingSmall),
                              Text(
                                'تم التحميل بنجاح',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.success,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),

                  // المساحة السفلية - تعديل لتقليل المساحة
                  const Spacer(flex: 1),

                  // معلومات الإصدار - استخدام Flexible للتحكم في الحجم
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppConstants.spacingLarge,
                      ),
                      child: Text(
                        'الإصدار ${AppConstants.appVersion}',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
