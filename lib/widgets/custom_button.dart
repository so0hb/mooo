/*
 * ملف custom_button.dart - ويدجت الزر المخصص
 * 
 * ماذا يفعل هذا الويدجت:
 * 1. يوفر زر مخصص بتصميم موحد للتطبيق
 * 2. يدعم التدرجات اللونية والألوان الصلبة
 * 3. يحتوي على حالات مختلفة (عادي، تحميل، معطل)
 * 4. يدعم الأيقونات والنصوص
 * 5. يحتوي على رسوم متحركة عند الضغط
 * 6. قابل للتخصيص بالكامل
 */

import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/text_styles.dart';
import '../utils/constants.dart';

/*
 * كلاس CustomButton - الزر المخصص
 */
class CustomButton extends StatefulWidget {
  /// النص المعروض على الزر
  final String text;
  
  /// دالة تستدعى عند الضغط على الزر
  final VoidCallback? onPressed;
  
  /// اللون الخلفي للزر (اختياري)
  final Color? backgroundColor;
  
  /// لون النص (اختياري)
  final Color? textColor;
  
  /// التدرج اللوني للخلفية (اختياري)
  final Gradient? gradient;
  
  /// الأيقونة المعروضة (اختياري)
  final IconData? icon;
  
  /// موضع الأيقونة (يسار أو يمين النص)
  final IconPosition iconPosition;
  
  /// حالة التحميل
  final bool isLoading;
  
  /// عرض الزر
  final double? width;
  
  /// ارتفاع الزر
  final double? height;
  
  /// نصف قطر الحواف
  final double? borderRadius;
  
  /// الارتفاع (الظل)
  final double? elevation;
  
  /// نمط النص المخصص
  final TextStyle? textStyle;
  
  /// الحشو الداخلي
  final EdgeInsetsGeometry? padding;
  
  /// لون الحدود
  final Color? borderColor;
  
  /// عرض الحدود
  final double? borderWidth;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.gradient,
    this.icon,
    this.iconPosition = IconPosition.left,
    this.isLoading = false,
    this.width,
    this.height,
    this.borderRadius,
    this.elevation,
    this.textStyle,
    this.padding,
    this.borderColor,
    this.borderWidth,
  });

  @override
  State<CustomButton> createState() => _CustomButtonState();
}

/*
 * تعداد موضع الأيقونة
 */
enum IconPosition { left, right }

/*
 * كلاس _CustomButtonState - حالة الزر المخصص
 */
class _CustomButtonState extends State<CustomButton>
    with SingleTickerProviderStateMixin {
  
  // ===== المتغيرات =====
  
  /// متحكم الرسوم المتحركة للضغط
  late AnimationController _animationController;
  
  /// رسم متحرك لتكبير الزر عند الضغط
  late Animation<double> _scaleAnimation;
  
  /// حالة الضغط على الزر
  bool _isPressed = false;

  /*
   * دالة initState - تستدعى عند إنشاء الويدجت
   */
  @override
  void initState() {
    super.initState();
    _initializeAnimation(); // إعداد الرسوم المتحركة
  }

  /*
   * دالة _initializeAnimation - إعداد الرسوم المتحركة
   */
  void _initializeAnimation() {
    // إعداد متحكم الرسوم المتحركة
    _animationController = AnimationController(
      duration: AppConstants.animationDurationXShort,
      vsync: this,
    );

    // إعداد رسم متحرك للتكبير
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  /*
   * دالة _onTapDown - تستدعى عند بداية الضغط
   */
  void _onTapDown(TapDownDetails details) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() {
        _isPressed = true;
      });
      _animationController.forward();
    }
  }

  /*
   * دالة _onTapUp - تستدعى عند انتهاء الضغط
   */
  void _onTapUp(TapUpDetails details) {
    _resetPressState();
  }

  /*
   * دالة _onTapCancel - تستدعى عند إلغاء الضغط
   */
  void _onTapCancel() {
    _resetPressState();
  }

  /*
   * دالة _resetPressState - إعادة تعيين حالة الضغط
   */
  void _resetPressState() {
    if (_isPressed) {
      setState(() {
        _isPressed = false;
      });
      _animationController.reverse();
    }
  }

  /*
   * دالة _handleTap - معالجة الضغط على الزر
   */
  void _handleTap() {
    if (widget.onPressed != null && !widget.isLoading) {
      // إضافة تأثير اهتزاز خفيف
      // HapticFeedback.lightImpact();
      
      // استدعاء دالة الضغط
      widget.onPressed!();
    }
  }

  /*
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الويدجت
   */
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTapDown: _onTapDown,
            onTapUp: _onTapUp,
            onTapCancel: _onTapCancel,
            onTap: _handleTap,
            child: Container(
              width: widget.width,
              height: widget.height ?? AppConstants.buttonHeight,
              padding: widget.padding ?? const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingLarge,
                vertical: AppConstants.spacingMedium,
              ),
              decoration: _buildDecoration(),
              child: _buildContent(),
            ),
          ),
        );
      },
    );
  }

  /*
   * دالة _buildDecoration - بناء تزيين الزر
   */
  BoxDecoration _buildDecoration() {
    // تحديد اللون الخلفي
    Color? backgroundColor = widget.backgroundColor;
    if (backgroundColor == null && widget.gradient == null) {
      backgroundColor = AppColors.primaryColor;
    }

    // تطبيق تأثير التعتيم عند التعطيل
    if (widget.onPressed == null || widget.isLoading) {
      backgroundColor = backgroundColor?.withOpacity(0.6);
    }

    return BoxDecoration(
      color: widget.gradient == null ? backgroundColor : null,
      gradient: widget.gradient,
      borderRadius: BorderRadius.circular(
        widget.borderRadius ?? AppConstants.radiusLarge,
      ),
      border: widget.borderColor != null
          ? Border.all(
              color: widget.borderColor!,
              width: widget.borderWidth ?? 1.0,
            )
          : null,
      boxShadow: [
        if (widget.elevation != null && widget.elevation! > 0)
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: widget.elevation! * 2,
            offset: Offset(0, widget.elevation!),
          ),
      ],
    );
  }

  /*
   * دالة _buildContent - بناء محتوى الزر
   */
  Widget _buildContent() {
    // تحديد لون النص
    Color textColor = widget.textColor ?? Colors.white;
    if (widget.onPressed == null || widget.isLoading) {
      textColor = textColor.withOpacity(0.7);
    }

    // تحديد نمط النص
    TextStyle textStyle = widget.textStyle ?? AppTextStyles.button;
    textStyle = textStyle.copyWith(color: textColor);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        // عرض الأيقونة على اليسار إذا كانت موجودة
        if (widget.icon != null && widget.iconPosition == IconPosition.left) ...[
          _buildIcon(textColor),
          const SizedBox(width: AppConstants.spacingSmall),
        ],
        
        // عرض النص أو مؤشر التحميل
        if (widget.isLoading) ...[
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          ),
          const SizedBox(width: AppConstants.spacingSmall),
          Text(
            'جاري التحميل...',
            style: textStyle,
          ),
        ] else ...[
          Text(
            widget.text,
            style: textStyle,
            textAlign: TextAlign.center,
          ),
        ],
        
        // عرض الأيقونة على اليمين إذا كانت موجودة
        if (widget.icon != null && widget.iconPosition == IconPosition.right) ...[
          const SizedBox(width: AppConstants.spacingSmall),
          _buildIcon(textColor),
        ],
      ],
    );
  }

  /*
   * دالة _buildIcon - بناء الأيقونة
   */
  Widget _buildIcon(Color color) {
    return Icon(
      widget.icon,
      color: color,
      size: AppConstants.iconSizeSmall,
    );
  }
}

