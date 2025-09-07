import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../models/course.dart';
import '../../../providers/course_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/rating_stars.dart';
import '../../../widgets/shimmer_loading.dart';
import '../course_details_screen/course_details_screen.dart';

class InstructorProfileScreen extends StatefulWidget {
  final String instructorId;
  final String? instructorName;

  const InstructorProfileScreen({
    super.key,
    required this.instructorId,
    this.instructorName,
  });

  @override
  State<InstructorProfileScreen> createState() =>
      _InstructorProfileScreenState();
}

class _InstructorProfileScreenState extends State<InstructorProfileScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = true;
  bool _isFollowing = false;
  Map<String, dynamic>? _instructorData;
  List<Course> _instructorCourses = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
        );

    _loadInstructorData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadInstructorData() async {
    try {
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );

      // تحميل جميع الدورات
      await courseProvider.loadAllCourses();

      // الحصول على دورات المدرب
      final courses = courseProvider.allCourses
          .where((course) => course.instructorId == widget.instructorId)
          .toList();

      // الحصول على بيانات المدرب من أول دورة
      Map<String, dynamic>? instructorData;
      if (courses.isNotEmpty) {
        final firstCourse = courses.first;
        instructorData = {
          'id': firstCourse.instructorId,
          'name': firstCourse.instructor,
          'profileImage': firstCourse.instructorImage,
          'bio': firstCourse.instructorBio,
        };
      }

      setState(() {
        _instructorData = instructorData;
        _instructorCourses = courses;
        _isLoading = false;
      });

      _animationController.forward();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل بيانات المدرب: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.instructorName ?? 'ملف المدرب')),
        body: const ShimmerLoading(),
      );
    }

    if (_instructorData == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('ملف المدرب')),
        body: const Center(
          child: Text(
            'لم يتم العثور على بيانات المدرب',
            style: TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: Column(
                  children: [
                    _buildInstructorHeader(),
                    _buildStatsSection(),
                    _buildTabBar(),
                    _buildTabBarView(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // خلفية زخرفية
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withOpacity(0.1),
                        Colors.transparent,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // صورة المدرب
              Positioned(
                bottom: 20,
                left: 20,
                child: Hero(
                  tag: 'instructor_${widget.instructorId}',
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: CachedNetworkImageProvider(
                      _instructorData!['profileImage'] ?? '',
                    ),
                  ),
                ),
              ),

              // زر المتابعة
              Positioned(
                bottom: 20,
                right: 20,
                child: CustomButton(
                  text: _isFollowing ? 'إلغاء المتابعة' : 'متابعة',
                  onPressed: _toggleFollow,
                  backgroundColor: _isFollowing
                      ? Colors.transparent
                      : Colors.white,
                  textColor: _isFollowing ? Colors.white : AppColors.primary,
                  borderColor: _isFollowing ? Colors.white : null,
                  borderWidth: _isFollowing ? 1.0 : null,
                ),
              ).animate().scale(delay: 500.ms),
            ],
          ),
        ),
      ),
      title: Text(
        _instructorData!['name'] ?? 'المدرب',
        style: AppTextStyles.appBarTitle,
      ),
    );
  }

  Widget _buildInstructorHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _instructorData!['name'] ?? 'المدرب',
            style: AppTextStyles.heading1.copyWith(
              color: AppColors.textPrimary,
            ),
          ).animate().fadeIn(delay: 200.ms).slideX(),

          const SizedBox(height: 8),

          Text(
            _instructorData!['title'] ?? 'مدرب معتمد',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ).animate().fadeIn(delay: 300.ms).slideX(),

          const SizedBox(height: 16),

          Row(
            children: [
              RatingStars(
                rating: (_instructorData!['rating'] ?? 0.0).toDouble(),
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                '${_instructorData!['rating'] ?? 0.0}',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(${_instructorData!['reviewsCount'] ?? 0} تقييم)',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ).animate().fadeIn(delay: 400.ms).slideX(),

          const SizedBox(height: 16),

          if (_instructorData!['bio'] != null) ...[
            Text(
              _instructorData!['bio'],
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ).animate().fadeIn(delay: 500.ms).slideX(),
            const SizedBox(height: 16),
          ],

          // المهارات والتخصصات
          if (_instructorData!['specializations'] != null) ...[
            Text('التخصصات', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (_instructorData!['specializations'] as List<dynamic>)
                  .map(
                    (specialization) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        specialization.toString(),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ).animate().fadeIn(delay: 600.ms).slideX(),
          ],
        ],
      ),
    );
  }

  Widget _buildStatsSection() {
    final stats = _instructorData!['stats'] as Map<String, dynamic>? ?? {};

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            'الدورات',
            '${stats['coursesCreated'] ?? _instructorCourses.length}',
            Icons.school,
            AppColors.primary,
          ),
          _buildStatItem(
            'الطلاب',
            '${stats['totalStudents'] ?? 0}',
            Icons.people,
            AppColors.success,
          ),
          _buildStatItem(
            'التقييم',
            '${stats['averageRating'] ?? 0.0}',
            Icons.star,
            AppColors.warning,
          ),
          _buildStatItem(
            'المتابعون',
            '${stats['followers'] ?? 0}',
            Icons.favorite,
            AppColors.error,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 700.ms).slideY();
  }

  Widget _buildStatItem(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(value, style: AppTextStyles.heading3.copyWith(color: color)),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TabBar(
        controller: _tabController,
        indicator: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(25),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textSecondary,
        labelStyle: AppTextStyles.bodySmall.copyWith(
          fontWeight: FontWeight.w600,
        ),
        tabs: const [
          Tab(text: 'الدورات'),
          Tab(text: 'الخبرة'),
          Tab(text: 'الإحصائيات'),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).slideY();
  }

  Widget _buildTabBarView() {
    return Container(
      height: 400,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildCoursesTab(),
          _buildExperienceTab(),
          _buildStatisticsTab(),
        ],
      ),
    );
  }

  Widget _buildCoursesTab() {
    if (_instructorCourses.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.school_outlined,
              size: 64,
              color: AppColors.textSecondary,
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد دورات متاحة',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _instructorCourses.length,
      itemBuilder: (context, index) {
        final course = _instructorCourses[index];

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey.withOpacity(0.3)),
          ),
          child: ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: course.imageUrl,
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                placeholder: (context, url) => const ShimmerLoading(),
                errorWidget: (context, url, error) => Container(
                  width: 60,
                  height: 60,
                  color: AppColors.grey.withValues(alpha: 0.3),
                  child: const Icon(Icons.image_not_supported),
                ),
              ),
            ),
            title: Text(
              course.title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    RatingStars(rating: course.rating, size: 14),
                    const SizedBox(width: 4),
                    Text('${course.rating}', style: AppTextStyles.bodySmall),
                    const SizedBox(width: 8),
                    Text(
                      '${course.enrolledStudents} طالب',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                if (course.price > 0)
                  Text(
                    '${course.price.toStringAsFixed(0)} ${course.currency}',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                else
                  Text(
                    'مجاني',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppColors.textSecondary,
            ),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CourseDetailsScreen(courseId: course.id),
              ),
            ),
          ),
        ).animate().fadeIn(delay: (100 * index).ms).slideX();
      },
    );
  }

  Widget _buildExperienceTab() {
    final education = _instructorData!['education'] as List<dynamic>? ?? [];
    final experience = _instructorData!['experience'] as List<dynamic>? ?? [];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (education.isNotEmpty) ...[
            Text('التعليم', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            ...education.map(
              (edu) => _buildExperienceItem(
                title: edu['degree'] ?? '',
                subtitle: edu['university'] ?? '',
                year: edu['year']?.toString() ?? '',
                icon: Icons.school,
              ),
            ),
            const SizedBox(height: 24),
          ],

          if (experience.isNotEmpty) ...[
            Text('الخبرة العملية', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            ...experience.map(
              (exp) => _buildExperienceItem(
                title: exp['position'] ?? '',
                subtitle: exp['company'] ?? '',
                year: exp['duration']?.toString() ?? '',
                icon: Icons.work,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExperienceItem({
    required String title,
    required String subtitle,
    required String year,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            year,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsTab() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // رسم بياني للتقييمات
          Container(
            height: 200,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'توزيع التقييمات',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: 100,
                      barTouchData: BarTouchData(enabled: false),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                '${value.toInt()}★',
                                style: AppTextStyles.bodySmall,
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: [
                        BarChartGroupData(
                          x: 1,
                          barRods: [
                            BarChartRodData(toY: 5, color: AppColors.error),
                          ],
                        ),
                        BarChartGroupData(
                          x: 2,
                          barRods: [
                            BarChartRodData(toY: 10, color: AppColors.warning),
                          ],
                        ),
                        BarChartGroupData(
                          x: 3,
                          barRods: [
                            BarChartRodData(toY: 20, color: AppColors.info),
                          ],
                        ),
                        BarChartGroupData(
                          x: 4,
                          barRods: [
                            BarChartRodData(toY: 35, color: AppColors.success),
                          ],
                        ),
                        BarChartGroupData(
                          x: 5,
                          barRods: [
                            BarChartRodData(toY: 80, color: AppColors.primary),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // إحصائيات إضافية
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'إجمالي ساعات التدريس',
                  '${(_instructorData!['stats']?['totalTeachingHours'] ?? 0)} ساعة',
                  Icons.access_time,
                  AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'معدل الإكمال',
                  '${(_instructorData!['stats']?['completionRate'] ?? 0)}%',
                  Icons.trending_up,
                  AppColors.success,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.heading3.copyWith(color: color)),
          Text(
            title,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _toggleFollow() {
    setState(() {
      _isFollowing = !_isFollowing;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFollowing ? 'تم متابعة المدرب بنجاح' : 'تم إلغاء متابعة المدرب',
        ),
        backgroundColor: _isFollowing ? AppColors.success : AppColors.warning,
      ),
    );
  }
}
