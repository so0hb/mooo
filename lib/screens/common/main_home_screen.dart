/*
 * ملف main_home_screen.dart - الشاشة الرئيسية للتطبيق
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تعرض لوحة تحكم شاملة لجميع أقسام التطبيق
 * 2. تحتوي على شريط تنقل سفلي للوصول السريع للأقسام الرئيسية
 * 3. تعرض إحصائيات سريعة للمستخدم (الدورات، المواعيد، المهام)
 * 4. تحتوي على بطاقات تفاعلية للوصول لكل قسم
 * 5. تعرض الإشعارات والتحديثات الحديثة
 * 6. تحتوي على شريط بحث عام
 * 7. تدعم التخصيص حسب تفضيلات المستخدم
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// استيراد الملفات المطلوبة
import '../../providers/auth_provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/task_provider.dart';
import '../../services/user_service.dart'; // إضافة خدمة المستخدم
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import 'profile_screen.dart';
import '../shared/notifications_screen/notifications_screen.dart';
import '../educational_platform/educational_home_screen.dart';
import '../appointment_booking/appointment_home_screen.dart';
import '../task_management/task_home_screen.dart';

/*
 * كلاس MainHomeScreen - الشاشة الرئيسية
 */
class MainHomeScreen extends StatefulWidget {
  const MainHomeScreen({super.key});

  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

/*
 * كلاس _MainHomeScreenState - حالة الشاشة الرئيسية
 */
class _MainHomeScreenState extends State<MainHomeScreen>
    with TickerProviderStateMixin {
  // ===== المتغيرات =====

  /// فهرس التبويب المحدد حالياً
  int _selectedIndex = 0;

  /// متحكم الرسوم المتحركة للبطاقات
  late AnimationController _cardsAnimationController;

  /// متحكم رسوم الإحصائيات
  late AnimationController _statsController;

  /// رسم متحرك لانزلاق البطاقات
  late Animation<Offset> _cardsSlideAnimation;

  /// رسم متحرك لتلاشي الإحصائيات
  late Animation<double> _statsFadeAnimation;

  /// متحكم البحث
  final _searchController = TextEditingController();

  /// حالة عرض البحث
  bool _isSearchVisible = false;

  /*
   * قائمة الشاشات الرئيسية للتنقل السفلي
   */
  final List<Widget> _screens = [
    const _HomeTab(), // التبويب الرئيسي
    const EducationalHomeScreen(), // قسم التعليم
    const AppointmentHomeScreen(), // قسم المواعيد
    const TaskHomeScreen(), // قسم المهام
  ];

  /*
   * دالة initState - تستدعى عند إنشاء الشاشة
   */
  @override
  void initState() {
    super.initState();
    _initializeAnimations(); // إعداد الرسوم المتحركة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialData(); // تحميل البيانات الأولية
    });
    _startAnimations(); // بدء الرسوم المتحركة
  }

  /*
   * دالة _initializeAnimations - إعداد جميع الرسوم المتحركة
   */
  void _initializeAnimations() {
    // متحكم رسوم البطاقات
    _cardsAnimationController = AnimationController(
      duration: AppConstants.animationDurationLong,
      vsync: this,
    );

    // متحكم رسوم الإحصائيات
    _statsController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    // رسم متحرك لانزلاق البطاقات
    _cardsSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _cardsAnimationController,
            curve: Curves.easeOutBack,
          ),
        );

    // رسم متحرك لتلاشي الإحصائيات
    _statsFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _statsController, curve: Curves.easeIn));
  }

  /*
   * دالة _loadInitialData - تحميل البيانات الأولية
   */
  Future<void> _loadInitialData() async {
    // استخدام خدمة المستخدم لتنسيق تحميل البيانات
    UserService.notifyProvidersOfUserChange(context);
  }

  /*
   * دالة _startAnimations - بدء الرسوم المتحركة
   */
  void _startAnimations() {
    // بدء رسوم البطاقات
    _cardsAnimationController.forward();

    // بدء رسوم الإحصائيات بعد تأخير
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _statsController.forward();
      }
    });
  }

  /*
   * دالة _onTabSelected - تستدعى عند اختيار تبويب
   */
  void _onTabSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  /*
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _searchController.dispose();
    _cardsAnimationController.dispose();
    _statsController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الشاشة
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _screens),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  /*
   * دالة _buildBottomNavigationBar - بناء شريط التنقل السفلي
   */
  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onTabSelected,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primaryColor,
        unselectedItemColor: AppColors.textSecondary,
        selectedLabelStyle: AppTextStyles.bodySmall.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.bodySmall,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            activeIcon: Icon(Icons.home),
            label: 'الرئيسية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            activeIcon: Icon(Icons.school),
            label: 'التعليم',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_today_outlined),
            activeIcon: Icon(Icons.calendar_today),
            label: 'المواعيد',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.task_alt_outlined),
            activeIcon: Icon(Icons.task_alt),
            label: 'المهام',
          ),
        ],
      ),
    );
  }
}

