import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../models/course.dart';
import '../../../models/lesson.dart';
import '../../../providers/course_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/loading_indicator.dart';

class LessonVideoScreen extends StatefulWidget {
  final Lesson lesson;
  final Course course;

  const LessonVideoScreen({
    super.key,
    required this.lesson,
    required this.course,
  });

  @override
  State<LessonVideoScreen> createState() => _LessonVideoScreenState();
}

class _LessonVideoScreenState extends State<LessonVideoScreen>
    with TickerProviderStateMixin {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  bool _isLoading = true;
  bool _hasError = false;
  bool _isCompleted = false;
  bool _showNotes = false;
  String _errorMessage = '';

  final TextEditingController _notesController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _initializeVideo();
    _loadLessonData();
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    _animationController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeVideo() async {
    try {
      if (widget.lesson.videoUrl == null || widget.lesson.videoUrl!.isEmpty) {
        setState(() {
          _hasError = true;
          _errorMessage = 'رابط الفيديو غير متوفر';
          _isLoading = false;
        });
        return;
      }

      _videoPlayerController = VideoPlayerController.networkUrl(
        Uri.parse(widget.lesson.videoUrl!),
      );

      await _videoPlayerController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primary,
          handleColor: AppColors.primary,
          backgroundColor: Colors.grey,
          bufferedColor: AppColors.primary.withValues(alpha: 0.3),
        ),
        placeholder: Container(
          color: Colors.black,
          child: const Center(child: LoadingIndicator()),
        ),
        errorBuilder: (context, errorMessage) {
          return Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, color: Colors.white, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'خطأ في تشغيل الفيديو',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    errorMessage,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          );
        },
      );

      // الاستماع لتغييرات حالة الفيديو
      _videoPlayerController!.addListener(_videoListener);

      setState(() {
        _isLoading = false;
      });

      _animationController.forward();
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = 'خطأ في تحميل الفيديو: $e';
        _isLoading = false;
      });
    }
  }

  void _videoListener() {
    if (_videoPlayerController != null) {
      final position = _videoPlayerController!.value.position;
      final duration = _videoPlayerController!.value.duration;

      // تحديد إذا تم مشاهدة 80% من الفيديو
      if (duration.inSeconds > 0) {
        final watchedPercentage = position.inSeconds / duration.inSeconds;
        if (watchedPercentage >= 0.8 && !_isCompleted) {
          // _markLessonAsCompleted();
        }
      }
    }
  }

  Future<void> _loadLessonData() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );

      // if (authProvider.isAuthenticated) {
      //   _isCompleted = await courseProvider.isLessonCompleted(
      //     authProvider.currentUser!.uid,
      //     widget.course.id,
      //     widget.lesson.id,
      //   );
      //
      //   // تحميل الملاحظات المحفوظة
      //   final notes = await courseProvider.getLessonNotes(
      //     authProvider.currentUser!.uid,
      //     widget.lesson.id,
      //   );
      //
      //   _notesController.text = notes ?? '';
      // }
    } catch (e) {
      debugPrint('خطأ في تحميل بيانات الدرس: $e');
    }
  }

  // Future<void> _markLessonAsCompleted() async {
  //   try {
  //     final authProvider = Provider.of<AuthProvider>(context, listen: false);
  //     final courseProvider = Provider.of<CourseProvider>(
  //       context,
  //       listen: false,
  //     );
  //
  //     if (authProvider.isAuthenticated && !_isCompleted) {
  //       await courseProvider.markLessonAsCompleted(
  //         authProvider.currentUser!.uid,
  //         widget.course.id,
  //         widget.lesson.id,
  //       );
  //
  //       setState(() {
  //         _isCompleted = true;
  //       });
  //
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           SnackBar(
  //             content: Row(
  //               children: [
  //                 Icon(Icons.check_circle, color: Colors.white),
  //                 const SizedBox(width: 12),
  //                 Text('تم إكمال الدرس بنجاح!'),
  //               ],
  //             ),
  //             backgroundColor: AppColors.success,
  //             behavior: SnackBarBehavior.floating,
  //           ),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint('خطأ في تمييز الدرس كمكتمل: $e');
  //   }
  // }

  // Future<void> _saveNotes() async {
  //   try {
  //     final authProvider = Provider.of<AuthProvider>(context, listen: false);
  //     final courseProvider = Provider.of<CourseProvider>(
  //       context,
  //       listen: false,
  //     );
  //
  //     if (authProvider.isAuthenticated) {
  //       await courseProvider.saveLessonNotes(
  //         authProvider.currentUser!.uid,
  //         widget.lesson.id,
  //         _notesController.text,
  //       );
  //
  //       if (mounted) {
  //         ScaffoldMessenger.of(context).showSnackBar(
  //           const SnackBar(
  //             content: Text('تم حفظ الملاحظات'),
  //             backgroundColor: AppColors.success,
  //           ),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(
  //           content: Text('خطأ في حفظ الملاحظات: $e'),
  //           backgroundColor: Colors.red,
  //         ),
  //       );
  //     }
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.lesson.title,
          style: AppTextStyles.bodyMedium.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _showNotes ? Icons.video_library : Icons.note_add,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                _showNotes = !_showNotes;
              });
            },
          ),
          if (_isCompleted) Icon(Icons.check_circle, color: AppColors.success),
        ],
      ),
      body: _isLoading
          ? const Center(child: LoadingIndicator())
          : _hasError
          ? _buildErrorWidget()
          : _buildVideoContent(),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.white70),
          const SizedBox(height: 16),
          Text(
            'خطأ في تحميل الفيديو',
            style: AppTextStyles.heading3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage,
            style: AppTextStyles.bodyMedium.copyWith(color: Colors.white70),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'إعادة المحاولة',
            onPressed: () {
              setState(() {
                _isLoading = true;
                _hasError = false;
              });
              _initializeVideo();
            },
            backgroundColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildVideoContent() {
    return Column(
      children: [
        // مشغل الفيديو
        Expanded(
          flex: _showNotes ? 2 : 3,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Container(
              width: double.infinity,
              child: _chewieController != null
                  ? Chewie(controller: _chewieController!)
                  : const Center(child: LoadingIndicator()),
            ),
          ),
        ),

        // معلومات الدرس والملاحظات
        if (_showNotes)
          Expanded(flex: 1, child: _buildNotesSection())
        else
          _buildLessonInfo(),
      ],
    );
  }

  Widget _buildLessonInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(widget.lesson.title, style: AppTextStyles.heading3),
              ),
              if (_isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.success,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check, size: 16, color: Colors.white),
                      const SizedBox(width: 4),
                      Text(
                        'مكتمل',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.lesson.description,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.access_time, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                '${(widget.lesson.videoDuration ?? 0) ~/ 60} دقيقة',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(width: 24),
              Icon(Icons.book, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                widget.course.title,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (widget.lesson.attachments.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              'المصادر الإضافية',
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...widget.lesson.attachments.map(
              (resource) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: InkWell(
                  onTap: () {
                    // فتح الرابط
                  },
                  child: Text(
                    resource.fileName,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    ).animate().slideY(begin: 1, end: 0);
  }

  Widget _buildNotesSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('ملاحظاتي', style: AppTextStyles.heading3),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  /* _saveNotes(); */
                },
                icon: const Icon(Icons.save),
                label: const Text('حفظ'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: TextField(
              controller: _notesController,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
              decoration: InputDecoration(
                hintText: 'اكتب ملاحظاتك هنا...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.all(16),
              ),
              style: AppTextStyles.bodyMedium,
            ),
          ),
        ],
      ),
    ).animate().slideY(begin: 1, end: 0);
  }
}
