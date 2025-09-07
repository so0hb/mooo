import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';

import '../../../models/course.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/shimmer_loading.dart';
import '../../../widgets/loading_indicator.dart';

class CertificatesScreen extends StatefulWidget {
  final Course? course;

  const CertificatesScreen({super.key, this.course});

  @override
  State<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends State<CertificatesScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = true;
  List<Map<String, dynamic>> _certificates = [];
  Map<String, dynamic>? _selectedCertificate;

  @override
  void initState() {
    super.initState();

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

    _loadCertificates();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadCertificates() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );

      if (authProvider.isAuthenticated) {
        List<Map<String, dynamic>> certificates;

        // if (widget.course != null) {
        //   // تحميل شهادة دورة محددة
        //   final certificate = await courseProvider.getCourseCertificate(
        //     authProvider.currentUser!.uid,
        //     widget.course!.id,
        //   );
        //   certificates = certificate != null ? [certificate] : [];
        // } else {
        //   // تحميل جميع الشهادات
        //   certificates = await courseProvider.getUserCertificates(
        //     authProvider.currentUser!.uid,
        //   );
        // }
        // For now, use empty certificates list
        certificates = [];

        setState(() {
          _certificates = certificates;
          _isLoading = false;
        });

        _animationController.forward();
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل الشهادات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.course != null ? 'شهادة الدورة' : 'شهاداتي'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const ShimmerLoading()
          : _certificates.isEmpty
          ? _buildEmptyState()
          : _buildCertificatesList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.card_membership,
                size: 64,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              widget.course != null
                  ? 'لم تحصل على الشهادة بعد'
                  : 'لا توجد شهادات',
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              widget.course != null
                  ? 'أكمل الدورة للحصول على الشهادة'
                  : 'أكمل الدورات للحصول على الشهادات',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (widget.course != null) ...[
              const SizedBox(height: 24),
              CustomButton(
                text: 'العودة إلى الدورة',
                onPressed: () => Navigator.pop(context),
                backgroundColor: AppColors.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCertificatesList() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: widget.course != null && _certificates.isNotEmpty
            ? _buildSingleCertificate(_certificates.first)
            : _buildMultipleCertificates(),
      ),
    );
  }

