/*
 * ملف colors.dart - نظام الألوان العصري 2025
 * 
 * تصميم متطور يتماشى مع أحدث اتجاهات التصميم:
 * - نيومورفيزم (Neumorphism)
 * - جلاس مورفيزم (Glassmorphism) 
 * - تدرجات حديثة ومتطورة
 * - ألوان متناسقة ومريحة للعين
 * - دعم الوضع المظلم
 */

import 'package:flutter/material.dart';

/// نظام الألوان العصري 2025 - تصميم متطور وجذاب
class AppColors {
  AppColors._(); // منع إنشاء كائن من هذا الكلاس

  // ===== الألوان الأساسية - نيومورفيزم وجلاس مورفيزم =====

  /// اللون الأساسي - Indigo Modern
  static const Color primaryColor = Color(0xFF6366F1);
  static const Color primary = Color(0xFF6366F1); // Alias for primaryColor
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primaryUltraLight = Color(0xFFEEF2FF);

  /// اللون الثانوي - Cyan Fresh
  static const Color secondaryColor = Color(0xFF06B6D4);
  static const Color secondaryLight = Color(0xFF67E8F9);
  static const Color secondaryDark = Color(0xFF0891B2);

  /// لون التمييز - Pink Vibrant
  static const Color accentColor = Color(0xFFEC4899);
  static const Color accentLight = Color(0xFFF472B6);
  static const Color accentDark = Color(0xFFDB2777);

  // ===== ألوان الحالات - تصميم 2025 =====

  /// النجاح - Emerald
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color successDark = Color(0xFF059669);
  static const Color successBg = Color(0xFFECFDF5);

  /// التحذير - Amber
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningDark = Color(0xFFD97706);
  static const Color warningBg = Color(0xFFFEF3C7);

  /// الخطأ - Red Modern
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFDC2626);
  static const Color errorBg = Color(0xFFFEF2F2);

  /// المعلومات - Blue
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFF60A5FA);
  static const Color infoDark = Color(0xFF2563EB);
  static const Color infoBg = Color(0xFFEFF6FF);

  // ===== النصوص - تباين محسن =====

  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF475569); // Slate 600
  static const Color textTertiary = Color(0xFF94A3B8); // Slate 400
  static const Color textHint = Color(0xFFCBD5E1); // Slate 300
  static const Color textDisabled = Color(0xFFE2E8F0); // Slate 200
  static const Color textOnDark = Color(0xFFF8FAFC); // Slate 50

  // ===== الخلفيات - تدرجات عصرية =====

  static const Color background = Color(0xFFFAFAFC); // Ultra Light
  static const Color backgroundSecondary = Color(0xFFF1F5F9); // Slate 100
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF8FAFC);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color modalBackground = Color(0xFFFEFEFE);

  // ===== الحدود والفواصل =====

  static const Color border = Color(0xFFE2E8F0); // Slate 200
  static const Color borderLight = Color(0xFFF1F5F9); // Slate 100
  static const Color borderDark = Color(0xFFCBD5E1); // Slate 300
  static const Color divider = Color(0xFFE2E8F0);

  // ===== الظلال والتأثيرات =====

  static const Color shadow = Color(0x1A000000); // 10% Black
  static const Color shadowLight = Color(0x0D000000); // 5% Black
  static const Color shadowDark = Color(0x26000000); // 15% Black
  static const Color shadowMedium = Color(0x1F000000); // 12% Black

  // ===== الألوان الرمادية المتدرجة - نظام Tailwind =====

  static const Color slate50 = Color(0xFFF8FAFC);
  static const Color slate100 = Color(0xFFF1F5F9);
  static const Color slate200 = Color(0xFFE2E8F0);
  static const Color slate300 = Color(0xFFCBD5E1);
  static const Color slate400 = Color(0xFF94A3B8);
  static const Color slate500 = Color(0xFF64748B);
  static const Color slate600 = Color(0xFF475569);
  static const Color slate700 = Color(0xFF334155);
  static const Color slate800 = Color(0xFF1E293B);
  static const Color slate900 = Color(0xFF0F172A);

  // ===== ألوان إضافية مطلوبة =====

  /// اللون الرمادي
  static const Color grey = Color(0xFF6B7280);

  /// لون النص الفاتح
  static const Color textLight = Color(0xFF9CA3AF);

  // ===== ألوان الأقسام - هوية بصرية مميزة =====

  /// قسم التعليم - Violet
  static const Color educationPrimary = Color(0xFF8B5CF6);
  static const Color educationSecondary = Color(0xFFA78BFA);
  static const Color educationBg = Color(0xFFF5F3FF);

  /// قسم المواعيد - Cyan
  static const Color appointmentPrimary = Color(0xFF06B6D4);
  static const Color appointmentSecondary = Color(0xFF67E8F9);
  static const Color appointmentBg = Color(0xFFECFEFF);

  /// قسم المهام - Emerald
  static const Color taskPrimary = Color(0xFF10B981);
  static const Color taskSecondary = Color(0xFF34D399);
  static const Color taskBg = Color(0xFFECFDF5);

  // ===== الوضع المظلم =====

  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkCardBackground = Color(0xFF334155);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkBorder = Color(0xFF475569);

  // ===== ألوان خاصة بالمحافظ اليمنية =====

  static const Color yemenWalletPrimary = Color(0xFF1B5E20); // أخضر يمني
  static const Color yemenWalletSecondary = Color(0xFF4CAF50);
  static const Color yemenWalletAccent = Color(0xFFFF6B35); // برتقالي يمني

  /// ألوان محددة للمحافظ
  static const Color jeebColor = Color(0xFF2E7D32); // أخضر جيب
  static const Color alkremiColor = Color(0xFF1565C0); // أزرق الكريمي
  static const Color jawaliColor = Color(0xFFE65100);

  static const Color accent = Color(0xFFEC4899); // Pink Vibrant

  static LinearGradient get primaryGradient => AppGradients.primaryGradient;

  static Color get grey300 => AppColors.slate300;

  static LinearGradient get secondaryGradient => AppGradients.secondaryGradient;

  static Color get appointmentColor => AppColors.appointmentPrimary;

  static LinearGradient get appointmentGradient =>
      AppGradients.appointmentGradient;

  static Color get educationColor => AppColors.educationPrimary;

  static Color get taskColor => AppColors.jawaliColor;

  static Color get secondary => AppColors.secondaryColor; // برتقالي جوالي

  // ===== دوال مساعدة =====

  /// الحصول على لون بشفافية معينة
  static Color withOpacity(Color color, double opacity) {
    return color.withValues(alpha: opacity);
  }

  /// تفتيح لون
  static Color lighten(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness(
      (hsl.lightness + amount).clamp(0.0, 1.0),
    );
    return hslLight.toColor();
  }

  /// تغميق لون
  static Color darken(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
}

