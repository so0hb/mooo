/*
 * ملف neumorphism.dart - تأثيرات النيومورفيزم المتقدمة 2025
 * 
 * يحتوي على:
 * - تأثيرات النيومورفيزم الحديثة
 * - ظلال متقدمة ومتطورة
 * - مكونات جاهزة للاستخدام
 * - تصميم ثلاثي الأبعاد
 */

import 'package:flutter/material.dart';
import 'colors.dart';

/// فئة تأثيرات النيومورفيزم
class Neumorphism {
  Neumorphism._();

  /// إنشاء حاوية نيومورفيزم أساسية
  static Widget container({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double borderRadius = 16,
    Color? backgroundColor,
    bool isPressed = false,
    bool isElevated = true,
    double intensity = 1.0,
  }) {
    final bgColor = backgroundColor ?? AppColors.background;

    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: isPressed
            ? _getInsetShadows(bgColor, intensity)
            : isElevated
            ? _getElevatedShadows(bgColor, intensity)
            : _getFlatShadows(bgColor, intensity),
      ),
      child: child,
    );
  }

  /// بطاقة نيومورفيزم
  static Widget card({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double borderRadius = 20,
    VoidCallback? onTap,
    bool isElevated = true,
    double intensity = 1.0,
    Color? color,
  }) {
    Widget cardWidget = container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(20),
      margin: margin,
      borderRadius: borderRadius,
      isElevated: isElevated,
      intensity: intensity,
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: cardWidget);
    }

    return cardWidget;
  }

  /// زر نيومورفيزم
  static Widget button({
    required Widget child,
    required VoidCallback onPressed,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    double borderRadius = 15,
    Color? backgroundColor,
    bool isPressed = false,
    double intensity = 1.0,
  }) {
    return GestureDetector(
      onTapDown: (_) => {},
      onTapUp: (_) => onPressed(),
      onTapCancel: () => {},
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        child: container(
          width: width,
          height: height ?? 50,
          padding:
              padding ??
              const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          borderRadius: borderRadius,
          backgroundColor: backgroundColor,
          isPressed: isPressed,
          intensity: intensity,
          child: Center(child: child),
        ),
      ),
    );
  }

  /// حقل إدخال نيومورفيزم
  static Widget textField({
    required String hintText,
    TextEditingController? controller,
    bool obscureText = false,
    Widget? prefixIcon,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
    double borderRadius = 12,
    double intensity = 0.8,
  }) {
    return container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderRadius: borderRadius,
      isPressed: true,
      intensity: intensity,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.7)),
          prefixIcon: prefixIcon,
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  /// شريط تقدم نيومورفيزم
  static Widget progressBar({
    required double value,
    double? width,
    double height = 8,
    double borderRadius = 4,
    Color? backgroundColor,
    Color? valueColor,
    double intensity = 0.8,
  }) {
    return container(
      width: width,
      height: height,
      borderRadius: borderRadius,
      isPressed: true,
      intensity: intensity,
      backgroundColor: backgroundColor,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: height,
              color: Colors.transparent,
            ),
            FractionallySizedBox(
              widthFactor: value,
              child: Container(
                height: height,
                decoration: BoxDecoration(
                  color: valueColor ?? AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: (valueColor ?? AppColors.primaryColor).withOpacity(
                        0.3,
                      ),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// مفتاح تبديل نيومورفيزم
  static Widget toggle({
    required bool value,
    required ValueChanged<bool> onChanged,
    double width = 60,
    double height = 30,
    Color? activeColor,
    Color? inactiveColor,
    double intensity = 1.0,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: value
              ? (activeColor ?? AppColors.primaryColor).withOpacity(0.3)
              : (inactiveColor ?? AppColors.slate200),
          borderRadius: BorderRadius.circular(height / 2),
          boxShadow: _getInsetShadows(
            value
                ? (activeColor ?? AppColors.primaryColor).withOpacity(0.3)
                : (inactiveColor ?? AppColors.slate200),
            intensity * 0.8,
          ),
        ),
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              left: value ? width - height + 4 : 4,
              top: 4,
              child: Container(
                width: height - 8,
                height: height - 8,
                decoration: BoxDecoration(
                  color: value
                      ? (activeColor ?? AppColors.primaryColor)
                      : AppColors.slate400,
                  borderRadius: BorderRadius.circular((height - 8) / 2),
                  boxShadow: _getElevatedShadows(
                    value
                        ? (activeColor ?? AppColors.primaryColor)
                        : AppColors.slate400,
                    intensity,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// مربع اختيار نيومورفيزم
  static Widget checkbox({
    required bool value,
    required ValueChanged<bool> onChanged,
    double size = 24,
    Color? activeColor,
    Color? checkColor,
    double intensity = 1.0,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: value
              ? (activeColor ?? AppColors.primaryColor)
              : AppColors.background,
          borderRadius: BorderRadius.circular(4),
          boxShadow: value
              ? _getElevatedShadows(
                  activeColor ?? AppColors.primaryColor,
                  intensity,
                )
              : _getInsetShadows(AppColors.background, intensity * 0.8),
        ),
        child: value
            ? Icon(
                Icons.check,
                size: size * 0.7,
                color: checkColor ?? Colors.white,
              )
            : null,
      ),
    );
  }

  /// زر راديو نيومورفيزم
  static Widget radio<T>({
    required T value,
    required T groupValue,
    required ValueChanged<T> onChanged,
    double size = 24,
    Color? activeColor,
    double intensity = 1.0,
  }) {
    final isSelected = value == groupValue;

    return GestureDetector(
      onTap: () => onChanged(value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(size / 2),
          boxShadow: _getInsetShadows(AppColors.background, intensity * 0.8),
        ),
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? size * 0.5 : 0,
            height: isSelected ? size * 0.5 : 0,
            decoration: BoxDecoration(
              color: activeColor ?? AppColors.primaryColor,
              borderRadius: BorderRadius.circular(size / 4),
              boxShadow: isSelected
                  ? _getElevatedShadows(
                      activeColor ?? AppColors.primaryColor,
                      intensity,
                    )
                  : [],
            ),
          ),
        ),
      ),
    );
  }

  /// شريط منزلق نيومورفيزم
  static Widget slider({
    required double value,
    required ValueChanged<double> onChanged,
    double min = 0.0,
    double max = 1.0,
    double? width,
    double height = 40,
    Color? activeColor,
    double intensity = 1.0,
  }) {
    return Container(
      width: width,
      height: height,
      child: SliderTheme(
        data: SliderThemeData(
          trackHeight: 8,
          thumbShape: _NeumorphicSliderThumb(
            enabledThumbRadius: 12,
            color: activeColor ?? AppColors.primaryColor,
            intensity: intensity,
          ),
          trackShape: _NeumorphicSliderTrack(intensity: intensity),
          overlayShape: SliderComponentShape.noOverlay,
          valueIndicatorShape: SliderComponentShape.noThumb,
          showValueIndicator: ShowValueIndicator.never,
        ),
        child: Slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
          activeColor: activeColor ?? AppColors.primaryColor,
          inactiveColor: AppColors.slate200,
        ),
      ),
    );
  }

  // ===== دوال مساعدة خاصة =====

  /// الحصول على ظلال مرتفعة
  static List<BoxShadow> _getElevatedShadows(Color color, double intensity) {
    return [
      BoxShadow(
        color: Colors.white.withOpacity(0.8 * intensity),
        offset: Offset(-4 * intensity, -4 * intensity),
        blurRadius: 8 * intensity,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.15 * intensity),
        offset: Offset(4 * intensity, 4 * intensity),
        blurRadius: 8 * intensity,
        spreadRadius: 0,
      ),
    ];
  }

  /// الحصول على ظلال مسطحة
  static List<BoxShadow> _getFlatShadows(Color color, double intensity) {
    return [
      BoxShadow(
        color: Colors.white.withOpacity(0.6 * intensity),
        offset: Offset(-2 * intensity, -2 * intensity),
        blurRadius: 4 * intensity,
        spreadRadius: 0,
      ),
      BoxShadow(
        color: Colors.black.withOpacity(0.1 * intensity),
        offset: Offset(2 * intensity, 2 * intensity),
        blurRadius: 4 * intensity,
        spreadRadius: 0,
      ),
    ];
  }

  /// الحصول على ظلال داخلية
  static List<BoxShadow> _getInsetShadows(Color color, double intensity) {
    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.2 * intensity),
        offset: Offset(2 * intensity, 2 * intensity),
        blurRadius: 4 * intensity,
        spreadRadius: -1 * intensity,
      ),
      BoxShadow(
        color: Colors.white.withOpacity(0.7 * intensity),
        offset: Offset(-2 * intensity, -2 * intensity),
        blurRadius: 4 * intensity,
        spreadRadius: -1 * intensity,
      ),
    ];
  }
}

