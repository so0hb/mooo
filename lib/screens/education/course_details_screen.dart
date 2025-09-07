/*
 * شاشة تفاصيل الدورة - تصميم عصري 2025
 * 
 * تحتوي على:
 * - معلومات الدورة التفصيلية
 * - قائمة الدروس والمحتوى
 * - تقييمات الطلاب
 * - معلومات المدرب
 * - زر التسجيل والدفع
 */

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:video_player/video_player.dart';
import '../../models/course_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/animations.dart';
import '../../utils/glass_morphism.dart';
import '../../utils/neumorphism.dart';

class CourseDetailsScreen extends StatefulWidget {
  final Course course;

  const CourseDetailsScreen({super.key, required this.course});

  @override
  State<CourseDetailsScreen> createState() => _CourseDetailsScreenState();
}

class _CourseDetailsScreenState extends State<CourseDetailsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late TabController _tabController;
  VideoPlayerController? _videoController;

  int _selectedTabIndex = 0;
  bool _isVideoPlaying = false;
  bool _isEnrolled = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );
    _tabController = TabController(length: 4, vsync: this);
    _animationController.forward();

    // تهيئة مشغل الفيديو
    if (widget.course.previewVideoUrl.isNotEmpty) {
      _initializeVideoPlayer();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _tabController.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  void _initializeVideoPlayer() {
    _videoController =
        VideoPlayerController.network(widget.course.previewVideoUrl)
          ..initialize().then((_) {
            setState(() {});
          });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Column(
                children: [
                  _buildVideoPreview(),
                  _buildCourseInfo(),
                  _buildTabBar(),
                  _buildTabContent(),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(widget.course.imageUrl),
              fit: BoxFit.cover,
            ),
          ),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.7),
                ],
              ),
            ),
          ),
        ),
      ),
      leading: GlassMorphism.button(
        onPressed: () => Navigator.pop(context),
        width: 40,
        height: 40,
        color: Colors.black.withOpacity(0.3),
        child: Icon(PhosphorIcons.arrowRight(), color: Colors.white, size: 20),
      ).animate().scale(duration: AppAnimations.fast, curve: Curves.elasticOut),
      actions: [
        GlassMorphism.button(
          onPressed: () {
            // إضافة إلى المفضلة
          },
          width: 40,
          height: 40,
          color: Colors.black.withOpacity(0.3),
          child: Icon(PhosphorIcons.heart(), color: Colors.white, size: 20),
        ).animate().scale(
          duration: AppAnimations.fast,
          delay: const Duration(milliseconds: 100),
          curve: Curves.elasticOut,
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildVideoPreview() {
    return Container(
      height: 220,
      margin: const EdgeInsets.all(20),
      child: GlassMorphism.card(
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // خلفية الفيديو
              Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: NetworkImage(widget.course.imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              ),

              // مشغل الفيديو
              if (_videoController != null &&
                  _videoController!.value.isInitialized)
                SizedBox.expand(child: VideoPlayer(_videoController!)),

              // طبقة تحكم
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                  ),
                ),
              ),

              // زر التشغيل
              Center(
                child: GlassMorphism.button(
                  onPressed: _toggleVideoPlayback,
                  width: 80,
                  height: 80,
                  color: Colors.black.withOpacity(0.5),
                  child: Icon(
                    _isVideoPlaying
                        ? PhosphorIcons.pause(PhosphorIconsStyle.fill)
                        : PhosphorIcons.play(PhosphorIconsStyle.fill),
                    color: Colors.white,
                    size: 32,
                  ),
                ),
              ).animate().scale(
                duration: AppAnimations.medium,
                curve: Curves.elasticOut,
              ),

              // شارة المعاينة
              Positioned(
                top: 16,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Text(
                    'معاينة مجانية',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppTextStyles.arabicFont,
                    ),
                  ),
                ),
              ).animate().slideX(
                duration: AppAnimations.medium,
                delay: const Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCourseInfo() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassMorphism.card(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // عنوان الدورة
            Text(
              widget.course.title,
              style: AppTextStyles.displaySmall.copyWith(
                fontFamily: AppTextStyles.arabicFont,
                fontWeight: FontWeight.w700,
              ),
            ).animate().fadeIn(
              duration: AppAnimations.medium,
              delay: const Duration(milliseconds: 100),
            ),

            const SizedBox(height: 12),

            // وصف مختصر
            Text(
              widget.course.description,
              style: AppTextStyles.bodyLarge.copyWith(
                fontFamily: AppTextStyles.arabicFont,
                color: AppColors.textSecondary,
              ),
            ).animate().fadeIn(
              duration: AppAnimations.medium,
              delay: const Duration(milliseconds: 200),
            ),

            const SizedBox(height: 20),

            // معلومات سريعة
            Row(
              children: [
                _buildInfoChip(
                  icon: PhosphorIcons.clock(),
                  text: widget.course.formattedDuration,
                  color: AppColors.educationPrimary,
                ),
                const SizedBox(width: 12),
                _buildInfoChip(
                  icon: PhosphorIcons.users(),
                  text: '${widget.course.studentsCount} طالب',
                  color: AppColors.appointmentPrimary,
                ),
                const SizedBox(width: 12),
                _buildInfoChip(
                  icon: PhosphorIcons.star(PhosphorIconsStyle.fill),
                  text: widget.course.rating.toStringAsFixed(1),
                  color: AppColors.warning,
                ),
              ],
            ).animate().slideY(
              duration: AppAnimations.medium,
              delay: const Duration(milliseconds: 300),
            ),

            const SizedBox(height: 20),

            // معلومات المدرب
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: NetworkImage(widget.course.instructorImage),
                      fit: BoxFit.cover,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryColor.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'المدرب',
                        style: AppTextStyles.bodySmall.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                      Text(
                        widget.course.instructorName,
                        style: AppTextStyles.titleMedium.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                GlassMorphism.button(
                  onPressed: () {
                    // عرض ملف المدرب
                  },
                  width: 36,
                  height: 36,
                  color: AppColors.primaryColor.withOpacity(0.1),
                  child: Icon(
                    PhosphorIcons.caretLeft(),
                    color: AppColors.primaryColor,
                    size: 16,
                  ),
                ),
              ],
            ).animate().slideX(
              duration: AppAnimations.medium,
              delay: const Duration(milliseconds: 400),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: AppTextStyles.labelSmall.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
              fontFamily: AppTextStyles.arabicFont,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: GlassMorphism.card(
        padding: const EdgeInsets.all(4),
        child: TabBar(
          controller: _tabController,
          onTap: (index) {
            setState(() {
              _selectedTabIndex = index;
            });
          },
          indicator: BoxDecoration(
            gradient: AppGradients.primaryGradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.textSecondary,
          labelStyle: AppTextStyles.labelMedium.copyWith(
            fontWeight: FontWeight.w600,
            fontFamily: AppTextStyles.arabicFont,
          ),
          unselectedLabelStyle: AppTextStyles.labelMedium.copyWith(
            fontFamily: AppTextStyles.arabicFont,
          ),
          tabs: const [
            Tab(text: 'المحتوى'),
            Tab(text: 'الوصف'),
            Tab(text: 'التقييمات'),
            Tab(text: 'المدرب'),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    return Container(
      height: 400,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: TabBarView(
        controller: _tabController,
        children: [
          _buildLessonsTab(),
          _buildDescriptionTab(),
          _buildReviewsTab(),
          _buildInstructorTab(),
        ],
      ),
    );
  }

  Widget _buildLessonsTab() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.playCircle(),
                color: AppColors.educationPrimary,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'محتوى الدورة',
                style: AppTextStyles.headlineSmall.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                '${widget.course.lessonsCount} درس',
                style: AppTextStyles.bodySmall.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: widget.course.lessons.length,
              itemBuilder: (context, index) {
                final lesson = widget.course.lessons[index];
                return _buildLessonItem(lesson, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonItem(CourseLesson lesson, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Neumorphism.card(
        padding: const EdgeInsets.all(16),
        onTap: lesson.isPreview || _isEnrolled
            ? () {
                // تشغيل الدرس
              }
            : null,
        child: Row(
          children: [
            // رقم الدرس
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: lesson.isPreview
                    ? AppColors.educationPrimary.withOpacity(0.1)
                    : AppColors.slate200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: lesson.isPreview
                        ? AppColors.educationPrimary
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // معلومات الدرس
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          lesson.title,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontFamily: AppTextStyles.arabicFont,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (lesson.isPreview)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'مجاني',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppTextStyles.arabicFont,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        PhosphorIcons.clock(),
                        color: AppColors.textSecondary,
                        size: 14,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lesson.formattedDuration,
                        style: AppTextStyles.bodySmall.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // أيقونة التشغيل
            Icon(
              lesson.isPreview || _isEnrolled
                  ? PhosphorIcons.play()
                  : PhosphorIcons.lock(),
              color: lesson.isPreview || _isEnrolled
                  ? AppColors.educationPrimary
                  : AppColors.textTertiary,
              size: 20,
            ),
          ],
        ),
      ),
    ).animate().slideX(
      duration: AppAnimations.medium,
      delay: Duration(milliseconds: 100 + (index * 50)),
    );
  }

  Widget _buildDescriptionTab() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'وصف الدورة',
              style: AppTextStyles.headlineSmall.copyWith(
                fontFamily: AppTextStyles.arabicFont,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.course.detailedDescription,
              style: AppTextStyles.bodyMedium.copyWith(
                fontFamily: AppTextStyles.arabicFont,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),

            // ما ستتعلمه
            Text(
              'ما ستتعلمه',
              style: AppTextStyles.titleLarge.copyWith(
                fontFamily: AppTextStyles.arabicFont,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ...widget.course.whatYouWillLearn.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                      color: AppColors.success,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item,
                        style: AppTextStyles.bodyMedium.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),

            const SizedBox(height: 24),

            // المتطلبات
            if (widget.course.requirements.isNotEmpty) ...[
              Text(
                'المتطلبات',
                style: AppTextStyles.titleLarge.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ...widget.course.requirements.map((requirement) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        PhosphorIcons.dot(),
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          requirement,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontFamily: AppTextStyles.arabicFont,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTab() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.star(PhosphorIconsStyle.fill),
                color: AppColors.warning,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'التقييمات',
                style: AppTextStyles.headlineSmall.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                widget.course.formattedRating,
                style: AppTextStyles.bodySmall.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: widget.course.reviews.length,
              itemBuilder: (context, index) {
                final review = widget.course.reviews[index];
                return _buildReviewItem(review, index);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewItem(CourseReview review, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Neumorphism.card(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: DecorationImage(
                      image: NetworkImage(review.studentImage),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.studentName,
                        style: AppTextStyles.titleSmall.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Row(
                        children: List.generate(5, (starIndex) {
                          return Icon(
                            starIndex < review.rating
                                ? PhosphorIcons.star(PhosphorIconsStyle.fill)
                                : PhosphorIcons.star(),
                            color: AppColors.warning,
                            size: 14,
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              review.comment,
              style: AppTextStyles.bodyMedium.copyWith(
                fontFamily: AppTextStyles.arabicFont,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    ).animate().slideY(
      duration: AppAnimations.medium,
      delay: Duration(milliseconds: 100 + (index * 50)),
    );
  }

  Widget _buildInstructorTab() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // صورة المدرب
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: NetworkImage(widget.course.instructorImage),
                fit: BoxFit.cover,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // اسم المدرب
          Text(
            widget.course.instructorName,
            style: AppTextStyles.headlineSmall.copyWith(
              fontFamily: AppTextStyles.arabicFont,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),

          // تخصص المدرب
          Text(
            'مدرب معتمد في ${widget.course.category}',
            style: AppTextStyles.bodyMedium.copyWith(
              fontFamily: AppTextStyles.arabicFont,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),

          // إحصائيات المدرب
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildInstructorStat('الدورات', '12'),
              _buildInstructorStat('الطلاب', '1.2K'),
              _buildInstructorStat('التقييم', '4.8'),
            ],
          ),
          const SizedBox(height: 24),

          // أزرار التواصل
          Row(
            children: [
              Expanded(
                child: GlassMorphism.button(
                  onPressed: () {
                    // إرسال رسالة
                  },
                  height: 44,
                  color: AppColors.primaryColor,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        PhosphorIcons.chatCircle(),
                        color: Colors.white,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'إرسال رسالة',
                        style: AppTextStyles.buttonMedium.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GlassMorphism.button(
                onPressed: () {
                  // عرض الملف الشخصي
                },
                width: 44,
                height: 44,
                color: AppColors.slate300,
                child: Icon(
                  PhosphorIcons.user(),
                  color: AppColors.textPrimary,
                  size: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInstructorStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            fontFamily: AppTextStyles.arabicFont,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          // السعر
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'السعر',
                style: AppTextStyles.bodySmall.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              Text(
                widget.course.formattedPrice,
                style: AppTextStyles.headlineSmall.copyWith(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),

          // زر التسجيل
          Expanded(
            child: _isEnrolled
                ? GlassMorphism.button(
                    onPressed: () {
                      // Already enrolled - could show course content or progress
                    },
                    height: 56,
                    color: AppColors.success,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'مسجل بالفعل',
                          style: AppTextStyles.buttonLarge.copyWith(
                            fontFamily: AppTextStyles.arabicFont,
                          ),
                        ),
                      ],
                    ),
                  )
                : GlassMorphism.button(
                    onPressed: () {
                      _showEnrollmentDialog();
                    },
                    height: 56,
                    color: AppColors.primaryColor,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          PhosphorIcons.shoppingCart(),
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'التسجيل في الدورة',
                          style: AppTextStyles.buttonLarge.copyWith(
                            fontFamily: AppTextStyles.arabicFont,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _toggleVideoPlayback() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      setState(() {
        if (_isVideoPlaying) {
          _videoController!.pause();
        } else {
          _videoController!.play();
        }
        _isVideoPlaying = !_isVideoPlaying;
      });
    }
  }

  void _showEnrollmentDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                PhosphorIcons.graduationCap(PhosphorIconsStyle.fill),
                color: AppColors.educationPrimary,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'التسجيل في الدورة',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'هل تريد التسجيل في دورة "${widget.course.title}"؟',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'المبلغ المطلوب:',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontFamily: AppTextStyles.arabicFont,
                      ),
                    ),
                    Text(
                      widget.course.formattedPrice,
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTextStyles.arabicFont,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () => Navigator.pop(context),
                      height: 44,
                      color: AppColors.slate300,
                      child: Text(
                        'إلغاء',
                        style: AppTextStyles.buttonMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () {
                        Navigator.pop(context);
                        _proceedToPayment();
                      },
                      height: 44,
                      color: AppColors.primaryColor,
                      child: Text(
                        'متابعة الدفع',
                        style: AppTextStyles.buttonMedium.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _proceedToPayment() {
    // الانتقال إلى شاشة الدفع
    Navigator.pushNamed(
      context,
      '/payment',
      arguments: {'course': widget.course, 'amount': widget.course.price},
    );
  }
}
