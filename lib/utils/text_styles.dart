/*
 * ملف text_styles.dart - أنماط النصوص العصرية 2025
 * 
 * يحتوي على:
 * - أنماط نصوص حديثة ومتطورة
 * - خطوط عصرية مع Google Fonts
 * - تأثيرات نصية متقدمة
 * - أنماط متجاوبة مع الشاشات المختلفة
 * - دعم كامل للغة العربية
 */

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'colors.dart';

/// فئة أنماط النصوص العصرية
class AppTextStyles {
  AppTextStyles._();

  // ===== الخطوط الأساسية =====

  /// خط عربي حديث - Tajawal
  static String get arabicFont => 'Tajawal';

  /// خط إنجليزي حديث - Poppins
  static String get englishFont => 'Poppins';

  // ===== أنماط العناوين الرئيسية =====

  /// عنوان كبير جداً - للصفحات الرئيسية
  static TextStyle get displayLarge => GoogleFonts.poppins(
    fontSize: 48,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.1,
    letterSpacing: -1.5,
  );

  /// عنوان كبير - للأقسام المهمة
  static TextStyle get displayMedium => GoogleFonts.poppins(
    fontSize: 36,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.2,
    letterSpacing: -1.0,
  );

  /// عنوان متوسط - للعناوين الفرعية
  static TextStyle get displaySmall => GoogleFonts.poppins(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: -0.5,
  );

  // ===== أنماط العناوين العادية =====

