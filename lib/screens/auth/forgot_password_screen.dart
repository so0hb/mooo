/*
 * ملف forgot_password_screen.dart - شاشة استعادة كلمة المرور
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تسمح للمستخدم بإدخال بريده الإلكتروني لاستعادة كلمة المرور
 * 2. ترسل رابط إعادة تعيين كلمة المرور إلى البريد الإلكتروني
 * 3. تعرض رسائل تأكيد ونجاح واضحة
 * 4. تحتوي على تصميم بسيط ومركز على الهدف
 * 5. تتضمن رسوم متحركة لطيفة لتحسين تجربة المستخدم
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// استيراد الملفات المطلوبة
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';

/*
 * كلاس ForgotPasswordScreen - شاشة استعادة كلمة المرور
 */
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

/*
 * كلاس _ForgotPasswordScreenState - حالة شاشة استعادة كلمة المرور
 */
class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with TickerProviderStateMixin {
  // ===== المتغيرات =====

  /// مفتاح النموذج للتحقق من صحة البيانات
  final _formKey = GlobalKey<FormState>();

  /// متحكم حقل البريد الإلكتروني
  final _emailController = TextEditingController();

  /// متحكم الرسوم المتحركة الرئيسي
  late AnimationController _animationController;

  /// متحكم رسوم النجاح
  late AnimationController _successController;

  /// رسم متحرك لتلاشي المحتوى
  late Animation<double> _fadeAnimation;

  /// رسم متحرك لانزلاق المحتوى
  late Animation<Offset> _slideAnimation;

  /// رسم متحرك لتكبير أيقونة النجاح
  late Animation<double> _successScaleAnimation;

  /// حالة التحميل
  bool _isLoading = false;

  /// حالة إرسال البريد بنجاح
  bool _emailSent = false;

  /// رسالة الخطأ
  String? _errorMessage;

  /*
   * دالة initState - تستدعى عند إنشاء الشاشة
   */
  @override
  void initState() {
    super.initState();
    _initializeAnimations(); // إعداد الرسوم المتحركة
    _startAnimations(); // بدء الرسوم المتحركة
  }

