/*
 * ملف glass_morphism.dart - تأثيرات الجلاس مورفيزم المتقدمة 2025
 * 
 * يحتوي على:
 * - تأثيرات الزجاج الضبابي
 * - خلفيات شفافة متقدمة
 * - تأثيرات النيون والإضاءة
 * - مكونات جلاس مورفيزم جاهزة للاستخدام
 */

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/src/services/text_formatter.dart';
import 'colors.dart';

/// فئة تأثيرات الجلاس مورفيزم
class GlassMorphism {
  GlassMorphism._();

  /// إنشاء حاوية جلاس مورفيزم أساسية
  static Widget container({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double borderRadius = 16,
    double blur = 10,
    double opacity = 0.1,
    Color? color,
    Border? border,
    List<BoxShadow>? shadows,
  }) {
    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border:
            border ??
            Border.all(color: Colors.white.withOpacity(0.2), width: 1),
        boxShadow:
            shadows ??
            [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: (color ?? Colors.white).withOpacity(opacity),
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  /// بطاقة جلاس مورفيزم متقدمة
  static Widget card({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
    double borderRadius = 20,
    VoidCallback? onTap,
    bool elevated = true,
  }) {
    Widget cardWidget = container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(20),
      margin: margin,
      borderRadius: borderRadius,
      blur: 15,
      opacity: 0.15,
      color: Colors.white,
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
      shadows: elevated
          ? [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                blurRadius: 5,
                offset: const Offset(-5, -5),
              ),
            ]
          : null,
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: cardWidget);
    }

