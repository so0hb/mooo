/*
 * ملف custom_card.dart - ويدجت البطاقة المخصصة
 * 
 * ماذا يفعل هذا الويدجت:
 * 1. يوفر بطاقة مخصصة بتصميم موحد للتطبيق
 * 2. يدعم التدرجات اللونية والألوان الصلبة
 * 3. يحتوي على رسوم متحركة عند التفاعل
 * 4. يدعم الظلال والحدود المخصصة
 * 5. قابل للتخصيص بالكامل (الحشو، الهوامش، الحواف)
 * 6. يدعم المحتوى المتنوع (نص، صور، أزرار)
 */

import 'package:flutter/material.dart';
import '../utils/colors.dart';
import '../utils/constants.dart';

/*
 * كلاس CustomCard - البطاقة المخصصة
 */
class CustomCard extends StatefulWidget {
  /// المحتوى داخل البطاقة
  final Widget child;
  
  /// لون الخلفية
  final Color? backgroundColor;
  
  /// التدرج اللوني للخلفية
  final Gradient? gradient;
  
  /// نصف قطر الحواف
  final double? borderRadius;
  
  /// الحشو الداخلي
  final EdgeInsetsGeometry? padding;
  
  /// الهامش الخارجي
  final EdgeInsetsGeometry? margin;
  
  /// العرض
  final double? width;
  
  /// الارتفاع
  final double? height;
  
  /// الارتفاع (الظل)
  final double? elevation;
  
  /// لون الظل
  final Color? shadowColor;
  
  /// لون الحدود
  final Color? borderColor;
  
  /// عرض الحدود
  final double? borderWidth;
  
  /// دالة تستدعى عند الضغط
  final VoidCallback? onTap;
  
  /// دالة تستدعى عند الضغط المطول
  final VoidCallback? onLongPress;
  
  /// تفعيل الرسوم المتحركة عند التفاعل
  final bool enableAnimation;
  
  /// تفعيل تأثير الموجة عند الضغط
  final bool enableRipple;

  const CustomCard({
    super.key,
    required this.child,
    this.backgroundColor,
    this.gradient,
    this.borderRadius,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.elevation,
    this.shadowColor,
    this.borderColor,
    this.borderWidth,
    this.onTap,
    this.onLongPress,
    this.enableAnimation = true,
    this.enableRipple = true,
  });

  @override
  State<CustomCard> createState() => _CustomCardState();
}

/*
 * كلاس _CustomCardState - حالة البطاقة المخصصة
 */
