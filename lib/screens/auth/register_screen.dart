/*
 * ملف register_screen.dart - شاشة إنشاء حساب جديد
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تسمح للمستخدم بإنشاء حساب جديد باستخدام البيانات الشخصية
 * 2. تتطلب الاسم الكامل، البريد الإلكتروني، رقم الهاتف، وكلمة المرور
 * 3. تتضمن تأكيد كلمة المرور للتأكد من صحتها
 * 4. تدعم إنشاء الحساب عبر Google و Facebook
 * 5. تحتوي على موافقة على الشروط والأحكام
 * 6. تتحقق من صحة جميع البيانات المدخلة
 * 7. تعرض رسائل خطأ واضحة ومفيدة
 * 8. تحتوي على رسوم متحركة جميلة وتصميم متجاوب
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// استيراد الملفات المطلوبة
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart'; // إضافة خدمة المستخدم
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_button.dart';
import '../common/main_home_screen.dart';

/*
 * كلاس RegisterScreen - شاشة إنشاء حساب جديد
 */
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

/*
 * كلاس _RegisterScreenState - حالة شاشة إنشاء الحساب
 */
class _RegisterScreenState extends State<RegisterScreen>
    with TickerProviderStateMixin {
  // ===== المتغيرات =====

  /// مفتاح النموذج للتحقق من صحة البيانات
  final _formKey = GlobalKey<FormState>();

  /// متحكم حقل الاسم الكامل
  final _fullNameController = TextEditingController();

  /// متحكم حقل البريد الإلكتروني
  final _emailController = TextEditingController();

  /// متحكم حقل رقم الهاتف
  final _phoneController = TextEditingController();

  /// متحكم حقل كلمة المرور
  final _passwordController = TextEditingController();

  /// متحكم حقل تأكيد كلمة المرور
  final _confirmPasswordController = TextEditingController();

  /// متحكم الرسوم المتحركة الرئيسي
  late AnimationController _animationController;

  /// متحكم رسوم الحقول
  late AnimationController _fieldsController;

  /// رسم متحرك لتلاشي المحتوى
  late Animation<double> _fadeAnimation;

  /// رسم متحرك لانزلاق الرأس
  late Animation<Offset> _headerSlideAnimation;

  /// رسم متحرك لانزلاق الحقول
  late Animation<Offset> _fieldsSlideAnimation;

  /// حالة إخفاء/إظهار كلمة المرور
  bool _isPasswordHidden = true;

  /// حالة إخفاء/إظهار تأكيد كلمة المرور
  bool _isConfirmPasswordHidden = true;

  /// حالة الموافقة على الشروط والأحكام
  bool _acceptTerms = false;

  /// حالة التحميل
  bool _isLoading = false;

  /// رسالة الخطأ
  String? _errorMessage;

  /// فهرس الحقل المركز عليه حالياً
  int _focusedFieldIndex = -1;

  get SvgPicture => null;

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

    // متحكم رسوم الحقول
    _fieldsController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    // رسم متحرك للتلاشي
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // رسم متحرك لانزلاق الرأس
    _headerSlideAnimation =
        Tween<Offset>(begin: const Offset(0, -0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
          ),
        );

    // رسم متحرك لانزلاق الحقول
    _fieldsSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(parent: _fieldsController, curve: Curves.easeOutBack),
        );
  }

  /*
   * دالة _startAnimations - بدء جميع الرسوم المتحركة
   */
  void _startAnimations() {
    // بدء الرسم المتحرك الرئيسي
    _animationController.forward();

    // بدء رسم الحقول بعد تأخير
    Future.delayed(const Duration(milliseconds: 400), () {
      if (mounted) {
        _fieldsController.forward();
      }
    });
  }

  /*
   * دالة _validateFullName - التحقق من صحة الاسم الكامل
   */
  String? _validateFullName(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال الاسم الكامل';
    }

    if (value.trim().length < 2) {
      return 'الاسم يجب أن يكون حرفين على الأقل';
    }

    // التحقق من وجود أحرف عربية أو إنجليزية فقط
    final nameRegex = RegExp(r'^[a-zA-Zأ-ي\s]+$');
    if (!nameRegex.hasMatch(value.trim())) {
      return 'الاسم يجب أن يحتوي على أحرف فقط';
    }

    return null;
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
   * دالة _validatePhone - التحقق من صحة رقم الهاتف
   */
  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }

    // إزالة المسافات والرموز
    final cleanPhone = value.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    // التحقق من طول الرقم (يجب أن يكون بين 8-15 رقم)
    if (cleanPhone.length < 8 || cleanPhone.length > 15) {
      return 'رقم الهاتف يجب أن يكون بين 8-15 رقم';
    }

    // التحقق من أن الرقم يحتوي على أرقام فقط
    final phoneRegex = RegExp(r'^[\+]?[0-9]+$');
    if (!phoneRegex.hasMatch(cleanPhone)) {
      return 'رقم الهاتف يجب أن يحتوي على أرقام فقط';
    }

    return null;
  }

  /*
   * دالة _validatePassword - التحقق من صحة كلمة المرور
   */
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }

    if (value.length < AppConstants.minPasswordLength) {
      return 'كلمة المرور يجب أن تكون ${AppConstants.minPasswordLength} أحرف على الأقل';
    }

    // التحقق من وجود حرف كبير
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'كلمة المرور يجب أن تحتوي على حرف كبير واحد على الأقل';
    }

    // التحقق من وجود رقم
    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'كلمة المرور يجب أن تحتوي على رقم واحد على الأقل';
    }

    return null;
  }

  /*
   * دالة _validateConfirmPassword - التحقق من تأكيد كلمة المرور
   */
  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى تأكيد كلمة المرور';
    }

    if (value != _passwordController.text) {
      return 'كلمة المرور غير متطابقة';
    }

    return null;
  }

  /*
   * دالة _register - إنشاء حساب جديد
   */
  Future<void> _register() async {
    // إخفاء لوحة المفاتيح
    FocusScope.of(context).unfocus();

    // التحقق من صحة النموذج
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // التحقق من الموافقة على الشروط
    if (!_acceptTerms) {
      setState(() {
        _errorMessage = 'يجب الموافقة على الشروط والأحكام';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      // محاولة إنشاء الحساب
      final success = await authProvider.registerWithEmailAndPassword(
        fullName: _fullNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
      );

      if (success) {
        // إشعار مقدمي الخدمات بتغيير حالة المستخدم
        UserService.notifyProvidersOfUserChange(context);

        // الانتقال للشاشة الرئيسية
        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                MainHomeScreen(), // Remove const
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 1.0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
            transitionDuration: AppConstants.animationDurationMedium,
          ),
        );
      } else {
        // عرض رسالة خطأ
        setState(() {
          _errorMessage = authProvider.errorMessage ?? 'فشل في إنشاء الحساب';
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
   * دالة _registerWithGoogle - إنشاء حساب عبر Google
   */
  Future<void> _registerWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.signInWithGoogle();

      if (success) {
        // إشعار مقدمي الخدمات بتغيير حالة المستخدم
        UserService.notifyProvidersOfUserChange(context);

        // الانتقال للشاشة الرئيسية
        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const MainHomeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 1.0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
            transitionDuration: AppConstants.animationDurationMedium,
          ),
        );
      } else {
        setState(() {
          _errorMessage =
              authProvider.errorMessage ?? 'فشل في إنشاء الحساب عبر Google';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في إنشاء الحساب عبر Google';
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
   * دالة _registerWithFacebook - إنشاء حساب عبر Facebook
   */
  Future<void> _registerWithFacebook() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.signInWithFacebook();

      if (success) {
        // إشعار مقدمي الخدمات بتغيير حالة المستخدم
        UserService.notifyProvidersOfUserChange(context);

        // الانتقال للشاشة الرئيسية
        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                MainHomeScreen(), // Remove const
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 1.0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
            transitionDuration: AppConstants.animationDurationMedium,
          ),
        );
      } else {
        setState(() {
          _errorMessage =
              authProvider.errorMessage ?? 'فشل في إنشاء الحساب عبر Facebook';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في إنشاء الحساب عبر Facebook';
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
   * دالة _registerWithApple - إنشاء حساب عبر Apple
   */
  Future<void> _registerWithApple() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.signInWithApple();

      if (success) {
        // إشعار مقدمي الخدمات بتغيير حالة المستخدم
        UserService.notifyProvidersOfUserChange(context);

        // الانتقال للشاشة الرئيسية
        if (!mounted) return;

        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                MainHomeScreen(), // Remove const
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 1.0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  );
                },
            transitionDuration: AppConstants.animationDurationMedium,
          ),
        );
      } else {
        setState(() {
          _errorMessage =
              authProvider.errorMessage ?? 'فشل في إنشاء الحساب عبر Apple';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في إنشاء الحساب عبر Apple';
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
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _animationController.dispose();
    _fieldsController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الشاشة
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء حساب جديد'),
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // رأس الشاشة
                      SlideTransition(
                        position: _headerSlideAnimation,
                        child: _buildHeader(),
                      ),

                      const SizedBox(height: AppConstants.spacingXLarge),

                      // نموذج التسجيل
                      AnimatedBuilder(
                        animation: _fieldsController,
                        builder: (context, child) {
                          return SlideTransition(
                            position: _fieldsSlideAnimation,
                            child: _buildRegisterForm(),
                          );
                        },
                      ),

                      const SizedBox(height: AppConstants.spacingLarge),

                      // رسالة الخطأ
                      if (_errorMessage != null) _buildErrorMessage(),

                      const SizedBox(height: AppConstants.spacingLarge),

                      // أزرار التسجيل الاجتماعي
                      _buildSocialRegisterButtons(),

                      const SizedBox(height: AppConstants.spacingXLarge),

                      // رابط تسجيل الدخول
                      _buildLoginLink(),
                    ],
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
   * دالة _buildHeader - بناء رأس الشاشة
   */
  Widget _buildHeader() {
    return Column(
      children: [
        // الشعار
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.secondaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.secondaryColor.withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 3,
              ),
            ],
          ),
          child: const Icon(
            Icons.person_add_rounded,
            size: 40,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: AppConstants.spacingLarge),

        // العنوان الرئيسي
        Text(
          'انضم إلينا اليوم',
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppConstants.spacingSmall),

        // النص الفرعي
        Text(
          'أنشئ حسابك واستمتع بجميع الميزات',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /*
   * دالة _buildRegisterForm - بناء نموذج التسجيل
   */
  Widget _buildRegisterForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // حقل الاسم الكامل
          _buildAnimatedTextField(
            controller: _fullNameController,
            label: 'الاسم الكامل',
            hint: 'أدخل اسمك الكامل',
            icon: Icons.person_outline,
            validator: _validateFullName,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.name,
            index: 0,
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // حقل البريد الإلكتروني
          _buildAnimatedTextField(
            controller: _emailController,
            label: 'البريد الإلكتروني',
            hint: 'أدخل بريدك الإلكتروني',
            icon: Icons.email_outlined,
            validator: _validateEmail,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.emailAddress,
            index: 1,
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // حقل رقم الهاتف
          _buildAnimatedTextField(
            controller: _phoneController,
            label: 'رقم الهاتف',
            hint: 'أدخل رقم هاتفك',
            icon: Icons.phone_outlined,
            validator: _validatePhone,
            textInputAction: TextInputAction.next,
            keyboardType: TextInputType.phone,
            index: 2,
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // حقل كلمة المرور
          _buildAnimatedTextField(
            controller: _passwordController,
            label: 'كلمة المرور',
            hint: 'أدخل كلمة مرور قوية',
            icon: Icons.lock_outline,
            validator: _validatePassword,
            textInputAction: TextInputAction.next,
            obscureText: _isPasswordHidden,
            suffixIcon: IconButton(
              icon: Icon(
                _isPasswordHidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () {
                setState(() {
                  _isPasswordHidden = !_isPasswordHidden;
                });
              },
            ),
            index: 3,
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // حقل تأكيد كلمة المرور
          _buildAnimatedTextField(
            controller: _confirmPasswordController,
            label: 'تأكيد كلمة المرور',
            hint: 'أعد إدخال كلمة المرور',
            icon: Icons.lock_outline,
            validator: _validateConfirmPassword,
            textInputAction: TextInputAction.done,
            obscureText: _isConfirmPasswordHidden,
            suffixIcon: IconButton(
              icon: Icon(
                _isConfirmPasswordHidden
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
              onPressed: () {
                setState(() {
                  _isConfirmPasswordHidden = !_isConfirmPasswordHidden;
                });
              },
            ),
            onFieldSubmitted: (_) => _register(),
            index: 4,
          ),

          const SizedBox(height: AppConstants.spacingLarge),

          // خانة اختيار الموافقة على الشروط
          Row(
            children: [
              Checkbox(
                value: _acceptTerms,
                onChanged: (value) {
                  setState(() {
                    _acceptTerms = value ?? false;
                  });
                },
                activeColor: AppColors.primaryColor,
              ),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    children: [
                      const TextSpan(text: 'أوافق على '),
                      TextSpan(
                        text: 'الشروط والأحكام',
                        style: AppTextStyles.link.copyWith(
                          fontSize: AppConstants.fontSizeSmall,
                        ),
                      ),
                      const TextSpan(text: ' و '),
                      TextSpan(
                        text: 'سياسة الخصوصية',
                        style: AppTextStyles.link.copyWith(
                          fontSize: AppConstants.fontSizeSmall,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingLarge),

          // زر إنشاء الحساب
          SizedBox(
            width: double.infinity,
            height: AppConstants.buttonHeight,
            child: CustomButton(
              text: 'إنشاء الحساب',
              onPressed: _isLoading ? null : _register,
              isLoading: _isLoading,
              gradient: AppColors.secondaryGradient,
            ),
          ),
        ],
      ),
    );
  }

  /*
   * دالة _buildAnimatedTextField - بناء حقل نص مع رسوم متحركة
   */
  Widget _buildAnimatedTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    required TextInputAction textInputAction,
    required int index,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    void Function(String)? onFieldSubmitted,
  }) {
    return AnimatedContainer(
      duration: AppConstants.animationDurationShort,
      transform: Matrix4.identity()
        ..scale(_focusedFieldIndex == index ? 1.02 : 1.0),
      child: TextFormField(
        controller: controller,
        validator: validator,
        textInputAction: textInputAction,
        keyboardType: keyboardType,
        obscureText: obscureText,
        onFieldSubmitted: onFieldSubmitted,
        onTap: () {
          setState(() {
            _focusedFieldIndex = index;
          });
        },
        onEditingComplete: () {
          setState(() {
            _focusedFieldIndex = -1;
          });
        },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
            borderSide: BorderSide(color: AppColors.primaryColor, width: 2),
          ),
        ),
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
   * دالة _buildSocialRegisterButtons - بناء أزرار التسجيل الاجتماعي
   */
  Widget _buildSocialRegisterButtons() {
    return Column(
      children: [
        // خط فاصل مع نص "أو"
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingMedium,
              ),
              child: Text(
                'أو',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),

        const SizedBox(height: AppConstants.spacingLarge),

        // زر Google
        SizedBox(
          width: double.infinity,
          height: AppConstants.buttonHeight,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _registerWithGoogle,
            icon: Icon(
              Icons.g_mobiledata,
              color: AppColors.textPrimary,
              size: 24,
            ),
            label: Text(
              'التسجيل بـ Google',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.grey300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        // زر Facebook
        SizedBox(
          width: double.infinity,
          height: AppConstants.buttonHeight,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _registerWithFacebook,
            icon: const Icon(
              Icons.facebook,
              color: Color(0xFF1877F2),
              size: 24,
            ),
            label: Text(
              'التسجيل بـ Facebook',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.grey300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
            ),
          ),
        ),

        const SizedBox(height: AppConstants.spacingMedium),

        // زر Apple
        SizedBox(
          width: double.infinity,
          height: AppConstants.buttonHeight,
          child: OutlinedButton.icon(
            onPressed: _isLoading ? null : _registerWithApple,
            icon: const Icon(Icons.apple, color: Colors.black, size: 24),
            label: Text(
              'التسجيل بـ Apple',
              style: AppTextStyles.button.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppColors.grey300),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /*
   * دالة _buildLoginLink - بناء رابط تسجيل الدخول
   */
  Widget _buildLoginLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'لديك حساب بالفعل؟ ',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(
            'تسجيل الدخول',
            style: AppTextStyles.link.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