/// شكل مخصص لمقبض الشريط المنزلق
class _NeumorphicSliderThumb extends SliderComponentShape {
  final double enabledThumbRadius;
  final Color color;
  final double intensity;

  const _NeumorphicSliderThumb({
    required this.enabledThumbRadius,
    required this.color,
    required this.intensity,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    // رسم الظلال
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2 * intensity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * intensity);

    canvas.drawCircle(
      center + Offset(2 * intensity, 2 * intensity),
      enabledThumbRadius,
      shadowPaint,
    );

    final lightShadowPaint = Paint()
      ..color = Colors.white.withOpacity(0.8 * intensity)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * intensity);

    canvas.drawCircle(
      center + Offset(-2 * intensity, -2 * intensity),
      enabledThumbRadius,
      lightShadowPaint,
    );

    // رسم المقبض
    final thumbPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, enabledThumbRadius, thumbPaint);
  }
}

/// شكل مخصص لمسار الشريط المنزلق
class _NeumorphicSliderTrack extends SliderTrackShape {
  final double intensity;

  const _NeumorphicSliderTrack({required this.intensity});

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight!;
    final double trackLeft = offset.dx;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
    double additionalActiveTrackHeight = 2,
  }) {
    final Rect trackRect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
      isEnabled: isEnabled,
      isDiscrete: isDiscrete,
    );

    final Canvas canvas = context.canvas;
    final double trackRadius = trackRect.height / 2;

    // رسم المسار مع تأثير نيومورفيزم
    final trackPaint = Paint()
      ..color = AppColors.slate200
      ..style = PaintingStyle.fill;

    final RRect trackRRect = RRect.fromRectAndRadius(
      trackRect,
      Radius.circular(trackRadius),
    );

    canvas.drawRRect(trackRRect, trackPaint);

    // رسم الجزء النشط
    final Rect activeTrackRect = Rect.fromLTRB(
      trackRect.left,
      trackRect.top,
      thumbCenter.dx,
      trackRect.bottom,
    );

    final activeTrackPaint = Paint()
      ..color = sliderTheme.activeTrackColor!
      ..style = PaintingStyle.fill;

    final RRect activeTrackRRect = RRect.fromRectAndRadius(
      activeTrackRect,
      Radius.circular(trackRadius),
    );

    canvas.drawRRect(activeTrackRRect, activeTrackPaint);
  }
}
