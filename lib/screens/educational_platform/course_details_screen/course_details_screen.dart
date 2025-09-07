import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:glassmorphism/glassmorphism.dart';

import '../../../models/course.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../utils/animations.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/rating_stars.dart';
import '../../../widgets/shimmer_loading.dart';
import '../lesson_video_screen/lesson_video_screen.dart';
import '../course_progress_screen/course_progress_screen.dart';
import '../../payment/payment_screen.dart';
import '../../../models/payment_model.dart';

class CourseDetailsScreen extends StatefulWidget {
  final String courseId;

  const CourseDetailsScreen({super.key, required this.courseId});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isEnrolled = false;
  bool _isLoading = true;
  Course? _course;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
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

    _loadCourseDetails();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadCourseDetails() async {
    try {
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      await courseProvider.getCourseById(widget.courseId);
      _course = courseProvider.selectedCourse;

      if (_course != null && authProvider.isAuthenticated) {
        _isEnrolled = courseProvider.isEnrolled(widget.courseId);
      }

      setState(() {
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
            content: Text('خطأ في تحميل تفاصيل الدورة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(body: const ShimmerLoading());
    }

    if (_course == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفاصيل الدورة')),
        body: const Center(
          child: Text(
            'لم يتم العثور على الدورة',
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
                    _buildCourseHeader(),
                    _buildTabBar(),
                    _buildTabBarView(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      stretch: true,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: _course!.imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => const ShimmerLoading(),
              errorWidget: (context, url, error) => Container(
                color: AppColors.grey.withOpacity(0.3),
                child: const Icon(
                  Icons.image_not_supported,
                  size: 50,
                  color: Colors.grey,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.7)],
                ),
              ),
            ),
            if (_course!.previewVideoUrl != null &&
                _course!.previewVideoUrl!.isNotEmpty)
              Positioned(
                bottom: 20,
                right: 20,
                child: GestureDetector(
                  onTap: () => _playPreviewVideo(),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),
                ).animate().scale(delay: 500.ms),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _course!.title,
            style: AppTextStyles.heading1.copyWith(
              color: AppColors.textPrimary,
            ),
          ).animate().fadeIn(delay: 200.ms).slideX(),

          const SizedBox(height: 12),

          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: CachedNetworkImageProvider(
                  _course!.instructorImage,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _course!.instructor,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      _course!.category,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ).animate().fadeIn(delay: 300.ms).slideX(),

          const SizedBox(height: 16),

          Row(
            children: [
              RatingStars(rating: _course!.rating, size: 20),
              const SizedBox(width: 8),
              Text(
                '${_course!.rating}',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                '(${_course!.ratingsCount} تقييم)',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getLevelColor(_course!.level),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _course!.level,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ).animate().fadeIn(delay: 400.ms).slideX(),

          const SizedBox(height: 16),

          Row(
            children: [
              _buildInfoChip(
                icon: Icons.schedule,
                label: '${_course!.duration ~/ 60} ساعة',
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                icon: Icons.video_library,
                label: '${_course!.lessonsCount} درس',
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                icon: Icons.people,
                label: '${_course!.enrolledStudents} طالب',
              ),
            ],
          ).animate().fadeIn(delay: 500.ms).slideX(),
        ],
      ),
    );
  }

  Widget _buildInfoChip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.grey.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
          Tab(text: 'نظرة عامة'),
          Tab(text: 'المحتوى'),
          Tab(text: 'التقييمات'),
          Tab(text: 'المدرب'),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY();
  }

  Widget _buildTabBarView() {
    return Container(
      height: 400,
      margin: const EdgeInsets.all(20),
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildContentTab(),
          _buildReviewsTab(),
          _buildInstructorTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('وصف الدورة', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          Text(
            _course!.description,
            style: AppTextStyles.bodyMedium.copyWith(
              height: 1.6,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          Text('ما ستتعلمه', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          ...(_course!.learningOutcomes.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )),

          const SizedBox(height: 24),

          Text('المتطلبات', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          ...(_course!.prerequisites.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      item,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildContentTab() {
    return ListView.builder(
      itemCount: _course!.lessons.length,
      itemBuilder: (context, index) {
        final lesson = _course!.lessons[index];
        final isCompleted = _isEnrolled; // يمكن تحسين هذا لاحقاً

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey.withOpacity(0.3)),
          ),
          child: ListTile(
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success
                    : lesson.isFree
                    ? AppColors.primary
                    : AppColors.grey.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isCompleted
                    ? Icons.check
                    : lesson.isFree
                    ? Icons.play_arrow
                    : Icons.lock,
                color: Colors.white,
                size: 20,
              ),
            ),
            title: Text(
              lesson.title,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.description,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${lesson.videoDuration ?? 0 ~/ 60} دقيقة',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            trailing: (lesson.isFree || _isEnrolled)
                ? const Icon(
                    Icons.play_circle_outline,
                    color: AppColors.primary,
                  )
                : null,
            onTap: () {
              if (lesson.isFree || _isEnrolled) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        LessonVideoScreen(lesson: lesson, course: _course!),
                  ),
                );
              }
            },
          ),
        ).animate().fadeIn(delay: (100 * index).ms).slideX();
      },
    );
  }

  Widget _buildReviewsTab() {
    return ListView.builder(
      itemCount: 0,
      itemBuilder: (context, index) {
        final review =
            null; // Placeholder since reviews are not available in Course model

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundImage: CachedNetworkImageProvider(
                      review.studentImage,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          review.studentName,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        RatingStars(rating: review.rating.toDouble(), size: 16),
                      ],
                    ),
                  ),
                  Text(
                    _formatDate(review.createdAt),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                review.comment,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: (100 * index).ms).slideX();
      },
    );
  }

  Widget _buildInstructorTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: CachedNetworkImageProvider(
                  _course!.instructorImage,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_course!.instructor, style: AppTextStyles.heading3),
                    Text(
                      _course!.category,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // يمكن إضافة المزيد من تفاصيل المدرب هنا
          Text('نبذة عن المدرب', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          Text(
            'مدرب خبير في مجال ${_course!.category} مع سنوات من الخبرة في التدريس والتطوير.',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return _isEnrolled
        ? ElevatedButton(
            onPressed: () {
              // عرض الفيديوهات بعد التحقق من الدفع
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => LessonVideoScreen(
                    lesson: _course!.lessons.first,
                    course: _course!,
                  ),
                ),
              );
            },
            child: const Text('عرض الفيديوهات'),
          )
        : ElevatedButton(
            onPressed: () {
              // الانتقال إلى شاشة الدفع
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentScreen(
                    paymentType: PaymentType.course,
                    referenceId: widget.courseId,
                    amount: _course!.price,
                    description: _course!.title,
                  ),
                ),
              );
            },
            child: const Text('اشترك الآن'),
          );
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'مبتدئ':
        return AppColors.success;
      case 'متوسط':
        return AppColors.warning;
      case 'متقدم':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else {
      return 'منذ ${difference.inMinutes} دقيقة';
    }
  }

  void _playPreviewVideo() {
    if (_course!.previewVideoUrl != null &&
        _course!.previewVideoUrl!.isNotEmpty) {
      // يمكن فتح مشغل الفيديو هنا
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('سيتم تشغيل الفيديو التعريفي')),
      );
    }
  }

  void _handleEnrollment() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (!authProvider.isAuthenticated) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('يجب تسجيل الدخول أولاً')));
      return;
    }

    if (_isEnrolled) {
      // الانتقال إلى صفحة التقدم
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => CourseProgressScreen(course: _course!),
        ),
      );
    } else if (_course!.price > 0) {
      // الانتقال إلى صفحة الدفع
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PaymentScreen(
            paymentType: PaymentType.courseEnrollment,
            referenceId: _course!.id,
            amount: _course!.price,
            description: _course!.title,
          ),
        ),
      );
    } else {
      // التسجيل المجاني
      try {
        final courseProvider = Provider.of<CourseProvider>(
          context,
          listen: false,
        );
        await courseProvider.enrollInCourse(widget.courseId);

        setState(() {
          _isEnrolled = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم التسجيل في الدورة بنجاح!'),
            backgroundColor: AppColors.success,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في التسجيل: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