/*
 * كلاس CustomIconButton - زر أيقونة مخصص
 */
class CustomIconButton extends StatefulWidget {
  /// الأيقونة المعروضة
  final IconData icon;
  
  /// دالة تستدعى عند الضغط
  final VoidCallback? onPressed;
  
  /// لون الأيقونة
  final Color? iconColor;
  
  /// لون الخلفية
  final Color? backgroundColor;
  
  /// حجم الأيقونة
  final double? iconSize;
  
  /// حجم الزر
  final double? size;
  
  /// نصف قطر الحواف
  final double? borderRadius;
  
  /// التدرج اللوني
  final Gradient? gradient;
  
  /// النص التوضيحي (Tooltip)
  final String? tooltip;

  const CustomIconButton({
    super.key,
    required this.icon,
    this.onPressed,
    this.iconColor,
    this.backgroundColor,
    this.iconSize,
    this.size,
    this.borderRadius,
    this.gradient,
    this.tooltip,
  });

  @override
  State<CustomIconButton> createState() => _CustomIconButtonState();
}

/*
 * كلاس _CustomIconButtonState - حالة زر الأيقونة المخصص
 */
class _CustomIconButtonState extends State<CustomIconButton>
    with SingleTickerProviderStateMixin {
  
  /// متحكم الرسوم المتحركة
  late AnimationController _animationController;
  
  /// رسم متحرك للتكبير
  late Animation<double> _scaleAnimation;

  /*
   * دالة initState - تستدعى عند إنشاء الويدجت
   */
  @override
  void initState() {
    super.initState();
    
    _animationController = AnimationController(
      duration: AppConstants.animationDurationXShort,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.9,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  /*
   * دالة _handleTap - معالجة الضغط
   */
  void _handleTap() {
    if (widget.onPressed != null) {
      _animationController.forward().then((_) {
        _animationController.reverse();
      });
      
      widget.onPressed!();
    }
  }

  /*
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الويدجت
   */
  @override
  Widget build(BuildContext context) {
    Widget button = AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: GestureDetector(
            onTap: _handleTap,
            child: Container(
              width: widget.size ?? 48,
              height: widget.size ?? 48,
              decoration: BoxDecoration(
                color: widget.gradient == null ? 
                    (widget.backgroundColor ?? AppColors.primaryColor) : null,
                gradient: widget.gradient,
                borderRadius: BorderRadius.circular(
                  widget.borderRadius ?? AppConstants.radiusLarge,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.shadowLight,
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                widget.icon,
                color: widget.iconColor ?? Colors.white,
                size: widget.iconSize ?? AppConstants.iconSizeMedium,
              ),
            ),
          ),
        );
      },
    );

    // إضافة Tooltip إذا كان موجود
    if (widget.tooltip != null) {
      button = Tooltip(
        message: widget.tooltip!,
        child: button,
      );
    }

    return button;
  }
}