class _CustomCardState extends State<CustomCard>
    with SingleTickerProviderStateMixin {
  
  // ===== المتغيرات =====
  
  /// متحكم الرسوم المتحركة
  late AnimationController _animationController;
  
  /// رسم متحرك للتكبير
  late Animation<double> _scaleAnimation;
  
  /// رسم متحرك للارتفاع
  late Animation<double> _elevationAnimation;
  
  /// حالة التحويم (للويب)
  bool _isHovered = false;
  
  /// حالة الضغط
  bool _isPressed = false;

  /*
   * دالة initState - تستدعى عند إنشاء الويدجت
   */
  @override
  void initState() {
    super.initState();
    _initializeAnimation();
  }

  /*
   * دالة _initializeAnimation - إعداد الرسوم المتحركة
   */
  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: AppConstants.animationDurationShort,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.98,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _elevationAnimation = Tween<double>(
      begin: widget.elevation ?? AppConstants.elevationLow,
      end: (widget.elevation ?? AppConstants.elevationLow) + 2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));
  }

  /*
   * دالة _onTapDown - تستدعى عند بداية الضغط
   */
  void _onTapDown(TapDownDetails details) {
    if (widget.enableAnimation && (widget.onTap != null || widget.onLongPress != null)) {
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
   * دالة _onHover - تستدعى عند التحويم (للويب)
   */
  void _onHover(bool isHovered) {
    if (widget.enableAnimation) {
      setState(() {
        _isHovered = isHovered;
      });
      
      if (isHovered) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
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
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.enableAnimation ? _scaleAnimation.value : 1.0,
          child: Container(
            width: widget.width,
            height: widget.height,
            margin: widget.margin,
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: widget.shadowColor ?? AppColors.shadowLight,
                  blurRadius: widget.enableAnimation ? _elevationAnimation.value * 2 : (widget.elevation ?? AppConstants.elevationLow) * 2,
                  offset: Offset(0, widget.enableAnimation ? _elevationAnimation.value : widget.elevation ?? AppConstants.elevationLow),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(
                widget.borderRadius ?? AppConstants.radiusLarge,
              ),
              child: InkWell(
                onTap: widget.onTap,
                onLongPress: widget.onLongPress,
                onTapDown: _onTapDown,
                onTapUp: _onTapUp,
                onTapCancel: _onTapCancel,
                onHover: _onHover,
                borderRadius: BorderRadius.circular(
                  widget.borderRadius ?? AppConstants.radiusLarge,
                ),
                splashColor: widget.enableRipple ? AppColors.primaryColor.withOpacity(0.1) : Colors.transparent,
                highlightColor: widget.enableRipple ? AppColors.primaryColor.withOpacity(0.05) : Colors.transparent,
                child: Container(
                  decoration: _buildDecoration(),
                  padding: widget.padding ?? const EdgeInsets.all(AppConstants.spacingMedium),
                  child: widget.child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /*
   * دالة _buildDecoration - بناء تزيين البطاقة
   */
  BoxDecoration _buildDecoration() {
    return BoxDecoration(
      color: widget.gradient == null ? 
          (widget.backgroundColor ?? AppColors.cardBackground) : null,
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
    );
  }
}

/*
 * كلاس InfoCard - بطاقة معلومات مخصصة
 */
class InfoCard extends StatelessWidget {
  /// العنوان
  final String title;
  
  /// المحتوى
  final String content;
  
  /// الأيقونة
  final IconData? icon;
  
  /// لون الأيقونة والعنوان
  final Color? color;
  
  /// دالة تستدعى عند الضغط
  final VoidCallback? onTap;

  const InfoCard({
    super.key,
    required this.title,
    required this.content,
    this.icon,
    this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardColor = color ?? AppColors.primaryColor;
    
    return CustomCard(
      onTap: onTap,
      child: Row(
        children: [
          // الأيقونة
          if (icon != null) ...[
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingSmall),
              decoration: BoxDecoration(
                color: cardColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
              ),
              child: Icon(
                icon,
                color: cardColor,
                size: AppConstants.iconSizeMedium,
              ),
            ),
            const SizedBox(width: AppConstants.spacingMedium),
          ],
          
          // المحتوى
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: cardColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppConstants.spacingXSmall),
                Text(
                  content,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          
          // سهم الانتقال
          if (onTap != null)
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.textLight,
              size: AppConstants.iconSizeSmall,
            ),
        ],
      ),
    );
  }
}

/*
 * كلاس StatCard - بطاقة إحصائية
 */
class StatCard extends StatelessWidget {
  /// العنوان
  final String title;
  
  /// القيمة
  final String value;
  
  /// الأيقونة
  final IconData icon;
  
  /// اللون
  final Color color;
  
  /// النسبة المئوية للتغيير (اختياري)
  final double? changePercentage;
  
  /// دالة تستدعى عند الضغط
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.changePercentage,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      onTap: onTap,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color.withOpacity(0.1),
          color.withOpacity(0.05),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الأيقونة والنسبة المئوية
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.spacingSmall),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: AppConstants.iconSizeMedium,
                ),
              ),
              
              if (changePercentage != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingSmall,
                    vertical: AppConstants.spacingXSmall,
                  ),
                  decoration: BoxDecoration(
                    color: changePercentage! >= 0 ? AppColors.success : AppColors.error,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        changePercentage! >= 0 ? Icons.trending_up : Icons.trending_down,
                        color: Colors.white,
                        size: 12,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${changePercentage!.abs().toStringAsFixed(1)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: AppConstants.spacingMedium),
          
          // القيمة
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: AppConstants.spacingXSmall),
          
          // العنوان
          Text(
            title,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

/*
 * كلاس ActionCard - بطاقة إجراء
 */
class ActionCard extends StatelessWidget {
  /// العنوان
  final String title;
  
  /// الوصف
  final String description;
  
  /// الأيقونة
  final IconData icon;
  
  /// لون البطاقة
  final Color color;
  
  /// نص الزر
  final String buttonText;
  
  /// دالة تستدعى عند الضغط على الزر
  final VoidCallback onPressed;

  const ActionCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [color, color.withOpacity(0.8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // الأيقونة
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingMedium),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: AppConstants.iconSizeLarge,
            ),
          ),
          
          const SizedBox(height: AppConstants.spacingLarge),
          
          // العنوان
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          
          const SizedBox(height: AppConstants.spacingSmall),
          
          // الوصف
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withOpacity(0.9),
            ),
          ),
          
          const SizedBox(height: AppConstants.spacingLarge),
          
          // الزر
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: color,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: AppConstants.spacingMedium),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                ),
              ),
              child: Text(
                buttonText,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

