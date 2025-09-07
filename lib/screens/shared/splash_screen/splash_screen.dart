import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _logoAnimationController;
  late AnimationController _textAnimationController;
  late AnimationController _progressAnimationController;

  late Animation<double> _logoScaleAnimation;
  late Animation<double> _logoRotationAnimation;
  late Animation<double> _textFadeAnimation;
  late Animation<Offset> _textSlideAnimation;
  late Animation<double> _progressAnimation;

  String _loadingText = 'جاري التحميل...';
  double _progress = 0.0;

  final List<String> _loadingSteps = [
    'تهيئة التطبيق...',
    'تحميل البيانات...',
    'التحقق من المصادقة...',
    'إعداد الواجهة...',
    'تحضير المحتوى...',
    'اكتمل التحميل!',
  ];

  @override
  void initState() {
    super.initState();

    _initializeAnimations();
    _startAnimations();
    _checkAuthenticationAndNavigate();
  }

  void _initializeAnimations() {
    // رسوم متحركة للشعار
    _logoAnimationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _logoScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: Curves.elasticOut,
      ),
    );

    _logoRotationAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _logoAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // رسوم متحركة للنص
    _textAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _textFadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _textAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    _textSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _textAnimationController,
            curve: Curves.easeOutCubic,
          ),
        );

    // رسوم متحركة لشريط التقدم
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _progressAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  void _startAnimations() {
    // بدء رسوم الشعار
    _logoAnimationController.forward();

    // بدء رسوم النص بعد تأخير
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _textAnimationController.forward();
      }
    });

    // بدء رسوم شريط التقدم بعد تأخير أكبر
    Future.delayed(const Duration(milliseconds: 1000), () {
      if (mounted) {
        _progressAnimationController.forward();
        _simulateLoading();
      }
    });
  }

  void _simulateLoading() {
    int currentStep = 0;

    void updateStep() {
      if (currentStep < _loadingSteps.length && mounted) {
        setState(() {
          _loadingText = _loadingSteps[currentStep];
          _progress = (currentStep + 1) / _loadingSteps.length;
        });

        currentStep++;

        if (currentStep < _loadingSteps.length) {
          Future.delayed(const Duration(milliseconds: 500), updateStep);
        }
      }
    }

    updateStep();
  }

  Future<void> _checkAuthenticationAndNavigate() async {
    // انتظار لمدة كافية لعرض الرسوم المتحركة
    await Future.delayed(const Duration(milliseconds: 4000));

    if (!mounted) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // التحقق من حالة المصادقة
      await authProvider.checkAuthStatus();

      if (mounted) {
        if (authProvider.isAuthenticated) {
          // المستخدم مسجل الدخول، الانتقال للشاشة الرئيسية
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          // المستخدم غير مسجل الدخول، الانتقال لشاشة تسجيل الدخول
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
    } catch (e) {
      // في حالة حدوث خطأ، الانتقال لشاشة تسجيل الدخول
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }
    }
  }

  @override
  void dispose() {
    _logoAnimationController.dispose();
    _textAnimationController.dispose();
    _progressAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppColors.primary,
              AppColors.primary.withOpacity(0.8),
              AppColors.secondary,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                flex: 3,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildAnimatedLogo(),
                      const SizedBox(height: 40),
                      _buildAnimatedTitle(),
                      const SizedBox(height: 16),
                      _buildAnimatedSubtitle(),
                    ],
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildLoadingIndicator(),
                    const SizedBox(height: 20),
                    _buildLoadingText(),
                    const SizedBox(height: 40),
                    _buildVersionInfo(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedLogo() {
    return AnimatedBuilder(
      animation: _logoAnimationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _logoScaleAnimation.value,
          child: Transform.rotate(
            angle: _logoRotationAnimation.value * 0.1,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Icon(Icons.school, size: 60, color: AppColors.primary),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedTitle() {
    return FadeTransition(
      opacity: _textFadeAnimation,
      child: SlideTransition(
        position: _textSlideAnimation,
        child: Text(
          'منصة التعلم المتكاملة',
          style: AppTextStyles.heading2.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildAnimatedSubtitle() {
    return FadeTransition(
      opacity: _textFadeAnimation,
      child: SlideTransition(
        position: _textSlideAnimation,
        child: Text(
          'تعلم • نظم • احجز',
          style: AppTextStyles.bodyLarge.copyWith(
            color: Colors.white.withOpacity(0.9),
            fontSize: 18,
            letterSpacing: 2,
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      width: 280,
      height: 6,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        borderRadius: BorderRadius.circular(3),
      ),
      child: AnimatedBuilder(
        animation: _progressAnimation,
        builder: (context, child) {
          return Stack(
            children: [
              Container(
                width: 280 * _progress,
                height: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.white, Colors.white.withOpacity(0.8)],
                  ),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              // تأثير الوميض
              if (_progress > 0)
                Positioned(
                      left: (280 * _progress) - 20,
                      child: Container(
                        width: 20,
                        height: 6,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.transparent,
                              Colors.white.withOpacity(0.8),
                              Colors.transparent,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(duration: 1000.ms),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoadingText() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        _loadingText,
        key: ValueKey(_loadingText),
        style: AppTextStyles.bodyMedium.copyWith(
          color: Colors.white.withOpacity(0.9),
          fontSize: 16,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildVersionInfo() {
    return Column(
      children: [
        Text(
          'الإصدار 1.0.0',
          style: AppTextStyles.bodySmall.copyWith(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '© 2025 منصة التعلم المتكاملة',
          style: AppTextStyles.bodySmall.copyWith(
            color: Colors.white.withOpacity(0.7),
            fontSize: 10,
          ),
        ),
      ],
    ).animate().fadeIn(delay: 2000.ms);
  }
}