/// فئة التدرجات المتقدمة - تصميم 2025
class AppGradients {
  AppGradients._();

  // ===== التدرجات الأساسية =====

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [AppColors.primaryColor, AppColors.primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [AppColors.secondaryColor, AppColors.secondaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [AppColors.accentColor, AppColors.accentDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ===== تدرجات الخلفية =====

  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [AppColors.background, AppColors.backgroundSecondary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ===== تدرجات الأقسام =====

  static const LinearGradient educationGradient = LinearGradient(
    colors: [AppColors.educationPrimary, AppColors.educationSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient appointmentGradient = LinearGradient(
    colors: [AppColors.appointmentPrimary, AppColors.appointmentSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient taskGradient = LinearGradient(
    colors: [AppColors.taskPrimary, AppColors.taskSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ===== تدرجات جلاس مورفيزم =====

  static const LinearGradient glassMorphismGradient = LinearGradient(
    colors: [Color(0x40FFFFFF), Color(0x20FFFFFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGlassMorphismGradient = LinearGradient(
    colors: [Color(0x40000000), Color(0x20000000)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ===== تدرجات نيومورفيزم =====

  static const LinearGradient neomorphismLight = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF5F5F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient neomorphismDark = LinearGradient(
    colors: [Color(0xFF2D3748), Color(0xFF1A202C)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ===== تدرجات متحركة للأزرار =====

  static const LinearGradient buttonPrimary = LinearGradient(
    colors: [AppColors.primaryColor, AppColors.primaryDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient buttonSecondary = LinearGradient(
    colors: [AppColors.secondaryColor, AppColors.secondaryDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient buttonSuccess = LinearGradient(
    colors: [AppColors.success, AppColors.successDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // ===== تدرجات خلفية متقدمة =====

  static const LinearGradient meshGradient1 = LinearGradient(
    colors: [
      AppColors.primaryColor,
      AppColors.educationPrimary,
      AppColors.accentColor,
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient meshGradient2 = LinearGradient(
    colors: [
      AppColors.secondaryColor,
      AppColors.info,
      AppColors.educationPrimary,
    ],
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
  );

  // ===== تدرجات المحافظ اليمنية =====

  static const LinearGradient yemenWalletGradient = LinearGradient(
    colors: [AppColors.yemenWalletPrimary, AppColors.yemenWalletSecondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
