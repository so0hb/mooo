/*
 * ملف onboarding_screen.dart - شاشات التعريف بالتطبيق
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تعرض 3 شاشات تعريفية للمستخدمين الجدد
 * 2. تشرح مميزات التطبيق الرئيسية (التعليم، المواعيد، المهام)
 * 3. تحتوي على رسوم متحركة جذابة ومؤشر تقدم
 * 4. تسمح للمستخدم بالتنقل بين الشاشات أو تخطيها
 * 5. توجه المستخدم لشاشة تسجيل الدخول عند الانتهاء
 * 
 * الشاشات الثلاث تغطي:
 * - الشاشة الأولى: منصة التعليم الإلكتروني
 * - الشاشة الثانية: نظام حجز المواعيد
 * - الشاشة الثالثة: إدارة المهام والتنظيم
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// استيراد الملفات المطلوبة
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../auth/login_screen.dart';

/*
 * كلاس OnboardingScreen - شاشة التعريف بالتطبيق
 */
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

/*
 * كلاس _OnboardingScreenState - حالة شاشة التعريف
 */
class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  // ===== المتغيرات =====

  /// متحكم PageView للتنقل بين الشاشات
  late PageController _pageController;

  /// متحكم الرسوم المتحركة للصفحة الحالية
  late AnimationController _animationController;

  /// رسم متحرك لتلاشي المحتوى
  late Animation<double> _fadeAnimation;

  /// رسم متحرك لانزلاق المحتوى
  late Animation<Offset> _slideAnimation;

  /// فهرس الصفحة الحالية
  int _currentPage = 0;

  /// إجمالي عدد الصفحات
  final int _totalPages = 3;

  /*
   * قائمة بيانات شاشات التعريف
   * كل عنصر يحتوي على: الأيقونة، العنوان، الوصف، اللون
   */
  final List<OnboardingData> _onboardingData = [
    OnboardingData(
      icon: Icons.school_rounded,
      title: 'منصة التعليم الإلكتروني',
      description:
          'اكتشف آلاف الدورات التعليمية في مختلف المجالات. تعلم من أفضل المدربين واحصل على شهادات معتمدة.',
      color: AppColors.educationColor,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF3B82F6), Color(0xFF1E40AF)],
      ),
    ),
    OnboardingData(
      icon: Icons.calendar_today_rounded,
      title: 'حجز المواعيد بسهولة',
      description:
          'احجز مواعيدك مع مقدمي الخدمات المختلفين بكل سهولة. إدارة ذكية للمواعيد مع تذكيرات تلقائية.',
      color: AppColors.appointmentPrimary,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF10B981), Color(0xFF047857)],
      ),
    ),
    OnboardingData(
      icon: Icons.task_alt_rounded,
      title: 'إدارة المهام والتنظيم',
      description:
          'نظم مهامك اليومية وتتبع تقدمك. أدوات ذكية لزيادة الإنتاجية وتحقيق أهدافك.',
      color: AppColors.taskColor,
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
      ),
    ),
  ];

  /*
   * دالة initState - تستدعى عند إنشاء الشاشة
   */
  @override
  void initState() {
    super.initState();
    _initializeControllers(); // إعداد المتحكمات
    _startInitialAnimation(); // بدء الرسوم المتحركة الأولية
  }

  /*
   * دالة _initializeControllers - إعداد جميع المتحكمات
   */
  void _initializeControllers() {
    // إعداد متحكم الصفحات
    _pageController = PageController();

    // إعداد متحكم الرسوم المتحركة
    _animationController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    // إعداد رسم متحرك للتلاشي
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    // إعداد رسم متحرك للانزلاق
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );
  }

  /*
   * دالة _startInitialAnimation - بدء الرسوم المتحركة الأولية
   */
  void _startInitialAnimation() {
    Future.delayed(const Duration(milliseconds: 100), () {
      _animationController.forward();
    });
  }

  /*
   * دالة _onPageChanged - تستدعى عند تغيير الصفحة
   */
  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });

    // إعادة تشغيل الرسوم المتحركة للصفحة الجديدة
    _animationController.reset();
    _animationController.forward();
  }

  /*
   * دالة _nextPage - الانتقال للصفحة التالية
   */
  void _nextPage() {
    if (_currentPage < _totalPages - 1) {
      _pageController.nextPage(
        duration: AppConstants.animationDurationMedium,
        curve: Curves.easeInOut,
      );
    } else {
      _finishOnboarding(); // الانتهاء من التعريف
    }
  }

  /*
   * دالة _previousPage - الانتقال للصفحة السابقة
   */
  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: AppConstants.animationDurationMedium,
        curve: Curves.easeInOut,
      );
    }
  }

  /*
   * دالة _skipOnboarding - تخطي شاشات التعريف
   */
  void _skipOnboarding() {
    _finishOnboarding();
  }

  /*
   * دالة _finishOnboarding - إنهاء التعريف والانتقال لتسجيل الدخول
   */
  Future<void> _finishOnboarding() async {
    try {
      // حفظ أن المستخدم شاهد شاشات التعريف
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.setOnboardingSeen();

      // الانتقال لشاشة تسجيل الدخول
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              const LoginScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
    } catch (e) {
      // في حالة الخطأ، الانتقال المباشر
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  /*
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الشاشة
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: _onboardingData[_currentPage].gradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // شريط علوي مع زر التخطي
              _buildTopBar(),

              // محتوى الصفحات
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: _onPageChanged,
                  itemCount: _totalPages,
                  itemBuilder: (context, index) {
                    return _buildOnboardingPage(_onboardingData[index]);
                  },
                ),
              ),

              // مؤشر الصفحات وأزرار التنقل
              _buildBottomSection(),
            ],
          ),
        ),
      ),
    );
  }

  /*
   * دالة _buildTopBar - بناء الشريط العلوي
   */
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // زر الرجوع (يظهر فقط إذا لم نكن في الصفحة الأولى)
          if (_currentPage > 0)
            IconButton(
              onPressed: _previousPage,
              icon: const Icon(
                Icons.arrow_back_ios_rounded,
                color: Colors.white,
              ),
            )
          else
            const SizedBox(width: 48), // مساحة فارغة للتوازن
          // عداد الصفحات
          Text(
            '${_currentPage + 1} من $_totalPages',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),

          // زر التخطي
          TextButton(
            onPressed: _skipOnboarding,
            child: Text(
              'تخطي',
              style: AppTextStyles.bodyMedium.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /*
   * دالة _buildOnboardingPage - بناء صفحة تعريف واحدة
   */
  Widget _buildOnboardingPage(OnboardingData data) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingLarge),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // الأيقونة الرئيسية
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.2),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Icon(data.icon, size: 80, color: Colors.white),
                  ),

                  const SizedBox(height: AppConstants.spacingXLarge),

                  // العنوان
                  Text(
                    data.title,
                    style: AppTextStyles.headingLarge.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: AppConstants.spacingLarge),

                  // الوصف
                  Text(
                    data.description,
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: Colors.white.withOpacity(0.9),
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /*
   * دالة _buildBottomSection - بناء القسم السفلي
   */
  Widget _buildBottomSection() {
    return Padding(
      padding: const EdgeInsets.all(AppConstants.spacingLarge),
      child: Column(
        children: [
          // مؤشر الصفحات
          _buildPageIndicator(),

          const SizedBox(height: AppConstants.spacingXLarge),

          // زر التالي/الانتهاء
          SizedBox(
            width: double.infinity,
            height: AppConstants.buttonHeight,
            child: ElevatedButton(
              onPressed: _nextPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: _onboardingData[_currentPage].color,
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _currentPage == _totalPages - 1 ? 'ابدأ الآن' : 'التالي',
                    style: AppTextStyles.buttonLarge.copyWith(
                      color: _onboardingData[_currentPage].color,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingSmall),
                  Icon(
                    _currentPage == _totalPages - 1
                        ? Icons.rocket_launch_rounded
                        : Icons.arrow_forward_ios_rounded,
                    color: _onboardingData[_currentPage].color,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /*
   * دالة _buildPageIndicator - بناء مؤشر الصفحات
   */
  Widget _buildPageIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_totalPages, (index) {
        return AnimatedContainer(
          duration: AppConstants.animationDurationShort,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == index
                ? Colors.white
                : Colors.white.withOpacity(0.4),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

/*
 * كلاس OnboardingData - بيانات صفحة التعريف الواحدة
 */
class OnboardingData {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final LinearGradient gradient;

  const OnboardingData({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.gradient,
  });
}