  /*
   * دالة _initializeAnimations - إعداد جميع الرسوم المتحركة
   */
  void _initializeAnimations() {
    // متحكم الرسوم المتحركة الرئيسي
    _animationController = AnimationController(
      duration: AppConstants.animationDurationLong,
      vsync: this,
    );

    // متحكم رسوم النجاح
    _successController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    // رسم متحرك للتلاشي
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    // رسم متحرك للانزلاق
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutBack,
          ),
        );

    // رسم متحرك لتكبير أيقونة النجاح
    _successScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );
  }

  /*
   * دالة _startAnimations - بدء الرسوم المتحركة
   */
  void _startAnimations() {
    _animationController.forward();
  }

  /*
   * دالة _validateEmail - التحقق من صحة البريد الإلكتروني
   */
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }

    // تعبير منتظم للتحقق من صحة البريد الإلكتروني
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'يرجى إدخال بريد إلكتروني صحيح';
    }

    return null;
  }

  /*
   * دالة _sendResetEmail - إرسال بريد إعادة تعيين كلمة المرور
   */
  Future<void> _sendResetEmail() async {
    // إخفاء لوحة المفاتيح
    FocusScope.of(context).unfocus();

    // التحقق من صحة النموذج
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // محاولة إرسال بريد إعادة التعيين
      final success = await authProvider.sendPasswordResetEmail(
        _emailController.text.trim(),
      );

      if (success) {
        // عرض رسالة النجاح
        setState(() {
          _emailSent = true;
        });

        // تشغيل رسم متحرك للنجاح
        _successController.forward();
      } else {
        // عرض رسالة خطأ
        setState(() {
          _errorMessage = authProvider.errorMessage ?? 'فشل في إرسال البريد';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  /*
   * دالة _resendEmail - إعادة إرسال البريد
   */
  Future<void> _resendEmail() async {
    setState(() {
      _emailSent = false;
      _errorMessage = null;
    });

    _successController.reset();
    await _sendResetEmail();
  }

  /*
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _emailController.dispose();
    _animationController.dispose();
    _successController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الشاشة
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('استعادة كلمة المرور'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppConstants.spacingLarge),
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // المساحة العلوية
                        const SizedBox(height: AppConstants.spacingXXLarge),

                        // المحتوى الرئيسي
                        if (!_emailSent) ...[
                          // شاشة إدخال البريد الإلكتروني
                          _buildEmailInputSection(),
                        ] else ...[
                          // شاشة تأكيد الإرسال
                          _buildSuccessSection(),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /*
   * دالة _buildEmailInputSection - بناء قسم إدخال البريد الإلكتروني
   */
  Widget _buildEmailInputSection() {
    return Column(
      children: [
        // الأيقونة والعنوان
        _buildHeader(),

        const SizedBox(height: AppConstants.spacingXXLarge),

        // نموذج البريد الإلكتروني
        _buildEmailForm(),

        const SizedBox(height: AppConstants.spacingLarge),

        // رسالة الخطأ
        if (_errorMessage != null) _buildErrorMessage(),

        const SizedBox(height: AppConstants.spacingXLarge),

        // معلومات إضافية
        _buildInfoSection(),
      ],
    );
  }

  /*
   * دالة _buildSuccessSection - بناء قسم النجاح
   */
  Widget _buildSuccessSection() {
    return Column(
      children: [
        // أيقونة النجاح
        AnimatedBuilder(
          animation: _successController,
          builder: (context, child) {
            return Transform.scale(
              scale: _successScaleAnimation.value,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.success,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.success.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.mark_email_read_rounded,
                  size: 60,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),

        const SizedBox(height: AppConstants.spacingXLarge),

        // عنوان النجاح
        Text(
          'تم إرسال البريد بنجاح!',
          style: AppTextStyles.headlineMedium.copyWith(
            color: AppColors.success,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppConstants.spacingLarge),

        // رسالة التأكيد
        Container(
          padding: const EdgeInsets.all(AppConstants.spacingLarge),
          decoration: BoxDecoration(
            color: AppColors.success.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            border: Border.all(color: AppColors.success.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Text(
                'تم إرسال رابط إعادة تعيين كلمة المرور إلى:',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppConstants.spacingSmall),

              Text(
                _emailController.text.trim(),
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppConstants.spacingMedium),

              Text(
                'يرجى التحقق من صندوق الوارد وصندوق الرسائل غير المرغوب فيها.',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),

        const SizedBox(height: AppConstants.spacingXLarge),

        // أزرار الإجراءات
        Column(
          children: [
            // زر إعادة الإرسال
            SizedBox(
              width: double.infinity,
              height: AppConstants.buttonHeight,
              child: OutlinedButton.icon(
                onPressed: _isLoading ? null : _resendEmail,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('إعادة الإرسال'),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: AppColors.primaryColor),
                  foregroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusLarge,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppConstants.spacingMedium),

            // زر العودة لتسجيل الدخول
            SizedBox(
              width: double.infinity,
              height: AppConstants.buttonHeight,
              child: CustomButton(
                text: 'العودة لتسجيل الدخول',
                onPressed: () => Navigator.of(context).pop(),
                gradient: AppColors.primaryGradient,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /*
   * دالة _buildHeader - بناء رأس الشاشة
   */
  Widget _buildHeader() {
    return Column(
      children: [
        // الأيقونة
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.warning, AppColors.warningLight],
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.warning.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Icon(
            Icons.lock_reset_rounded,
            size: 50,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: AppConstants.spacingLarge),

        // العنوان الرئيسي
        Text(
          'نسيت كلمة المرور؟',
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        // النص الفرعي
        Text(
          'لا تقلق! أدخل بريدك الإلكتروني وسنرسل لك رابط إعادة تعيين كلمة المرور.',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /*
   * دالة _buildEmailForm - بناء نموذج البريد الإلكتروني
   */
  Widget _buildEmailForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // حقل البريد الإلكتروني
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            validator: _validateEmail,
            onFieldSubmitted: (_) => _sendResetEmail(),
            decoration: InputDecoration(
              labelText: 'البريد الإلكتروني',
              hintText: 'أدخل بريدك الإلكتروني',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
                borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
              ),
            ),
          ),

          const SizedBox(height: AppConstants.spacingXLarge),

          // زر الإرسال
          SizedBox(
            width: double.infinity,
            height: AppConstants.buttonHeight,
            child: CustomButton(
              text: 'إرسال رابط الاستعادة',
              onPressed: _isLoading ? null : _sendResetEmail,
              isLoading: _isLoading,
              gradient: AppColors.primaryGradient,
            ),
          ),
        ],
      ),
    );
  }

  /*
   * دالة _buildErrorMessage - بناء رسالة الخطأ
   */
  Widget _buildErrorMessage() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMedium),
      decoration: BoxDecoration(
        color: AppColors.errorLight.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: AppColors.error,
            size: AppConstants.iconSizeSmall,
          ),
          const SizedBox(width: AppConstants.spacingSmall),
          Expanded(
            child: Text(
              _errorMessage!,
              style: AppTextStyles.bodySmall.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  /*
   * دالة _buildInfoSection - بناء قسم المعلومات الإضافية
   */
  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingLarge),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        border: Border.all(color: AppColors.info.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.info_outline,
                color: AppColors.info,
                size: AppConstants.iconSizeSmall,
              ),
              const SizedBox(width: AppConstants.spacingSmall),
              Text(
                'معلومات مهمة',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.info,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          Text(
            '• تحقق من صندوق الرسائل غير المرغوب فيها\n'
            '• الرابط صالح لمدة 24 ساعة فقط\n'
            '• إذا لم تستلم البريد، تأكد من صحة العنوان',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
