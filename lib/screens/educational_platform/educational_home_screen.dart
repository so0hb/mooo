/*
 * ملف educational_home_screen.dart - الشاشة الرئيسية لقسم التعليم
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تعرض الدورات المميزة والشائعة
 * 2. تحتوي على شريط بحث للدورات
 * 3. تعرض التصنيفات المختلفة
 * 4. تظهر تقدم المستخدم في الدورات المسجل بها
 * 5. تحتوي على روابط سريعة للأقسام المختلفة
 */

import 'package:flutter/material.dart';
import 'package:moooo/screens/educational_platform/my_courses_screen/my_courses_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/course_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

class EducationalHomeScreen extends StatefulWidget {
  const EducationalHomeScreen({super.key});

  @override
  State<EducationalHomeScreen> createState() => _EducationalHomeScreenState();
}

class _EducationalHomeScreenState extends State<EducationalHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  void _loadData() {
    final courseProvider = Provider.of<CourseProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    courseProvider.setCurrentUserId(authProvider.userId);
    courseProvider.loadAllCourses();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('منصة التعليم الإلكتروني'),
        backgroundColor: AppColors.educationColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSearchSection(),
                    const SizedBox(height: AppConstants.spacingXLarge),
                    _buildCategoriesSection(),
                    const SizedBox(height: AppConstants.spacingXLarge),
                    _buildFeaturedCoursesSection(),
                    const SizedBox(height: AppConstants.spacingXLarge),
                    _buildMyCoursesSection(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSearchSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ابحث عن دورتك المثالية',
          style: AppTextStyles.headlineMedium.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.spacingMedium),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'ابحث في الدورات...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: IconButton(
              icon: const Icon(Icons.filter_list),
              onPressed: () {
                // فتح شاشة التصفية
              },
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            ),
            filled: true,
            fillColor: Colors.white,
          ),
          onSubmitted: (query) {
            final courseProvider = Provider.of<CourseProvider>(
              context,
              listen: false,
            );
            courseProvider.setSearchQuery(query);
            // الانتقال لشاشة النتائج
          },
        ),
      ],
    );
  }

  Widget _buildCategoriesSection() {
    final categories = [
      {'name': 'البرمجة', 'icon': Icons.code, 'color': AppColors.primaryColor},
      {
        'name': 'التصميم',
        'icon': Icons.design_services,
        'color': AppColors.secondaryColor,
      },
      {
        'name': 'التسويق',
        'icon': Icons.campaign,
        'color': AppColors.accentColor,
      },
      {
        'name': 'الأعمال',
        'icon': Icons.business,
        'color': AppColors.educationColor,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'التصنيفات الشائعة',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.spacingMedium),
        SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return Container(
                width: 120,
                margin: const EdgeInsets.only(
                  right: AppConstants.spacingMedium,
                ),
                child: CustomCard(
                  gradient: LinearGradient(
                    colors: [
                      category['color'] as Color,
                      (category['color'] as Color).withOpacity(0.8),
                    ],
                  ),
                  onTap: () {
                    final courseProvider = Provider.of<CourseProvider>(
                      context,
                      listen: false,
                    );
                    courseProvider.setSelectedCategory(
                      category['name'] as String,
                    );
                    Navigator.pushNamed(context, '/courses');
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        category['icon'] as IconData,
                        color: Colors.white,
                        size: AppConstants.iconSizeLarge,
                      ),
                      const SizedBox(height: AppConstants.spacingSmall),
                      Text(
                        category['name'] as String,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedCoursesSection() {
    return Consumer<CourseProvider>(
      builder: (context, courseProvider, child) {
        final featuredCourses = courseProvider.allCourses
            .where((course) => course.isFeatured)
            .take(5)
            .toList();

        if (featuredCourses.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الدورات المميزة',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/courses');
                  },
                  child: const Text('عرض الكل'),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMedium),
            SizedBox(
              height: 280,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: featuredCourses.length,
                itemBuilder: (context, index) {
                  final course = featuredCourses[index];
                  return Container(
                    width: 250,
                    margin: const EdgeInsets.only(
                      right: AppConstants.spacingMedium,
                    ),
                    child: CustomCard(
                      onTap: () {
                        courseProvider.selectCourse(course);
                        Navigator.pushNamed(context, '/course-details');
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              AppConstants.radiusSmall,
                            ),
                            child: Image.network(
                              course.imageUrl,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 120,
                                  color: AppColors.grey300,
                                  child: const Icon(Icons.image_not_supported),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingMedium),
                          Text(
                            course.title,
                            style: AppTextStyles.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppConstants.spacingSmall),
                          Text(
                            course.instructor,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingSmall),
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: AppColors.warning,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                course.formattedRating,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: AppConstants.spacingSmall),
                              Text(
                                '(${course.ratingsCount})',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                course.isFree
                                    ? 'مجاني'
                                    : '${course.effectivePrice} ر.س',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: course.isFree
                                      ? AppColors.success
                                      : AppColors.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (!course.isFree && course.isDiscountValid)
                                Text(
                                  '${course.price} ر.س',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMyCoursesSection() {
    return Consumer<CourseProvider>(
      builder: (context, courseProvider, child) {
        final userCourses = courseProvider.userCourses.take(3).toList();

        if (userCourses.isEmpty) {
          return CustomCard(
            child: Column(
              children: [
                Icon(
                  Icons.school_outlined,
                  size: 64,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: AppConstants.spacingMedium),
                Text(
                  'لم تسجل في أي دورة بعد',
                  style: AppTextStyles.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingSmall),
                Text(
                  'ابدأ رحلتك التعليمية الآن',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLarge),
                CustomButton(
                  text: 'استكشف الدورات',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MyCoursesScreen(),
                      ),
                    );
                  },
                  gradient: AppGradients.educationGradient,
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'دوراتي',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/courses');
                  },
                  child: const Text('عرض الكل'),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMedium),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: userCourses.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(height: AppConstants.spacingMedium),
              itemBuilder: (context, index) {
                final course = userCourses[index];
                return CustomCard(
                  onTap: () {
                    courseProvider.selectCourse(course);
                    Navigator.pushNamed(context, '/course-details');
                  },
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSmall,
                        ),
                        child: Image.network(
                          course.imageUrl,
                          width: 80,
                          height: 60,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 80,
                              height: 60,
                              color: AppColors.grey300,
                              child: const Icon(Icons.image_not_supported),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingMedium),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              course.title,
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: AppConstants.spacingXSmall),
                            Text(
                              course.instructor,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: AppConstants.spacingSmall),
                            FutureBuilder<double>(
                              future: courseProvider.getCourseProgress(
                                course.id,
                              ),
                              builder: (context, snapshot) {
                                final progress = snapshot.data ?? 0.0;
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'التقدم: ${(progress * 100).toInt()}%',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor: AppColors.grey300,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.educationColor,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: AppColors.textSecondary,
                        size: 16,
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}