  /// عنوان كبير
  static TextStyle get headlineLarge => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: 0,
  );

  /// عنوان متوسط
  static TextStyle get headlineMedium => GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
    letterSpacing: 0.15,
  );

  /// عنوان صغير
  static TextStyle get headlineSmall => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
    letterSpacing: 0.15,
  );

  // ===== أنماط العناوين الفرعية =====

  /// عنوان فرعي كبير
  static TextStyle get titleLarge => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.5,
    letterSpacing: 0.15,
  );

  /// عنوان فرعي متوسط
  static TextStyle get titleMedium => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.5,
    letterSpacing: 0.1,
  );

  /// عنوان فرعي صغير
  static TextStyle get titleSmall => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.4,
    letterSpacing: 0.1,
  );

  // ===== أنماط عناوين إضافية =====

  /// عنوان صغير
  static TextStyle get headingSmall => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // ===== أنماط النصوص العادية =====

  /// نص كبير - للمحتوى المهم
  static TextStyle get bodyLarge => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.6,
    letterSpacing: 0.5,
  );

  /// نص متوسط - للمحتوى العادي
  static TextStyle get bodyMedium => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.5,
    letterSpacing: 0.25,
  );

  /// نص صغير - للتفاصيل
  static TextStyle get bodySmall => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
    height: 1.4,
    letterSpacing: 0.4,
  );

  // ===== أنماط التسميات والأزرار =====

  /// تسمية كبيرة - للأزرار المهمة
  static TextStyle get labelLarge => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.4,
    letterSpacing: 0.1,
  );

  /// تسمية متوسطة - للأزرار العادية
  static TextStyle get labelMedium => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.3,
    letterSpacing: 0.5,
  );

  /// تسمية صغيرة - للعناصر الصغيرة
  static TextStyle get labelSmall => GoogleFonts.poppins(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.2,
    letterSpacing: 0.5,
  );

  // ===== أنماط خاصة بالأزرار =====

  /// زر أساسي كبير
  static TextStyle get buttonLarge => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.5,
  );

  /// زر أساسي متوسط
  static TextStyle get buttonMedium => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.25,
  );

  /// زر أساسي صغير
  static TextStyle get buttonSmall => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.25,
  );

  // ===== أنماط خاصة =====

  /// نص توضيحي
  static TextStyle get caption => GoogleFonts.poppins(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.textTertiary,
    height: 1.3,
    letterSpacing: 0.4,
    fontStyle: FontStyle.italic,
  );

  /// نص علوي صغير
  static TextStyle get overline => GoogleFonts.poppins(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
    height: 1.6,
    letterSpacing: 1.5,
  );

  /// نص أحادي المسافة - للأكواد
  static TextStyle get monospace => GoogleFonts.robotoMono(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.4,
    letterSpacing: 0,
  );

  // ===== أنماط عربية خاصة =====

  /// عنوان عربي كبير
  static TextStyle get arabicDisplayLarge => TextStyle(
    fontFamily: arabicFont,
    fontSize: 48,
    fontWeight: FontWeight.w800,
    color: AppColors.textPrimary,
    height: 1.2,
  );

  /// عنوان عربي متوسط
  static TextStyle get arabicHeadlineLarge => TextStyle(
    fontFamily: arabicFont,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  /// نص عربي عادي
  static TextStyle get arabicBodyLarge => TextStyle(
    fontFamily: arabicFont,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
    height: 1.6,
  );

  /// زر عربي
  static TextStyle get arabicButtonLarge => TextStyle(
    fontFamily: arabicFont,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
  );

  // ===== أنماط إضافية مطلوبة =====

  /// عنوان شريط التطبيق
  static TextStyle get appBarTitle => GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
  );

  /// نمط الزر العام
  static TextStyle get button => GoogleFonts.poppins(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
  );

  // ===== أنماط عناوين إضافية =====

  /// عنوان من الدرجة الثانية
  static TextStyle get heading2 => GoogleFonts.poppins(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  /// عنوان من الدرجة الثالثة
  static TextStyle get heading3 => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: AppColors.textPrimary,
    height: 1.4,
  );

  // ===== أنماط متدرجة الألوان =====

  /// نص بتدرج أساسي
  static TextStyle get gradientPrimary => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    foreground: Paint()
      ..shader = AppGradients.primaryGradient.createShader(
        const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
      ),
  );

  /// نص بتدرج ثانوي
  static TextStyle get gradientSecondary => GoogleFonts.poppins(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.2,
    foreground: Paint()
      ..shader = AppGradients.secondaryGradient.createShader(
        const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
      ),
  );

  // ===== أنماط بظلال =====

  /// نص بظل ناعم
  static TextStyle get shadowSoft => GoogleFonts.poppins(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    shadows: [
      Shadow(
        color: AppColors.shadow,
        offset: const Offset(0, 2),
        blurRadius: 4,
      ),
    ],
  );

  /// نص بظل قوي
  static TextStyle get shadowStrong => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: Colors.white,
    shadows: [
      Shadow(
        color: Colors.black.withOpacity(0.5),
        offset: const Offset(0, 4),
        blurRadius: 8,
      ),
    ],
  );

  // ===== أنماط للحالات المختلفة =====

  /// نص نجاح
  static TextStyle get success => bodyMedium.copyWith(
    color: AppColors.success,
    fontWeight: FontWeight.w500,
  );

  /// نص خطأ
  static TextStyle get error =>
      bodyMedium.copyWith(color: AppColors.error, fontWeight: FontWeight.w500);

  /// نص تحذير
  static TextStyle get warning => bodyMedium.copyWith(
    color: AppColors.warning,
    fontWeight: FontWeight.w500,
  );

  /// نص معلومات
  static TextStyle get info =>
      bodyMedium.copyWith(color: AppColors.info, fontWeight: FontWeight.w500);

  // ===== أنماط خاصة بالأقسام =====

  /// نص قسم التعليم
  static TextStyle get education => titleLarge.copyWith(
    color: AppColors.educationPrimary,
    fontWeight: FontWeight.w600,
  );

  /// نص قسم المواعيد
  static TextStyle get appointment => titleLarge.copyWith(
    color: AppColors.appointmentPrimary,
    fontWeight: FontWeight.w600,
  );

  /// نص قسم المهام
  static TextStyle get task => titleLarge.copyWith(
    color: AppColors.taskPrimary,
    fontWeight: FontWeight.w600,
  );

  // ===== ثيم النصوص للـ MaterialApp =====

  /// ثيم النصوص الكامل للتطبيق
  static TextTheme get textTheme => TextTheme(
    // العناوين الكبيرة
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,

    // العناوين العادية
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,

    // العناوين الفرعية
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,

    // النصوص العادية
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,

    // التسميات
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );

  static TextStyle get link => GoogleFonts.poppins(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: AppColors.primary,
    height: 1.4,
    decoration: TextDecoration.underline,
  );

  /// عنوان كبير
  static TextStyle get heading1 => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  static TextStyle get headingLarge => GoogleFonts.poppins(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
    height: 1.3,
  );

  // ===== دوال مساعدة =====

  /// إنشاء نمط نص مخصص
  static TextStyle custom({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    String? fontFamily,
    FontStyle? fontStyle,
    List<Shadow>? shadows,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize ?? 14,
      fontWeight: fontWeight ?? FontWeight.w400,
      color: color ?? AppColors.textPrimary,
      height: height ?? 1.4,
      letterSpacing: letterSpacing ?? 0.25,
      fontStyle: fontStyle ?? FontStyle.normal,
      shadows: shadows,
      decoration: decoration,
    );
  }

  /// تطبيق نمط نص على نص عربي
  static TextStyle applyArabicFont(TextStyle style) {
    return style.copyWith(fontFamily: arabicFont);
  }

  /// الحصول على نمط نص متجاوب حسب حجم الشاشة
  static TextStyle responsive({
    required BuildContext context,
    required TextStyle baseStyle,
    double? mobileScale,
    double? tabletScale,
    double? desktopScale,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    double scale = 1.0;

    if (screenWidth < 600) {
      scale = mobileScale ?? 0.9;
    } else if (screenWidth < 1200) {
      scale = tabletScale ?? 1.0;
    } else {
      scale = desktopScale ?? 1.1;
    }

    return baseStyle.copyWith(fontSize: (baseStyle.fontSize ?? 14) * scale);
  }

  /// تطبيق تأثير النيون على النص
  static TextStyle applyNeonEffect({
    required TextStyle baseStyle,
    Color? glowColor,
    double? blurRadius,
  }) {
    return baseStyle.copyWith(
      shadows: [
        Shadow(
          color: glowColor ?? AppColors.primaryColor,
          blurRadius: blurRadius ?? 10,
        ),
        Shadow(
          color: (glowColor ?? AppColors.primaryColor).withOpacity(0.5),
          blurRadius: (blurRadius ?? 10) * 2,
        ),
      ],
    );
  }

  /// إنشاء نمط نص بلون مخصص
  static TextStyle withColor(TextStyle baseStyle, Color color) {
    return baseStyle.copyWith(color: color);
  }

  /// إنشاء نمط نص بحجم خط مخصص
  static TextStyle withFontSize(TextStyle baseStyle, double fontSize) {
    return baseStyle.copyWith(fontSize: fontSize);
  }

  /// إنشاء نمط نص بوزن خط مخصص
  static TextStyle withFontWeight(TextStyle baseStyle, FontWeight fontWeight) {
    return baseStyle.copyWith(fontWeight: fontWeight);
  }

  /// إنشاء نمط نص بشفافية مخصصة
  static TextStyle withOpacity(TextStyle baseStyle, double opacity) {
    return baseStyle.copyWith(
      color: baseStyle.color?.withValues(alpha: opacity),
    );
  }

  /// إنشاء نمط نص بتزيين مخصص
  static TextStyle withDecoration(
    TextStyle baseStyle,
    TextDecoration decoration,
  ) {
    return baseStyle.copyWith(decoration: decoration);
  }
}
