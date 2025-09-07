/*
 * شاشة الدفع - المحافظ اليمنية
 * 
 * تدعم:
 * - جيب (Jeeb)
 * - الكريمي (Al-Karimi)
 * - جوالي (Jawali)
 */

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/payment_model.dart';
import '../../services/payment_service.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/animations.dart';
import '../../utils/glass_morphism.dart';
import '../../utils/neumorphism.dart';

class PaymentScreen extends StatefulWidget {
  final PaymentType paymentType;
  final String referenceId;
  final double amount;
  final String description;
  final Map<String, dynamic>? metadata;

  const PaymentScreen({
    super.key,
    required this.paymentType,
    required this.referenceId,
    required this.amount,
    required this.description,
    this.metadata,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late AnimationController _processingController;

  String? _selectedWallet;
  final TextEditingController _walletNumberController = TextEditingController();
  bool _isProcessing = false;
  bool _agreedToTerms = false;

  List<WalletInfo> _supportedWallets = [];
  PaymentRequest? _currentPaymentRequest;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );
    _processingController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _loadSupportedWallets();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _processingController.dispose();
    _walletNumberController.dispose();
    super.dispose();
  }

  void _loadSupportedWallets() {
    setState(() {
      _supportedWallets = PaymentService.getSupportedWallets();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _buildPaymentSummary(),
                      const SizedBox(height: 24),
                      _buildWalletSelection(),
                      const SizedBox(height: 24),
                      if (_selectedWallet != null) ...[
                        _buildWalletNumberInput(),
                        const SizedBox(height: 24),
                        _buildPaymentDetails(),
                        const SizedBox(height: 24),
                      ],
                      _buildTermsAndConditions(),
                      const SizedBox(height: 32),
                      _buildPaymentButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GlassMorphism.button(
            onPressed: () => Navigator.pop(context),
            width: 40,
            height: 40,
            color: AppColors.slate300,
            child: Icon(
              PhosphorIcons.arrowRight(),
              color: AppColors.textPrimary,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'إتمام الدفع',
                  style: AppTextStyles.headlineMedium.copyWith(
                    fontFamily: AppTextStyles.arabicFont,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'اختر طريقة الدفع المناسبة',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontFamily: AppTextStyles.arabicFont,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              PhosphorIcons.shieldCheck(PhosphorIconsStyle.fill),
              color: AppColors.success,
              size: 24,
            ),
          ),
        ],
      ),
    ).animate().slideY(duration: AppAnimations.medium, begin: -0.5);
  }

