/*
 * شاشة مشغل الفيديو - تصميم عصري 2025
 * 
 * تحتوي على:
 * - مشغل فيديو متقدم مع تحكم كامل
 * - نظام متابعة التقدم والإكمال
 * - قائمة الدروس والتنقل بينها
 * - ملاحظات وإشارات مرجعية
 * - سرعة التشغيل والجودة
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:video_player/video_player.dart';
import '../../models/course_model.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/animations.dart';
import '../../utils/glass_morphism.dart';
import '../../utils/neumorphism.dart';

class VideoPlayerScreen extends StatefulWidget {
  final Course course;
  final int initialLessonIndex;

  const VideoPlayerScreen({
    super.key,
    required this.course,
    this.initialLessonIndex = 0,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _controlsAnimationController;
  VideoPlayerController? _videoController;

  int _currentLessonIndex = 0;
  bool _isPlaying = false;
  bool _showControls = true;
  bool _isFullscreen = false;
  bool _showPlaylist = false;
  double _playbackSpeed = 1.0;
  String _videoQuality = 'Auto';
  Duration _watchedDuration = Duration.zero;

  // ملاحظات الطالب
  final List<VideoNote> _notes = [];
  final TextEditingController _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _currentLessonIndex = widget.initialLessonIndex;
    _animationController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );
    _controlsAnimationController = AnimationController(
      duration: AppAnimations.fast,
      vsync: this,
    );

    _initializeVideo();
    _animationController.forward();
    _controlsAnimationController.forward();

    // إخفاء أدوات التحكم تلقائياً
    _startControlsTimer();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _controlsAnimationController.dispose();
    _videoController?.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _initializeVideo() {
    final lesson = widget.course.lessons[_currentLessonIndex];
    _videoController?.dispose();

    _videoController = VideoPlayerController.network(lesson.videoUrl)
      ..initialize().then((_) {
        setState(() {});
        _videoController!.addListener(_videoListener);
      });
  }

  void _videoListener() {
    if (_videoController != null) {
      final position = _videoController!.value.position;
      final duration = _videoController!.value.duration;

      // تحديث التقدم
      if (position > _watchedDuration) {
        _watchedDuration = position;
        _updateProgress();
      }

      // التحقق من انتهاء الفيديو
      if (position >= duration && duration > Duration.zero) {
        _onVideoCompleted();
      }
    }
  }

  void _updateProgress() {
    // حفظ التقدم في قاعدة البيانات
    // يمكن إضافة منطق Firebase هنا
  }

  void _onVideoCompleted() {
    // تسجيل إكمال الدرس
    final lesson = widget.course.lessons[_currentLessonIndex];
    // إضافة منطق إكمال الدرس في Firebase

    // الانتقال للدرس التالي تلقائياً
    if (_currentLessonIndex < widget.course.lessons.length - 1) {
      _playNextLesson();
    }
  }

  void _startControlsTimer() {
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _isPlaying) {
        setState(() {
          _showControls = false;
        });
        _controlsAnimationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            _buildVideoPlayer(),
            if (_showControls) _buildControls(),
            if (_showPlaylist) _buildPlaylist(),
            _buildTopBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: _videoController != null && _videoController!.value.isInitialized
            ? AspectRatio(
                aspectRatio: _videoController!.value.aspectRatio,
                child: VideoPlayer(_videoController!),
              )
            : Center(
                child: GlassMorphism.loadingIndicator(
                  size: 60,
                  color: AppColors.primaryColor,
                ),
              ),
      ),
    );
  }

  Widget _buildControls() {
    if (_videoController == null || !_videoController!.value.isInitialized) {
      return const SizedBox();
    }

    return AnimatedBuilder(
      animation: _controlsAnimationController,
      builder: (context, child) {
        return Opacity(
          opacity: _controlsAnimationController.value,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.7),
                  Colors.transparent,
                  Colors.transparent,
                  Colors.black.withOpacity(0.7),
                ],
                stops: const [0.0, 0.3, 0.7, 1.0],
              ),
            ),
            child: Column(
              children: [
                const Spacer(),
                _buildCenterControls(),
                const Spacer(),
                _buildBottomControls(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCenterControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        // الدرس السابق
        _currentLessonIndex > 0
            ? GlassMorphism.button(
                onPressed: _playPreviousLesson,
                width: 60,
                height: 60,
                color: Colors.black.withOpacity(0.5),
                child: Icon(
                  PhosphorIcons.skipBack(PhosphorIconsStyle.fill),
                  color: Colors.white,
                  size: 24,
                ),
              )
            : Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Icon(
                  PhosphorIcons.skipBack(PhosphorIconsStyle.fill),
                  color: Colors.white.withOpacity(0.5),
                  size: 24,
                ),
              ),

        // تراجع 10 ثواني
        GlassMorphism.button(
          onPressed: _seekBackward,
          width: 60,
          height: 60,
          color: Colors.black.withOpacity(0.5),
          child: Icon(PhosphorIcons.rewind(), color: Colors.white, size: 24),
        ),

        // تشغيل/إيقاف
        GlassMorphism.button(
          onPressed: _togglePlayPause,
          width: 80,
          height: 80,
          color: AppColors.primaryColor.withOpacity(0.8),
          child: Icon(
            _isPlaying
                ? PhosphorIcons.pause(PhosphorIconsStyle.fill)
                : PhosphorIcons.play(PhosphorIconsStyle.fill),
            color: Colors.white,
            size: 32,
          ),
        ),

        // تقدم 10 ثواني
        GlassMorphism.button(
          onPressed: _seekForward,
          width: 60,
          height: 60,
          color: Colors.black.withOpacity(0.5),
          child: Icon(
            PhosphorIcons.fastForward(),
            color: Colors.white,
            size: 24,
          ),
        ),

        // الدرس التالي
        _currentLessonIndex < widget.course.lessons.length - 1
            ? GlassMorphism.button(
                onPressed: _playNextLesson,
                width: 60,
                height: 60,
                color: Colors.black.withOpacity(0.5),
                child: Icon(
                  PhosphorIcons.skipForward(PhosphorIconsStyle.fill),
                  color: Colors.white,
                  size: 24,
                ),
              )
            : Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
                child: Icon(
                  PhosphorIcons.skipForward(PhosphorIconsStyle.fill),
                  color: Colors.white.withOpacity(0.5),
                  size: 24,
                ),
              ),
      ],
    );
  }

  Widget _buildBottomControls() {
    final position = _videoController!.value.position;
    final duration = _videoController!.value.duration;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // شريط التقدم
          Row(
            children: [
              Text(
                _formatDuration(position),
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 8,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 16,
                    ),
                  ),
                  child: Slider(
                    value: position.inMilliseconds.toDouble(),
                    min: 0,
                    max: duration.inMilliseconds.toDouble(),
                    onChanged: (value) {
                      _videoController!.seekTo(
                        Duration(milliseconds: value.toInt()),
                      );
                    },
                    activeColor: AppColors.primaryColor,
                    inactiveColor: Colors.white.withOpacity(0.3),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                _formatDuration(duration),
                style: AppTextStyles.bodySmall.copyWith(color: Colors.white),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // أدوات التحكم الإضافية
          Row(
            children: [
              // قائمة الدروس
              GlassMorphism.button(
                onPressed: _togglePlaylist,
                width: 40,
                height: 40,
                color: Colors.black.withOpacity(0.5),
                child: Icon(
                  PhosphorIcons.list(),
                  color: Colors.white,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              // إضافة ملاحظة
              GlassMorphism.button(
                onPressed: _addNote,
                width: 40,
                height: 40,
                color: Colors.black.withOpacity(0.5),
                child: Icon(
                  PhosphorIcons.note(),
                  color: Colors.white,
                  size: 20,
                ),
              ),

              const Spacer(),

              // سرعة التشغيل
              GlassMorphism.button(
                onPressed: _showSpeedDialog,
                width: 60,
                height: 40,
                color: Colors.black.withOpacity(0.5),
                child: Text(
                  '${_playbackSpeed}x',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // جودة الفيديو
              GlassMorphism.button(
                onPressed: _showQualityDialog,
                width: 60,
                height: 40,
                color: Colors.black.withOpacity(0.5),
                child: Text(
                  _videoQuality,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // ملء الشاشة
              GlassMorphism.button(
                onPressed: _toggleFullscreen,
                width: 40,
                height: 40,
                color: Colors.black.withOpacity(0.5),
                child: Icon(
                  _isFullscreen
                      ? PhosphorIcons.arrowsIn()
                      : PhosphorIcons.arrowsOut(),
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: AnimatedOpacity(
        opacity: _showControls ? 1.0 : 0.0,
        duration: AppAnimations.fast,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.black.withOpacity(0.7), Colors.transparent],
            ),
          ),
          child: Row(
            children: [
              GlassMorphism.button(
                onPressed: () => Navigator.pop(context),
                width: 40,
                height: 40,
                color: Colors.black.withOpacity(0.5),
                child: Icon(
                  PhosphorIcons.arrowRight(),
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.course.lessons[_currentLessonIndex].title,
                      style: AppTextStyles.titleMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppTextStyles.arabicFont,
                      ),
                    ),
                    Text(
                      widget.course.title,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: Colors.white.withOpacity(0.7),
                        fontFamily: AppTextStyles.arabicFont,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaylist() {
    return Positioned(
      right: 0,
      top: 0,
      bottom: 0,
      child: AnimatedContainer(
        duration: AppAnimations.medium,
        width: _showPlaylist ? 300 : 0,
        child: GlassMorphism.container(
          color: Colors.black.withOpacity(0.8),
          child: Column(
            children: [
              // رأس القائمة
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text(
                      'قائمة الدروس',
                      style: AppTextStyles.titleLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppTextStyles.arabicFont,
                      ),
                    ),
                    const Spacer(),
                    GlassMorphism.button(
                      onPressed: _togglePlaylist,
                      width: 32,
                      height: 32,
                      color: Colors.white.withOpacity(0.1),
                      child: Icon(
                        PhosphorIcons.x(),
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                  ],
                ),
              ),

              // قائمة الدروس
              Expanded(
                child: ListView.builder(
                  itemCount: widget.course.lessons.length,
                  itemBuilder: (context, index) {
                    final lesson = widget.course.lessons[index];
                    final isCurrentLesson = index == _currentLessonIndex;

                    return Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      child: GlassMorphism.card(
                        onTap: () => _playLesson(index),
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            // رقم الدرس
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: isCurrentLesson
                                    ? AppColors.primaryColor
                                    : Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: AppTextStyles.labelMedium.copyWith(
                                    color: Colors.white,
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
                                  Text(
                                    lesson.title,
                                    style: AppTextStyles.titleSmall.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontFamily: AppTextStyles.arabicFont,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    lesson.formattedDuration,
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: Colors.white.withOpacity(0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // حالة الدرس
                            if (isCurrentLesson)
                              Icon(
                                PhosphorIcons.play(PhosphorIconsStyle.fill),
                                color: AppColors.primaryColor,
                                size: 16,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // دوال التحكم في الفيديو
  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });

    if (_showControls) {
      _controlsAnimationController.forward();
      _startControlsTimer();
    } else {
      _controlsAnimationController.reverse();
    }
  }

  void _togglePlayPause() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      setState(() {
        if (_isPlaying) {
          _videoController!.pause();
        } else {
          _videoController!.play();
        }
        _isPlaying = !_isPlaying;
      });

      if (_isPlaying) {
        _startControlsTimer();
      }
    }
  }

  void _seekBackward() {
    if (_videoController != null) {
      final currentPosition = _videoController!.value.position;
      final newPosition = currentPosition - const Duration(seconds: 10);
      _videoController!.seekTo(
        newPosition < Duration.zero ? Duration.zero : newPosition,
      );
    }
  }

  void _seekForward() {
    if (_videoController != null) {
      final currentPosition = _videoController!.value.position;
      final duration = _videoController!.value.duration;
      final newPosition = currentPosition + const Duration(seconds: 10);
      _videoController!.seekTo(newPosition > duration ? duration : newPosition);
    }
  }

  void _playPreviousLesson() {
    if (_currentLessonIndex > 0) {
      _playLesson(_currentLessonIndex - 1);
    }
  }

  void _playNextLesson() {
    if (_currentLessonIndex < widget.course.lessons.length - 1) {
      _playLesson(_currentLessonIndex + 1);
    }
  }

  void _playLesson(int index) {
    setState(() {
      _currentLessonIndex = index;
      _watchedDuration = Duration.zero;
    });
    _initializeVideo();
    if (_showPlaylist) {
      _togglePlaylist();
    }
  }

  void _togglePlaylist() {
    setState(() {
      _showPlaylist = !_showPlaylist;
    });
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });

    if (_isFullscreen) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    } else {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    }
  }

  void _showSpeedDialog() {
    final speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 250,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'سرعة التشغيل',
                style: AppTextStyles.titleLarge.copyWith(
                  color: Colors.white,
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 16),
              ...speeds.map((speed) {
                return GlassMorphism.button(
                  onPressed: () {
                    setState(() {
                      _playbackSpeed = speed;
                    });
                    _videoController?.setPlaybackSpeed(speed);
                    Navigator.pop(context);
                  },
                  width: double.infinity,
                  height: 44,
                  color: _playbackSpeed == speed
                      ? AppColors.primaryColor.withOpacity(0.3)
                      : Colors.white.withOpacity(0.1),
                  child: Text(
                    '${speed}x',
                    style: AppTextStyles.buttonMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  void _showQualityDialog() {
    final qualities = ['Auto', '720p', '480p', '360p'];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 250,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'جودة الفيديو',
                style: AppTextStyles.titleLarge.copyWith(
                  color: Colors.white,
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 16),
              ...qualities.map((quality) {
                return GlassMorphism.button(
                  onPressed: () {
                    setState(() {
                      _videoQuality = quality;
                    });
                    Navigator.pop(context);
                  },
                  width: double.infinity,
                  height: 44,
                  color: _videoQuality == quality
                      ? AppColors.primaryColor.withOpacity(0.3)
                      : Colors.white.withOpacity(0.1),
                  child: Text(
                    quality,
                    style: AppTextStyles.buttonMedium.copyWith(
                      color: Colors.white,
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }

  void _addNote() {
    final currentTime = _videoController?.value.position ?? Duration.zero;

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'إضافة ملاحظة',
                style: AppTextStyles.titleLarge.copyWith(
                  color: Colors.white,
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'في الدقيقة ${_formatDuration(currentTime)}',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 16),
              GlassMorphism.textField(
                hintText: 'اكتب ملاحظتك هنا...',
                keyboardType: TextInputType.text,
                inputFormatters: [],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () => Navigator.pop(context),
                      height: 44,
                      color: Colors.white.withOpacity(0.2),
                      child: Text(
                        'إلغاء',
                        style: AppTextStyles.buttonMedium.copyWith(
                          color: Colors.white,
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () {
                        // حفظ الملاحظة
                        Navigator.pop(context);
                      },
                      height: 44,
                      color: AppColors.primaryColor,
                      child: Text(
                        'حفظ',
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

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }
}

/// نموذج ملاحظة الفيديو
class VideoNote {
  final String id;
  final Duration timestamp;
  final String content;
  final DateTime createdAt;

  VideoNote({
    required this.id,
    required this.timestamp,
    required this.content,
    required this.createdAt,
  });
}