  Widget _buildSingleCertificate(Map<String, dynamic> certificate) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          _buildCertificateCard(certificate, isExpanded: true),
          const SizedBox(height: 24),
          _buildCertificateActions(certificate),
        ],
      ),
    );
  }

  Widget _buildMultipleCertificates() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: _certificates.length,
      itemBuilder: (context, index) {
        final certificate = _certificates[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: _buildCertificateCard(certificate),
        ).animate().fadeIn(delay: (100 * index).ms).slideX();
      },
    );
  }

  Widget _buildCertificateCard(
    Map<String, dynamic> certificate, {
    bool isExpanded = false,
  }) {
    final courseTitle = certificate['courseTitle'] ?? 'دورة غير محددة';
    final studentName = certificate['studentName'] ?? 'الطالب';
    final completionDate = certificate['completionDate'] as DateTime?;
    final certificateId = certificate['id'] ?? '';
    final score = certificate['score'] ?? 0;

    return Container(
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
      child: Stack(
        children: [
          // خلفية زخرفية
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  colors: [Colors.white.withOpacity(0.1), Colors.transparent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),

          // محتوى الشهادة
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // رأس الشهادة
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.card_membership,
                        color: Colors.white,
                        size: isExpanded ? 32 : 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'شهادة إتمام',
                            style:
                                (isExpanded
                                        ? AppTextStyles.heading2
                                        : AppTextStyles.heading3)
                                    .copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                          ),
                          Text(
                            'Certificate of Completion',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withOpacity(0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // اسم الطالب
                Text(
                  'يُشهد بأن',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  studentName,
                  style:
                      (isExpanded
                              ? AppTextStyles.heading2
                              : AppTextStyles.heading2)
                          .copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                ),

                const SizedBox(height: 16),

                // اسم الدورة
                Text(
                  'قد أكمل بنجاح دورة',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  courseTitle,
                  style:
                      (isExpanded
                              ? AppTextStyles.heading2
                              : AppTextStyles.heading3)
                          .copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                ),

                if (isExpanded) ...[
                  const SizedBox(height: 24),

                  // تفاصيل إضافية
                  Row(
                    children: [
                      Expanded(
                        child: _buildCertificateDetail(
                          'تاريخ الإكمال',
                          completionDate != null
                              ? _formatDate(completionDate)
                              : 'غير محدد',
                          Icons.calendar_today,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildCertificateDetail(
                          'النتيجة',
                          '$score%',
                          Icons.grade,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  _buildCertificateDetail(
                    'رقم الشهادة',
                    certificateId,
                    Icons.confirmation_number,
                  ),
                ],

                if (!isExpanded) ...[
                  const SizedBox(height: 16),

                  // معلومات مختصرة
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 16,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        completionDate != null
                            ? _formatDate(completionDate)
                            : 'غير محدد',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$score%',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          // زر العرض (للقائمة المتعددة)
          if (!isExpanded)
            Positioned(
              top: 16,
              right: 16,
              child: IconButton(
                onPressed: () => _viewCertificate(certificate),
                icon: const Icon(Icons.visibility, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCertificateDetail(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.white.withOpacity(0.8)),
              const SizedBox(width: 8),
              Text(
                title,
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateActions(Map<String, dynamic> certificate) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: 'تحميل الشهادة',
                onPressed: () => _downloadCertificate(certificate),
                backgroundColor: AppColors.success,
                icon: Icons.download,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: CustomButton(
                text: 'مشاركة',
                onPressed: () => _shareCertificate(certificate),
                backgroundColor: AppColors.info,
                icon: Icons.share,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        CustomButton(
          text: 'طباعة الشهادة',
          onPressed: () => _printCertificate(certificate),
          backgroundColor: AppColors.warning,
          icon: Icons.print,
          // isOutlined: true,
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = [
      'يناير',
      'فبراير',
      'مارس',
      'أبريل',
      'مايو',
      'يونيو',
      'يوليو',
      'أغسطس',
      'سبتمبر',
      'أكتوبر',
      'نوفمبر',
      'ديسمبر',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  void _viewCertificate(Map<String, dynamic> certificate) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CertificatesScreen(
          course: Course(
            id: certificate['courseId'] ?? '',
            title: certificate['courseTitle'] ?? '',
            description: '',
            shortDescription: '',
            instructor: '',
            instructorImage: '',
            instructorBio: '',
            category: '',
            level: '',
            language: '',
            imageUrl: '',
            previewVideoUrl: '',
            price: 0,
            duration: 0,
            lessonsCount: 0,
            rating: 0,
            ratingsCount: 0,
            enrolledStudents: 0,
            tags: [],
            prerequisites: [],
            learningOutcomes: [],
            hasCertificate: true,
            hasQA: false,
            lifetimeAccess: true,
            mobileAccess: true,
            isPublished: true,
            isFeatured: false,
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
            instructorId: '',
            lessons: [],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadCertificate(Map<String, dynamic> certificate) async {
    try {
      // إظهار مؤشر التحميل
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(child: LoadingIndicator()),
      );

      // محاكاة عملية التحميل
      await Future.delayed(const Duration(seconds: 2));

      Navigator.pop(context); // إغلاق مؤشر التحميل

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم تحميل الشهادة بنجاح'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      Navigator.pop(context); // إغلاق مؤشر التحميل

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحميل الشهادة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _shareCertificate(Map<String, dynamic> certificate) async {
    try {
      final courseTitle = certificate['courseTitle'] ?? 'الدورة';
      final studentName = certificate['studentName'] ?? 'الطالب';

      await Share.share(
        'مبروك! لقد حصل $studentName على شهادة إتمام دورة "$courseTitle" من منصتنا التعليمية.',
        subject: 'شهادة إتمام الدورة',
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في مشاركة الشهادة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _printCertificate(Map<String, dynamic> certificate) async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('سيتم فتح نافذة الطباعة قريباً'),
          backgroundColor: AppColors.info,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في طباعة الشهادة: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