    return cardWidget;
  }

  /// زر جلاس مورفيزم
  static Widget button({
    required Widget child,
    required VoidCallback onPressed,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    double borderRadius = 15,
    Color? color,
    bool isPrimary = true,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: container(
        width: width,
        height: height ?? 50,
        padding:
            padding ?? const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        borderRadius: borderRadius,
        blur: 20,
        opacity: 0.2,
        color: color ?? (isPrimary ? AppColors.primaryColor : Colors.white),
        border: Border.all(
          color: (color ?? (isPrimary ? AppColors.primaryColor : Colors.white))
              .withOpacity(0.4),
          width: 1.5,
        ),
        shadows: [
          BoxShadow(
            color: (color ?? AppColors.primaryColor).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        child: Center(child: child),
      ),
    );
  }

  /// شريط تطبيق جلاس مورفيزم
  static PreferredSizeWidget appBar({
    required String title,
    List<Widget>? actions,
    Widget? leading,
    bool centerTitle = true,
    double elevation = 0,
  }) {
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AppBar(
            title: Text(title),
            actions: actions,
            leading: leading,
            centerTitle: centerTitle,
            elevation: elevation,
            backgroundColor: Colors.white.withOpacity(0.1),
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.white.withOpacity(0.2),
                    Colors.white.withOpacity(0.1),
                  ],
                ),
                border: Border(
                  bottom: BorderSide(
                    color: Colors.white.withOpacity(0.2),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// شريط سفلي جلاس مورفيزم
  static Widget bottomNavigationBar({
    required List<BottomNavigationBarItem> items,
    required int currentIndex,
    required ValueChanged<int> onTap,
  }) {
    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            border: Border(
              top: BorderSide(color: Colors.white.withOpacity(0.2), width: 1),
            ),
          ),
          child: BottomNavigationBar(
            items: items,
            currentIndex: currentIndex,
            onTap: onTap,
            backgroundColor: Colors.transparent,
            elevation: 0,
            selectedItemColor: AppColors.primaryColor,
            unselectedItemColor: AppColors.textSecondary,
            type: BottomNavigationBarType.fixed,
          ),
        ),
      ),
    );
  }

  /// حقل إدخال جلاس مورفيزم
  static Widget textField({
    required String hintText,
    TextEditingController? controller,
    bool obscureText = false,
    Widget? prefixIcon,
    Widget? suffixIcon,
    ValueChanged<String>? onChanged,
    double borderRadius = 12,
    required TextInputType keyboardType,
    required List<TextInputFormatter> inputFormatters,
  }) {
    return container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderRadius: borderRadius,
      blur: 10,
      opacity: 0.1,
      color: Colors.white,
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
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

  /// قائمة منسدلة جلاس مورفيزم
  static Widget dropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    String? hint,
    double borderRadius = 12,
  }) {
    return container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      borderRadius: borderRadius,
      blur: 10,
      opacity: 0.1,
      color: Colors.white,
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      child: DropdownButton<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        hint: hint != null ? Text(hint) : null,
        isExpanded: true,
        underline: const SizedBox(),
        dropdownColor: Colors.white.withOpacity(0.9),
      ),
    );
  }

  /// مربع حوار جلاس مورفيزم
  static Widget dialog({
    required Widget child,
    double? width,
    double? height,
    double borderRadius = 20,
  }) {
    return Center(
      child: container(
        width: width,
        height: height,
        padding: const EdgeInsets.all(24),
        borderRadius: borderRadius,
        blur: 20,
        opacity: 0.15,
        color: Colors.white,
        border: Border.all(color: Colors.white.withOpacity(0.4), width: 2),
        shadows: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
        child: child,
      ),
    );
  }

  /// شريط تقدم جلاس مورفيزم
  static Widget progressBar({
    required double value,
    double? width,
    double height = 8,
    double borderRadius = 4,
    Color? backgroundColor,
    Color? valueColor,
  }) {
    return container(
      width: width,
      height: height,
      borderRadius: borderRadius,
      blur: 5,
      opacity: 0.1,
      color: backgroundColor ?? Colors.grey,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: LinearProgressIndicator(
          value: value,
          backgroundColor: Colors.transparent,
          valueColor: AlwaysStoppedAnimation<Color>(
            valueColor ?? AppColors.primaryColor,
          ),
        ),
      ),
    );
  }

  /// مؤشر تحميل جلاس مورفيزم
  static Widget loadingIndicator({double size = 50, Color? color}) {
    return container(
      width: size,
      height: size,
      borderRadius: size / 2,
      blur: 10,
      opacity: 0.1,
      color: Colors.white,
      border: Border.all(color: Colors.white.withOpacity(0.3), width: 1),
      child: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(
            color ?? AppColors.primaryColor,
          ),
          strokeWidth: 2,
        ),
      ),
    );
  }

  /// شارة إشعار جلاس مورفيزم
  static Widget badge({
    required Widget child,
    required String text,
    Color? backgroundColor,
    Color? textColor,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          right: -8,
          top: -8,
          child: container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            borderRadius: 10,
            blur: 5,
            opacity: 0.9,
            color: backgroundColor ?? AppColors.error,
            border: Border.all(color: Colors.white.withOpacity(0.5), width: 1),
            child: Text(
              text,
              style: TextStyle(
                color: textColor ?? Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// فئة تأثيرات النيون
class NeonEffects {
  NeonEffects._();

  /// نص بتأثير النيون
  static Widget text({
    required String text,
    required TextStyle style,
    Color? glowColor,
    double blurRadius = 10,
  }) {
    return Stack(
      children: [
        // الظل المتوهج
        Text(
          text,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = (glowColor ?? AppColors.primaryColor).withOpacity(0.5),
            shadows: [
              Shadow(
                color: glowColor ?? AppColors.primaryColor,
                blurRadius: blurRadius,
              ),
              Shadow(
                color: glowColor ?? AppColors.primaryColor,
                blurRadius: blurRadius * 2,
              ),
            ],
          ),
        ),
        // النص الأساسي
        Text(text, style: style),
      ],
    );
  }

  /// حاوية بتأثير النيون
  static Widget container({
    required Widget child,
    double? width,
    double? height,
    EdgeInsetsGeometry? padding,
    double borderRadius = 12,
    Color? glowColor,
    double glowIntensity = 1.0,
  }) {
    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: glowColor ?? AppColors.primaryColor,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (glowColor ?? AppColors.primaryColor).withOpacity(
              0.3 * glowIntensity,
            ),
            blurRadius: 10 * glowIntensity,
            spreadRadius: 2 * glowIntensity,
          ),
          BoxShadow(
            color: (glowColor ?? AppColors.primaryColor).withOpacity(
              0.1 * glowIntensity,
            ),
            blurRadius: 20 * glowIntensity,
            spreadRadius: 5 * glowIntensity,
          ),
        ],
      ),
      child: child,
    );
  }

  /// زر بتأثير النيون
  static Widget button({
    required Widget child,
    required VoidCallback onPressed,
    double? width,
    double? height,
    Color? glowColor,
    double glowIntensity = 1.0,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: container(
        width: width,
        height: height ?? 50,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        glowColor: glowColor,
        glowIntensity: glowIntensity,
        child: Center(child: child),
      ),
    );
  }
}