/*
 * كلاس _HomeTab - تبويب الشاشة الرئيسية
 */
class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

/*
 * كلاس _HomeTabState - حالة تبويب الشاشة الرئيسية
 */
class _HomeTabState extends State<_HomeTab> with TickerProviderStateMixin {
  // ===== المتغيرات =====

  /// متحكم الرسوم المتحركة للرأس
  late AnimationController _headerController;

  /// متحكم رسوم البطاقات
  late AnimationController _cardsController;

  /// رسم متحرك لانزلاق الرأس
  late Animation<Offset> _headerSlideAnimation;

  /// رسم متحرك لتلاشي البطاقات
  late Animation<double> _cardsFadeAnimation;

  /*
   * دالة initState - تستدعى عند إنشاء التبويب
   */
  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _startAnimations();
  }

  /*
   * دالة _initializeAnimations - إعداد الرسوم المتحركة
   */
  void _initializeAnimations() {
    _headerController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    _cardsController = AnimationController(
      duration: AppConstants.animationDurationLong,
      vsync: this,
    );

    _headerSlideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _headerController, curve: Curves.easeOutBack),
        );

    _cardsFadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _cardsController, curve: Curves.easeOut));
  }

  /*
   * دالة _startAnimations - بدء الرسوم المتحركة
   */
  void _startAnimations() {
    _headerController.forward();

    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) {
        _cardsController.forward();
      }
    });
  }

  /*
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _headerController.dispose();
    _cardsController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة التبويب
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // رأس الشاشة
                AnimatedBuilder(
                  animation: _headerController,
                  builder: (context, child) {
                    return SlideTransition(
                      position: _headerSlideAnimation,
                      child: _buildHeader(),
                    );
                  },
                ),

                const SizedBox(height: AppConstants.spacingXLarge),

                // الإحصائيات السريعة
                AnimatedBuilder(
                  animation: _cardsController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _cardsFadeAnimation,
                      child: _buildQuickStats(),
                    );
                  },
                ),

                const SizedBox(height: AppConstants.spacingXLarge),

                // البطاقات الرئيسية
                AnimatedBuilder(
                  animation: _cardsController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _cardsFadeAnimation,
                      child: _buildMainCards(),
                    );
                  },
                ),

                const SizedBox(height: AppConstants.spacingXLarge),

                // النشاطات الحديثة
                AnimatedBuilder(
                  animation: _cardsController,
                  builder: (context, child) {
                    return FadeTransition(
                      opacity: _cardsFadeAnimation,
                      child: _buildRecentActivities(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /*
   * دالة _buildHeader - بناء رأس الشاشة
   */
  Widget _buildHeader() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.currentUser;
        final userName = user?.displayName ?? 'المستخدم';

        return Row(
          children: [
            // صورة المستخدم
            CircleAvatar(
              radius: 25,
              backgroundColor: AppColors.primaryColor,
              backgroundImage: user?.photoURL != null
                  ? NetworkImage(user!.photoURL!)
                  : null,
              child: user?.photoURL == null
                  ? Text(
                      userName.isNotEmpty ? userName[0] : 'م',
                      style: AppTextStyles.headlineSmall.copyWith(
                        color: Colors.white,
                      ),
                    )
                  : null,
            ),

            const SizedBox(width: AppConstants.spacingMedium),

            // تحية المستخدم
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    userName,
                    style: AppTextStyles.headlineSmall.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            // أزرار الإجراءات
            Row(
              children: [
                // زر الإشعارات
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  },
                  icon: Stack(
                    children: [
                      const Icon(
                        Icons.notifications_outlined,
                        color: AppColors.textSecondary,
                      ),
                      // نقطة الإشعارات الجديدة
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppColors.error,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // زر الملف الشخصي
                IconButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.person_outline,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  /*
   * دالة _buildQuickStats - بناء الإحصائيات السريعة
   */
  Widget _buildQuickStats() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'نظرة سريعة',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        Row(
          children: [
            // إحصائية الدورات
            Expanded(
              child: _buildStatCard(
                title: 'دوراتي',
                value: '12',
                icon: Icons.school,
                color: AppColors.educationColor,
                onTap: () {
                  Navigator.pushNamed(context, '/courses');
                },
              ),
            ),

            const SizedBox(width: AppConstants.spacingMedium),

            // إحصائية المواعيد
            Expanded(
              child: _buildStatCard(
                title: 'المواعيد',
                value: '3',
                icon: Icons.calendar_today,
                color: AppColors.appointmentPrimary,
                onTap: () {
                  Navigator.pushNamed(context, '/appointments');
                },
              ),
            ),

            const SizedBox(width: AppConstants.spacingMedium),

            // إحصائية المهام
            Expanded(
              child: _buildStatCard(
                title: 'المهام',
                value: '8',
                icon: Icons.task_alt,
                color: AppColors.taskColor,
                onTap: () {
                  Navigator.pushNamed(context, '/tasks');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  /*
   * دالة _buildStatCard - بناء بطاقة إحصائية
   */
  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingMedium),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: AppConstants.iconSizeLarge),
            const SizedBox(height: AppConstants.spacingSmall),
            Text(
              value,
              style: AppTextStyles.headlineSmall.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /*
   * دالة _buildMainCards - بناء البطاقات الرئيسية
   */
  Widget _buildMainCards() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الأقسام الرئيسية',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        // بطاقة منصة التعليم
        CustomCard(
          gradient: LinearGradient(
            colors: [
              AppColors.educationColor,
              AppColors.educationColor.withOpacity(0.8),
            ],
          ),
          child: ListTile(
            leading: const Icon(
              Icons.school,
              color: Colors.white,
              size: AppConstants.iconSizeLarge,
            ),
            title: Text(
              'منصة التعليم الإلكتروني',
              style: AppTextStyles.heading3.copyWith(color: Colors.white),
            ),
            subtitle: Text(
              'اكتشف آلاف الدورات التعليمية',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const EducationalHomeScreen(),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        // بطاقة حجز المواعيد
        CustomCard(
          gradient: LinearGradient(
            colors: [
              AppColors.appointmentColor,
              AppColors.appointmentColor.withOpacity(0.8),
            ],
          ),
          child: ListTile(
            leading: const Icon(
              Icons.calendar_today,
              color: Colors.white,
              size: AppConstants.iconSizeLarge,
            ),
            title: Text(
              'حجز المواعيد',
              style: AppTextStyles.heading3.copyWith(color: Colors.white),
            ),
            subtitle: Text(
              'احجز مواعيدك مع مقدمي الخدمات',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AppointmentHomeScreen(),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        // بطاقة إدارة المهام
        CustomCard(
          gradient: LinearGradient(
            colors: [AppColors.taskColor, AppColors.taskColor.withOpacity(0.8)],
          ),
          child: ListTile(
            leading: const Icon(
              Icons.task_alt,
              color: Colors.white,
              size: AppConstants.iconSizeLarge,
            ),
            title: Text(
              'إدارة المهام',
              style: AppTextStyles.heading3.copyWith(color: Colors.white),
            ),
            subtitle: Text(
              'نظم مهامك وتتبع تقدمك',
              style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            ),
            trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const TaskHomeScreen()),
              );
            },
          ),
        ),
      ],
    );
  }

  /*
   * دالة _buildRecentActivities - بناء النشاطات الحديثة
   */
  Widget _buildRecentActivities() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'النشاطات الحديثة',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        // قائمة النشاطات
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 3,
          separatorBuilder: (context, index) =>
              const SizedBox(height: AppConstants.spacingSmall),
          itemBuilder: (context, index) {
            return _buildActivityItem(
              title: 'أكملت درس "مقدمة في البرمجة"',
              subtitle: 'منذ ساعتين',
              icon: Icons.check_circle,
              color: AppColors.success,
            );
          },
        ),
      ],
    );
  }

  /*
   * دالة _buildActivityItem - بناء عنصر نشاط
   */
  Widget _buildActivityItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowLight,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingSmall),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: AppConstants.iconSizeSmall),
          ),

          const SizedBox(width: AppConstants.spacingMedium),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /*
   * دالة _getGreeting - الحصول على تحية مناسبة حسب الوقت
   */
  String _getGreeting() {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'صباح الخير';
    } else if (hour < 17) {
      return 'مساء الخير';
    } else {
      return 'مساء الخير';
    }
  }
}