  Widget _buildPaymentSummary() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.receipt(),
                color: AppColors.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'ملخص الدفع',
                style: AppTextStyles.titleLarge.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // وصف العملية
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primaryColor.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  _getPaymentTypeIcon(),
                  color: AppColors.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.description,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontFamily: AppTextStyles.arabicFont,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // تفاصيل المبلغ
          _buildAmountRow('المبلغ الأساسي', widget.amount),
          if (_selectedWallet != null) ...[
            const SizedBox(height: 8),
            _buildAmountRow(
              'رسوم ${_getSelectedWalletInfo()?.name ?? ''}',
              PaymentService.calculateFees(_selectedWallet!, widget.amount),
              isSecondary: true,
            ),
            const Divider(height: 24),
            _buildAmountRow(
              'المبلغ الإجمالي',
              PaymentService.calculateTotalAmount(
                _selectedWallet!,
                widget.amount,
              ),
              isTotal: true,
            ),
          ],
        ],
      ),
    ).animate().slideX(
      duration: AppAnimations.medium,
      delay: const Duration(milliseconds: 100),
    );
  }

  Widget _buildAmountRow(
    String label,
    double amount, {
    bool isSecondary = false,
    bool isTotal = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: isTotal
              ? AppTextStyles.titleMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                )
              : AppTextStyles.bodyMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  color: isSecondary
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
        ),
        Text(
          '${amount.toStringAsFixed(0)} ريال يمني',
          style: isTotal
              ? AppTextStyles.titleMedium.copyWith(
                  color: AppColors.primaryColor,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppTextStyles.arabicFont,
                )
              : AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                  fontFamily: AppTextStyles.arabicFont,
                  color: isSecondary
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
        ),
      ],
    );
  }

  Widget _buildWalletSelection() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.wallet(),
                color: AppColors.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'اختر طريقة الدفع',
                style: AppTextStyles.titleLarge.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          ...List.generate(_supportedWallets.length, (index) {
            final wallet = _supportedWallets[index];
            return _buildWalletOption(wallet, index);
          }),
        ],
      ),
    ).animate().slideX(
      duration: AppAnimations.medium,
      delay: const Duration(milliseconds: 200),
    );
  }

  Widget _buildWalletOption(WalletInfo wallet, int index) {
    final isSelected = _selectedWallet == wallet.id;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Neumorphism.card(
        onTap: () {
          setState(() {
            _selectedWallet = wallet.id;
            _walletNumberController.clear();
          });
        },
        padding: const EdgeInsets.all(20),
        color: isSelected ? AppColors.primaryColor.withOpacity(0.1) : null,
        child: Row(
          children: [
            // أيقونة المحفظة
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Color(
                  int.parse(wallet.color.replaceFirst('#', '0xFF')),
                ).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Color(
                    int.parse(wallet.color.replaceFirst('#', '0xFF')),
                  ).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Text(
                  wallet.name[0],
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: Color(
                      int.parse(wallet.color.replaceFirst('#', '0xFF')),
                    ),
                    fontWeight: FontWeight.w700,
                    fontFamily: AppTextStyles.arabicFont,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // معلومات المحفظة
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        wallet.name,
                        style: AppTextStyles.titleMedium.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'رسوم ${wallet.formattedFees}',
                          style: AppTextStyles.labelSmall.copyWith(
                            color: AppColors.success,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    wallet.description,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontFamily: AppTextStyles.arabicFont,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: wallet.features.take(2).map((feature) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.slate200,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          feature,
                          style: AppTextStyles.labelSmall.copyWith(
                            fontFamily: AppTextStyles.arabicFont,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // مؤشر الاختيار
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryColor
                      : AppColors.slate300,
                  width: 2,
                ),
                color: isSelected ? AppColors.primaryColor : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(PhosphorIcons.check(), color: Colors.white, size: 14)
                  : null,
            ),
          ],
        ),
      ),
    ).animate().slideX(
      duration: AppAnimations.medium,
      delay: Duration(milliseconds: 300 + (index * 100)),
    );
  }

  Widget _buildWalletNumberInput() {
    final wallet = _getSelectedWalletInfo();
    if (wallet == null) return const SizedBox();

    return GlassMorphism.card(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.phone(),
                color: AppColors.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'رقم محفظة ${wallet.name}',
                style: AppTextStyles.titleLarge.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          GlassMorphism.textField(
            controller: _walletNumberController,
            hintText: '+967xxxxxxxxx',
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
              LengthLimitingTextInputFormatter(13),
            ],
            onChanged: (value) {
              setState(() {});
            },
            prefixIcon: Icon(
              PhosphorIcons.phone(),
              color: AppColors.primaryColor,
            ),
            suffixIcon:
                _walletNumberController.text.isNotEmpty &&
                    PaymentService.validateWalletNumber(
                      wallet.id,
                      _walletNumberController.text,
                    )
                ? Icon(
                    PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                    color: AppColors.success,
                  )
                : null,
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.info.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.info.withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Icon(PhosphorIcons.info(), color: AppColors.info, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'أدخل رقم محفظة ${wallet.name} الخاص بك بالتنسيق: +967xxxxxxxxx',
                    style: AppTextStyles.bodySmall.copyWith(
                      fontFamily: AppTextStyles.arabicFont,
                      color: AppColors.info,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideY(
      duration: AppAnimations.medium,
      delay: const Duration(milliseconds: 400),
    );
  }

  Widget _buildPaymentDetails() {
    final wallet = _getSelectedWalletInfo();
    if (wallet == null) return const SizedBox();

    return GlassMorphism.card(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                PhosphorIcons.calculator(),
                color: AppColors.primaryColor,
                size: 24,
              ),
              const SizedBox(width: 12),
              Text(
                'تفاصيل الدفع',
                style: AppTextStyles.titleLarge.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // تفاصيل المحفظة
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Color(
                int.parse(wallet.color.replaceFirst('#', '0xFF')),
              ).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Color(
                  int.parse(wallet.color.replaceFirst('#', '0xFF')),
                ).withOpacity(0.2),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Text(
                      wallet.name[0],
                      style: AppTextStyles.headlineMedium.copyWith(
                        color: Color(
                          int.parse(wallet.color.replaceFirst('#', '0xFF')),
                        ),
                        fontWeight: FontWeight.w700,
                        fontFamily: AppTextStyles.arabicFont,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            wallet.name,
                            style: AppTextStyles.titleMedium.copyWith(
                              fontFamily: AppTextStyles.arabicFont,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'رسوم الخدمة: ${wallet.formattedFees}',
                            style: AppTextStyles.bodySmall.copyWith(
                              fontFamily: AppTextStyles.arabicFont,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: wallet.features.map((feature) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        feature,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontFamily: AppTextStyles.arabicFont,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().slideY(
      duration: AppAnimations.medium,
      delay: const Duration(milliseconds: 500),
    );
  }

  Widget _buildTermsAndConditions() {
    return GlassMorphism.card(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() {
                _agreedToTerms = !_agreedToTerms;
              });
            },
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: _agreedToTerms
                      ? AppColors.primaryColor
                      : AppColors.slate300,
                  width: 2,
                ),
                color: _agreedToTerms
                    ? AppColors.primaryColor
                    : Colors.transparent,
              ),
              child: _agreedToTerms
                  ? Icon(PhosphorIcons.check(), color: Colors.white, size: 14)
                  : null,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.bodyMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
                children: [
                  const TextSpan(text: 'أوافق على '),
                  TextSpan(
                    text: 'شروط وأحكام الخدمة',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  const TextSpan(text: ' و'),
                  TextSpan(
                    text: 'سياسة الخصوصية',
                    style: TextStyle(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().slideY(
      duration: AppAnimations.medium,
      delay: const Duration(milliseconds: 600),
    );
  }

  Widget _buildPaymentButton() {
    bool isValid =
        _selectedWallet != null &&
        PaymentService.validateWalletNumber(
          _selectedWallet!,
          _walletNumberController.text,
        ) &&
        _agreedToTerms;

    // Create a conditional widget based on validity
    Widget paymentButton;
    if (isValid && !_isProcessing) {
      paymentButton = GlassMorphism.button(
        onPressed: () {
          _processPayment();
        },
        width: double.infinity,
        height: 56,
        color: AppColors.primaryColor,
        child: _buildButtonContent(),
      );
    } else {
      // Disabled state - using a container instead of GlassMorphism.button to avoid null callback
      paymentButton = Container(
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          color: AppColors.slate300,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: _buildButtonContent(),
      );
    }

    return paymentButton.animate().scale(
      duration: AppAnimations.medium,
      delay: const Duration(milliseconds: 700),
    );
  }

  Widget _buildButtonContent() {
    if (_isProcessing) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'جاري المعالجة...',
            style: AppTextStyles.buttonLarge.copyWith(
              fontFamily: AppTextStyles.arabicFont,
            ),
          ),
        ],
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(PhosphorIcons.creditCard(), color: Colors.white, size: 20),
          const SizedBox(width: 12),
          Text(
            'إتمام الدفع',
            style: AppTextStyles.buttonLarge.copyWith(
              fontFamily: AppTextStyles.arabicFont,
            ),
          ),
          if (_selectedWallet != null) ...[
            const SizedBox(width: 8),
            Text(
              '(${PaymentService.calculateTotalAmount(_selectedWallet!, widget.amount).toStringAsFixed(0)} ريال)',
              style: AppTextStyles.buttonMedium.copyWith(
                fontFamily: AppTextStyles.arabicFont,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ],
      );
    }
  }

  // دوال مساعدة
  WalletInfo? _getSelectedWalletInfo() {
    if (_selectedWallet == null) return null;
    try {
      return _supportedWallets.firstWhere((w) => w.id == _selectedWallet);
    } catch (e) {
      return null;
    }
  }

  IconData _getPaymentTypeIcon() {
    switch (widget.paymentType) {
      case PaymentType.courseEnrollment:
        return PhosphorIcons.graduationCap();
      case PaymentType.appointment:
        return PhosphorIcons.calendar();
      case PaymentType.service:
        return PhosphorIcons.gear();
      case PaymentType.subscription:
        return PhosphorIcons.crown();
      default:
        return PhosphorIcons.shoppingCart();
    }
  }

  Future<void> _processPayment() async {
    if (_selectedWallet == null) return;

    setState(() {
      _isProcessing = true;
    });

    _processingController.repeat();

    try {
      // إنشاء طلب الدفع
      final paymentRequest = await PaymentService.createPaymentRequest(
        walletType: _selectedWallet!,
        amount: widget.amount,
        currency: 'YER',
        description: widget.description,
        userId: 'current_user_id', // يجب الحصول عليه من حالة المصادقة
        referenceId: widget.referenceId,
        type: widget.paymentType,
        metadata: {
          'walletNumber': _walletNumberController.text,
          ...?widget.metadata,
        },
      );

      setState(() {
        _currentPaymentRequest = paymentRequest;
      });

      // معالجة الدفع
      final response = await PaymentService.processPayment(paymentRequest);

      if (response.success && response.paymentUrl != null) {
        // فتح رابط الدفع
        await _openPaymentUrl(response.paymentUrl!);
      } else {
        _showErrorDialog(response.message);
      }
    } catch (e) {
      _showErrorDialog('حدث خطأ غير متوقع: ${e.toString()}');
    } finally {
      setState(() {
        _isProcessing = false;
      });
      _processingController.stop();
    }
  }

  Future<void> _openPaymentUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);

        // عرض شاشة انتظار النتيجة
        _showPaymentPendingDialog();
      } else {
        _showErrorDialog('لا يمكن فتح رابط الدفع');
      }
    } catch (e) {
      _showErrorDialog('خطأ في فتح رابط الدفع: ${e.toString()}');
    }
  }

  void _showPaymentPendingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  PhosphorIcons.clock(PhosphorIconsStyle.fill),
                  color: AppColors.warning,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'في انتظار إتمام الدفع',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'يرجى إتمام عملية الدفع في التطبيق المفتوح ثم العودة هنا',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pop(context);
                      },
                      height: 44,
                      color: AppColors.slate300,
                      child: Text(
                        'إلغاء',
                        style: AppTextStyles.buttonMedium.copyWith(
                          color: AppColors.textPrimary,
                          fontFamily: AppTextStyles.arabicFont,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () {
                        Navigator.pop(context);
                        _checkPaymentStatus();
                      },
                      height: 44,
                      color: AppColors.primaryColor,
                      child: Text(
                        'تحقق من الحالة',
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

  Future<void> _checkPaymentStatus() async {
    if (_currentPaymentRequest == null) return;

    // هنا يمكن إضافة منطق التحقق من حالة الدفع
    // والانتقال إلى الشاشة المناسبة حسب النتيجة
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                PhosphorIcons.warning(PhosphorIconsStyle.fill),
                color: AppColors.error,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                'خطأ في الدفع',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              GlassMorphism.button(
                onPressed: () => Navigator.pop(context),
                width: double.infinity,
                height: 44,
                color: AppColors.primaryColor,
                child: Text(
                  'حسناً',
                  style: AppTextStyles.buttonMedium.copyWith(
                    fontFamily: AppTextStyles.arabicFont,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
