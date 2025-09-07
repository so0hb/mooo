/*
 * ملف login_screen.dart - شاشة تسجيل الدخول
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تسمح للمستخدم بتسجيل الدخول باستخدام البريد الإلكتروني وكلمة المرور
 * 2. تدعم تسجيل الدخول عبر Google و Facebook
 * 3. تحتوي على خيار "تذكرني" لحفظ بيانات الدخول
 * 4. تتضمن رابط لاستعادة كلمة المرور المنسية
 * 5. تحتوي على رابط للانتقال لشاشة إنشاء حساب جديد
 * 6. تعرض رسائل خطأ واضحة ومفيدة
 * 7. تحتوي على رسوم متحركة جميلة وتصميم عصري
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
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../common/main_home_screen.dart';

/*
 * كلاس LoginScreen - شاشة تسجيل الدخول
 */
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

/*
 * كلاس _LoginScreenState - حالة شاشة تسجيل الدخول
 */
class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  // ===== المتغيرات =====

  /// مفتاح النموذج للتحقق من صحة البيانات
  final _formKey = GlobalKey<FormState>();

  /// متحكم حقل البريد الإلكتروني
  final _emailController = TextEditingController();

  /// متحكم حقل كلمة المرور
  final _passwordController = TextEditingController();

  /// متحكم الرسوم المتحركة الرئيسي
  late AnimationController _animationController;

  /// متحكم رسوم الأزرار الاجتماعية
  late AnimationController _socialButtonsController;

  /// رسم متحرك لتلاشي المحتوى
  late Animation<double> _fadeAnimation;

  /// رسم متحرك لانزلاق المحتوى من الأسفل
  late Animation<Offset> _slideAnimation;

  /// رسم متحرك لتكبير الأزرار الاجتماعية
  late Animation<double> _socialScaleAnimation;

  /// حالة إخفاء/إظهار كلمة المرور
  bool _isPasswordHidden = true;

  /// حالة "تذكرني"
  bool _rememberMe = false;

  /// حالة التحميل
  bool _isLoading = false;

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
    _loadSavedCredentials(); // تحميل البيانات المحفوظة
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

    // متحكم رسوم الأزرار الاجتماعية
    _socialButtonsController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    // رسم متحرك للتلاشي
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    // رسم متحرك للانزلاق
    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.2, 0.8, curve: Curves.easeOutBack),
          ),
        );

    // رسم متحرك لتكبير الأزرار الاجتماعية
    _socialScaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _socialButtonsController,
        curve: Curves.elasticOut,
      ),
    );
  }

  /*
   * دالة _startAnimations - بدء جميع الرسوم المتحركة
   */
  void _startAnimations() {
    // بدء الرسم المتحرك الرئيسي
    _animationController.forward();

    // بدء رسم الأزرار الاجتماعية بعد تأخير
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        _socialButtonsController.forward();
      }
    });
  }

  /*
   * دالة _loadSavedCredentials - تحميل البيانات المحفوظة
   */
  Future<void> _loadSavedCredentials() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final savedCredentials = await authProvider.getSavedCredentials();

      if (savedCredentials != null && mounted) {
        setState(() {
          _emailController.text = savedCredentials['email'] ?? '';
          _rememberMe = savedCredentials['rememberMe'] ?? false;
        });
      }
    } catch (e) {
      // تجاهل الأخطاء في تحميل البيانات المحفوظة
    }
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
   * دالة _validatePassword - التحقق من صحة كلمة المرور
   */
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }

    if (value.length < AppConstants.minPasswordLength) {
      return 'كلمة المرور يجب أن تكون ${AppConstants.minPasswordLength} أحرف على الأقل';
    }

    return null;
  }

  /*
   * دالة _login - تسجيل الدخول بالبريد الإلكتروني وكلمة المرور
   */
  Future<void> _login() async {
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

      // محاولة تسجيل الدخول
      final success = await authProvider.signInWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (success) {
        // إشعار مقدمي الخدمات بتغيير حالة المستخدم
        UserService.notifyProvidersOfUserChange(context);

        // حفظ البيانات إذا كان "تذكرني" مفعل
        if (_rememberMe) {
          await authProvider.saveCredentials(
            _emailController.text.trim(),
            _rememberMe,
          );
        }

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
          _errorMessage = authProvider.errorMessage ?? 'فشل في تسجيل الدخول';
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
   * دالة _loginWithGoogle - تسجيل الدخول عبر Google
   */
  Future<void> _loginWithGoogle() async {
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
              authProvider.errorMessage ?? 'فشل في تسجيل الدخول عبر Google';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في تسجيل الدخول عبر Google';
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
   * دالة _loginWithFacebook - تسجيل الدخول عبر Facebook
   */
  Future<void> _loginWithFacebook() async {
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
                      begin: const Offset(-1.0, 0.0),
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
              authProvider.errorMessage ?? 'فشل في تسجيل الدخول عبر Facebook';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في تسجيل الدخول عبر Facebook';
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
   * دالة _loginWithApple - تسجيل الدخول عبر Apple
   */
  Future<void> _loginWithApple() async {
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
                      begin: const Offset(1.0, 0.0),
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
              authProvider.errorMessage ?? 'فشل في تسجيل الدخول عبر Apple';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'حدث خطأ في تسجيل الدخول عبر Apple';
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
    _emailController.dispose();
    _passwordController.dispose();
    _animationController.dispose();
    _socialButtonsController.dispose();
    super.dispose();
  }

  /*
   * دالة build - بناء واجهة الشاشة
   */
  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                        const SizedBox(height: AppConstants.spacingXLarge),

                        // الشعار والعنوان
                        _buildHeader(),

                        const SizedBox(height: AppConstants.spacingXXLarge),

                        // نموذج تسجيل الدخول
                        _buildLoginForm(),

                        const SizedBox(height: AppConstants.spacingLarge),

                        // رسالة الخطأ
                        if (_errorMessage != null) _buildErrorMessage(),

                        const SizedBox(height: AppConstants.spacingLarge),

                        // أزرار تسجيل الدخول الاجتماعي
                        _buildSocialLoginButtons(),

                        const SizedBox(height: AppConstants.spacingXLarge),

                        // رابط إنشاء حساب جديد
                        _buildSignUpLink(),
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
   * دالة _buildHeader - بناء رأس الشاشة
   */
  Widget _buildHeader() {
    return Column(
      children: [
        // الشعار
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.primaryGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: const Icon(Icons.login_rounded, size: 50, color: Colors.white),
        ),

        const SizedBox(height: AppConstants.spacingLarge),

        // العنوان الرئيسي
        Text(
          'مرحباً بك مرة أخرى',
          style: AppTextStyles.headlineLarge.copyWith(
            color: AppColors.primaryColor,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),

        const SizedBox(height: AppConstants.spacingSmall),

        // النص الفرعي
        Text(
          'سجل دخولك للوصول إلى جميع الميزات',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  /*
   * دالة _buildLoginForm - بناء نموذج تسجيل الدخول
   */
  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // حقل البريد الإلكتروني
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: _validateEmail,
            decoration: InputDecoration(
              labelText: 'البريد الإلكتروني',
              hintText: 'أدخل بريدك الإلكتروني',
              prefixIcon: const Icon(Icons.email_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
            ),
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // حقل كلمة المرور
          TextFormField(
            controller: _passwordController,
            obscureText: _isPasswordHidden,
            textInputAction: TextInputAction.done,
            validator: _validatePassword,
            onFieldSubmitted: (_) => _login(),
            decoration: InputDecoration(
              labelText: 'كلمة المرور',
              hintText: 'أدخل كلمة المرور',
              prefixIcon: const Icon(Icons.lock_outline),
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
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
              ),
            ),
          ),

          const SizedBox(height: AppConstants.spacingMedium),

          // صف "تذكرني" و "نسيت كلمة المرور"
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // خانة اختيار "تذكرني"
              Row(
                children: [
                  Checkbox(
                    value: _rememberMe,
                    onChanged: (value) {
                      setState(() {
                        _rememberMe = value ?? false;
                      });
                    },
                    activeColor: AppColors.primaryColor,
                  ),
                  Text('تذكرني', style: AppTextStyles.bodyMedium),
                ],
              ),

              // رابط نسيت كلمة المرور
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const ForgotPasswordScreen(),
                    ),
                  );
                },
                child: Text('نسيت كلمة المرور؟', style: AppTextStyles.link),
              ),
            ],
          ),

          const SizedBox(height: AppConstants.spacingLarge),

          // زر تسجيل الدخول
          SizedBox(
            width: double.infinity,
            height: AppConstants.buttonHeight,
            child: CustomButton(
              text: 'تسجيل الدخول',
              onPressed: _isLoading ? null : _login,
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
   * دالة _buildSocialLoginButtons - بناء أزرار تسجيل الدخول الاجتماعي
   */
  Widget _buildSocialLoginButtons() {
    return AnimatedBuilder(
      animation: _socialButtonsController,
      builder: (context, child) {
        return Transform.scale(
          scale: _socialScaleAnimation.value,
          child: Column(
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
                  onPressed: _isLoading ? null : _loginWithGoogle,
                  icon: Icon(
                    Icons.g_mobiledata,
                    color: AppColors.textPrimary,
                    size: 24,
                  ),
                  label: Text(
                    'تسجيل الدخول بـ Google',
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.grey300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusLarge,
                      ),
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
                  onPressed: _isLoading ? null : _loginWithFacebook,
                  icon: const Icon(
                    Icons.facebook,
                    color: Color(0xFF1877F2),
                    size: 24,
                  ),
                  label: Text(
                    'تسجيل الدخول بـ Facebook',
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.grey300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusLarge,
                      ),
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
                  onPressed: _isLoading ? null : _loginWithApple,
                  icon: const Icon(Icons.apple, color: Colors.black, size: 24),
                  label: Text(
                    'تسجيل الدخول بـ Apple',
                    style: AppTextStyles.button.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.grey300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusLarge,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /*
   * دالة _buildSignUpLink - بناء رابط إنشاء حساب جديد
   */
  Widget _buildSignUpLink() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'ليس لديك حساب؟ ',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).push(
              PageRouteBuilder(
                pageBuilder: (context, animation, secondaryAnimation) =>
                    const RegisterScreen(),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      return SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(1.0, 0.0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      );
                    },
                transitionDuration: AppConstants.animationDurationMedium,
              ),
            );
          },
          child: Text(
            'إنشاء حساب جديد',
            style: AppTextStyles.link.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
