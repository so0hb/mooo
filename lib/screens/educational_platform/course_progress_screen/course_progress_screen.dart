import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:percent_indicator/percent_indicator.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../models/course.dart';
import '../../../models/lesson.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/shimmer_loading.dart';
import '../lesson_video_screen/lesson_video_screen.dart';
import '../certificates_screen/certificates_screen.dart';

class CourseProgressScreen extends StatefulWidget {
  final Course course;

  const CourseProgressScreen({super.key, required this.course});

  @override
  State<CourseProgressScreen> createState() => _CourseProgressScreenState();
}

class _CourseProgressScreenState extends State<CourseProgressScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _progressAnimation;

  bool _isLoading = true;
  double _progress = 0.0;
  int _completedLessons = 0;
  int _totalWatchTime = 0;
  List<Lesson> _completedLessonsList = [];
  Map<String, bool> _lessonCompletionStatus = {};

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOutCubic,
      ),
    );

    _loadProgressData();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadProgressData() async {
    // try {
    //   final courseProvider = Provider.of<CourseProvider>(
    //     context,
    //     listen: false,
    //   );
    //   final authProvider = Provider.of<AuthProvider>(context, listen: false);
    //
    //   if (authProvider.isAuthenticated) {
    //     final progressData = await courseProvider.getCourseProgress(
    //       authProvider.currentUser!.uid,
    //       widget.course.id,
    //     );
    //
    //     setState(() {
    //       _progress = progressData['progress'] ?? 0.0;
    //       _completedLessons = progressData['completedLessons'] ?? 0;
    //       _totalWatchTime = progressData['totalWatchTime'] ?? 0;
    //       _completedLessonsList = progressData['completedLessonsList'] ?? [];
    //       _lessonCompletionStatus =
    //           progressData['lessonCompletionStatus'] ?? {};
    //       _isLoading = false;
    //     });
    //
    //     _animationController.forward();
    //   }
    // } catch (e) {
    setState(() {
      _isLoading = false;
      // Set default values for now
      _progress = 0.0;
      _completedLessons = 0;
      _totalWatchTime = 0;
      _completedLessonsList = [];
      _lessonCompletionStatus = {};
    });
    //
    //   if (mounted) {
    //     ScaffoldMessenger.of(context).showSnackBar(
    //       SnackBar(
    //         content: Text('خطأ في تحميل بيانات التقدم: $e'),
    //         backgroundColor: Colors.red,
    //       ),
    //     );
    //   }
    // }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('تقدم الدورة')),
        body: const ShimmerLoading(),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقدم الدورة'),
        actions: [
          if (_progress >= 0.8)
            IconButton(
              icon: const Icon(Icons.card_membership),
              onPressed: () => _navigateToCertificates(),
              tooltip: 'الشهادات',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCourseHeader(),
            const SizedBox(height: 24),
            _buildProgressOverview(),
            const SizedBox(height: 24),
            _buildStatistics(),
            const SizedBox(height: 24),
            _buildLessonsList(),
            const SizedBox(height: 24),
            if (_progress >= 0.8) _buildCertificateSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primary.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: CachedNetworkImage(
              imageUrl: widget.course.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              placeholder: (context, url) => const ShimmerLoading(),
              errorWidget: (context, url, error) => Container(
                width: 80,
                height: 80,
                color: Colors.grey[300],
                child: const Icon(Icons.image_not_supported),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.course.title,
                  style: AppTextStyles.heading3.copyWith(color: Colors.white),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.course.instructor,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.course.lessonsCount} دروس • ${widget.course.duration ~/ 60} ساعات',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn().slideY();
  }

  Widget _buildProgressOverview() {
    return Container(
      padding: const EdgeInsets.all(24),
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
      child: Column(
        children: [
          Text('التقدم الإجمالي', style: AppTextStyles.heading3),
          const SizedBox(height: 20),

          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return CircularPercentIndicator(
                radius: 80.0,
                lineWidth: 12.0,
                percent: _progress * _progressAnimation.value,
                center: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(_progress * 100).toInt()}%',
                      style: AppTextStyles.heading2.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'مكتمل',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                progressColor: AppColors.primary,
                backgroundColor: AppColors.grey.withOpacity(0.3),
                circularStrokeCap: CircularStrokeCap.round,
                animation: true,
                animationDuration: 1500,
              );
            },
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildProgressStat(
                icon: Icons.check_circle,
                value: '$_completedLessons',
                label: 'دروس مكتملة',
                color: AppColors.success,
              ),
              _buildProgressStat(
                icon: Icons.schedule,
                value: '${_totalWatchTime ~/ 60}',
                label: 'ساعات مشاهدة',
                color: AppColors.warning,
              ),
              _buildProgressStat(
                icon: Icons.trending_up,
                value: '${widget.course.lessonsCount - _completedLessons}',
                label: 'دروس متبقية',
                color: AppColors.info,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideY();
  }

  Widget _buildProgressStat({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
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
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStatistics() {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('إحصائيات التعلم', style: AppTextStyles.heading3),
          const SizedBox(height: 20),

          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(show: false),
                titlesData: FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _generateProgressSpots(),
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 3,
                    dotData: FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: AppColors.primary.withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'متوسط الوقت اليومي',
                '${(_totalWatchTime / 7).toInt()} دقيقة',
                Icons.access_time,
              ),
              _buildStatItem(
                'معدل الإنجاز',
                '${(_progress * 100 / 7).toInt()}% أسبوعياً',
                Icons.speed,
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideY();
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.primary,
          ),
        ),
        Text(
          title,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLessonsList() {
    return Container(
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Text('قائمة الدروس', style: AppTextStyles.heading3),
          ),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.course.lessons.length,
            separatorBuilder: (context, index) =>
                Divider(color: AppColors.grey.withOpacity(0.3), height: 1),
            itemBuilder: (context, index) {
              final lesson = widget.course.lessons[index];
              final isCompleted = _lessonCompletionStatus[lesson.id] ?? false;
              final isLocked =
                  index > 0 &&
                  !(_lessonCompletionStatus[widget
                          .course
                          .lessons[index - 1]
                          .id] ??
                      false);

              return ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.success
                        : isLocked
                        ? AppColors.grey.withOpacity(0.3)
                        : AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isCompleted
                        ? Icons.check
                        : isLocked
                        ? Icons.lock
                        : Icons.play_arrow,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                title: Text(
                  lesson.title,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isLocked
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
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
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${(lesson.videoDuration ?? 0) ~/ 60} دقيقة',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        if (isCompleted) ...[
                          const SizedBox(width: 12),
                          Icon(
                            Icons.check_circle,
                            size: 14,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'مكتمل',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
                trailing: !isLocked
                    ? const Icon(
                        Icons.play_circle_outline,
                        color: AppColors.primary,
                      )
                    : null,
                onTap: !isLocked ? () => _navigateToLesson(lesson) : null,
              ).animate().fadeIn(delay: (100 * index).ms).slideX();
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideY();
  }

  Widget _buildCertificateSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.success, AppColors.success.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.card_membership, size: 48, color: Colors.white),
          const SizedBox(height: 16),
          Text(
            'مبروك! أنت مؤهل للحصول على الشهادة',
            style: AppTextStyles.heading3.copyWith(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'لقد أكملت ${(_progress * 100).toInt()}% من الدورة',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          CustomButton(
            text: 'عرض الشهادة',
            onPressed: _navigateToCertificates,
            backgroundColor: Colors.white,
            textColor: AppColors.success,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 800.ms).slideY();
  }

  List<FlSpot> _generateProgressSpots() {
    // توليد نقاط وهمية لإظهار تقدم التعلم
    final spots = <FlSpot>[];
    for (int i = 0; i < 7; i++) {
      spots.add(FlSpot(i.toDouble(), (_progress * (i + 1) / 7) * 100));
    }
    return spots;
  }

  void _navigateToLesson(Lesson lesson) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            LessonVideoScreen(lesson: lesson, course: widget.course),
      ),
    ).then((_) {
      // إعادة تحميل البيانات عند العودة
      _loadProgressData();
    });
  }

  void _navigateToCertificates() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CertificatesScreen(course: widget.course),
      ),
    );
  }
}
