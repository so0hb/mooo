/*
 * شاشة الإعدادات - تصميم عصري 2025
 * 
 * تحتوي على:
 * - إعدادات التطبيق العامة
 * - تخصيص المظهر والثيم
 * - إعدادات الإشعارات
 * - إعدادات الأمان
 * - تصميم نيومورفيزم وجلاس مورفيزم
 */

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/animations.dart';
import '../../utils/glass_morphism.dart';
import '../../utils/neumorphism.dart';
import '../../utils/upload_sample_data.dart'; // Add this import

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;

  // إعدادات التطبيق
  bool _isDarkMode = false;
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _biometricEnabled = false;
  double _fontSize = 16.0;
  String _selectedLanguage = 'العربية';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppAnimations.medium,
      vsync: this,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildAppearanceSection(),
                    const SizedBox(height: 24),
                    _buildNotificationSection(),
                    const SizedBox(height: 24),
                    _buildSecuritySection(),
                    const SizedBox(height: 24),
                    _buildLanguageSection(),
                    const SizedBox(height: 24),
                    _buildDataSection(), // Add this new section
                    const SizedBox(height: 24),
                    _buildAboutSection(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    // Pre-create the icon to avoid const context issues
    final arrowRightIcon = PhosphorIcons.arrowRight();

    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: AppGradients.primaryGradient.scale(0.8),
          ),
        ),
        title: Text(
          'الإعدادات',
          style: AppTextStyles.arabicHeadlineLarge.copyWith(
            color: Colors.white,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      leading: GlassMorphism.button(
        onPressed: () => Navigator.pop(context),
        width: 40,
        height: 40,
        color: Colors.white.withOpacity(0.2),
        child: Icon(
          arrowRightIcon,
          color: Colors.white,
          size: 20,
        ), // Use pre-created icon
      ).animate().scale(duration: AppAnimations.fast, curve: Curves.elasticOut),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppGradients.primaryGradient,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: AppTextStyles.headlineSmall.copyWith(
              fontFamily: AppTextStyles.arabicFont,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppearanceSection() {
    // Pre-create the icons to avoid const context issues
    final moonIcon = PhosphorIcons.moon();
    final textAaIcon = PhosphorIcons.textAa();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('المظهر والعرض', PhosphorIcons.palette()),

        GlassMorphism.card(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // الوضع المظلم
              _buildToggleItem(
                title: 'الوضع المظلم',
                subtitle: 'تفعيل المظهر المظلم',
                icon: moonIcon, // Use pre-created icon
                value: _isDarkMode,
                onChanged: (value) {
                  setState(() {
                    _isDarkMode = value;
                  });
                },
              ),

              const Divider(height: 32),

              // حجم الخط
              _buildSliderItem(
                title: 'حجم الخط',
                subtitle: 'تخصيص حجم النصوص',
                icon: textAaIcon, // Use pre-created icon
                value: _fontSize,
                min: 12.0,
                max: 24.0,
                onChanged: (value) {
                  setState(() {
                    _fontSize = value;
                  });
                },
              ),
            ],
          ),
        ).animate().slideY(
          duration: AppAnimations.medium,
          delay: const Duration(milliseconds: 100),
          curve: Curves.easeOutBack,
        ),
      ],
    );
  }

  Widget _buildNotificationSection() {
    // Pre-create the icons to avoid const context issues
    final bellIcon = PhosphorIcons.bell();
    final speakerIcon = PhosphorIcons.speakerHigh();
    final vibrateIcon = PhosphorIcons.vibrate();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('الإشعارات', bellIcon), // Use pre-created icon

        GlassMorphism.card(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // تفعيل الإشعارات
              _buildToggleItem(
                title: 'الإشعارات',
                subtitle: 'تلقي التنبيهات والإشعارات',
                icon: bellIcon, // Use pre-created icon
                value: _notificationsEnabled,
                onChanged: (value) {
                  setState(() {
                    _notificationsEnabled = value;
                  });
                },
              ),

              const Divider(height: 32),

              // الصوت
              _buildToggleItem(
                title: 'الصوت',
                subtitle: 'تشغيل أصوات الإشعارات',
                icon: speakerIcon, // Use pre-created icon
                value: _soundEnabled,
                onChanged: (value) {
                  setState(() {
                    _soundEnabled = value;
                  });
                },
                enabled: _notificationsEnabled,
              ),

              const Divider(height: 32),

              // الاهتزاز
              _buildToggleItem(
                title: 'الاهتزاز',
                subtitle: 'تفعيل الاهتزاز مع الإشعارات',
                icon: vibrateIcon, // Use pre-created icon
                value: _vibrationEnabled,
                onChanged: (value) {
                  setState(() {
                    _vibrationEnabled = value;
                  });
                },
                enabled: _notificationsEnabled,
              ),
            ],
          ),
        ).animate().slideY(
          duration: AppAnimations.medium,
          delay: const Duration(milliseconds: 200),
          curve: Curves.easeOutBack,
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    // Pre-create the icons to avoid const context issues
    final shieldIcon = PhosphorIcons.shield();
    final fingerprintIcon = PhosphorIcons.fingerprint();
    final keyIcon = PhosphorIcons.key();
    final clockIcon = PhosphorIcons.clockCounterClockwise();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'الأمان والخصوصية',
          shieldIcon,
        ), // Use pre-created icon

        GlassMorphism.card(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // المصادقة البيومترية
              _buildToggleItem(
                title: 'المصادقة البيومترية',
                subtitle: 'استخدام بصمة الإصبع أو الوجه',
                icon: fingerprintIcon, // Use pre-created icon
                value: _biometricEnabled,
                onChanged: (value) {
                  setState(() {
                    _biometricEnabled = value;
                  });
                },
              ),

              const Divider(height: 32),

              // تغيير كلمة المرور
              _buildActionItem(
                title: 'تغيير كلمة المرور',
                subtitle: 'تحديث كلمة مرور الحساب',
                icon: keyIcon, // Use pre-created icon
                onTap: () {
                  _showChangePasswordDialog();
                },
              ),

              const Divider(height: 32),

              // سجل النشاط
              _buildActionItem(
                title: 'سجل النشاط',
                subtitle: 'عرض تاريخ تسجيل الدخول',
                icon: clockIcon, // Use pre-created icon
                onTap: () {
                  // عرض سجل النشاط
                },
              ),
            ],
          ),
        ).animate().slideY(
          duration: AppAnimations.medium,
          delay: const Duration(milliseconds: 300),
          curve: Curves.easeOutBack,
        ),
      ],
    );
  }

  Widget _buildLanguageSection() {
    // Pre-create the icon to avoid const context issues
    final globeIcon = PhosphorIcons.globe();
    final translateIcon = PhosphorIcons.translate();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'اللغة والمنطقة',
          globeIcon,
        ), // Use pre-created icon

        GlassMorphism.card(
          padding: const EdgeInsets.all(20),
          child: _buildActionItem(
            title: 'اللغة',
            subtitle: _selectedLanguage,
            icon: translateIcon, // Use pre-created icon
            onTap: () {
              _showLanguageDialog();
            },
          ),
        ).animate().slideY(
          duration: AppAnimations.medium,
          delay: const Duration(milliseconds: 400),
          curve: Curves.easeOutBack,
        ),
      ],
    );
  }

  // Add this new section for data management
  Widget _buildDataSection() {
    // Pre-create the icon to avoid const context issues
    final databaseIcon = PhosphorIcons.database();
    final uploadIcon = PhosphorIcons.upload();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'إدارة البيانات',
          databaseIcon,
        ), // Use pre-created icon

        GlassMorphism.card(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // رفع بيانات العينة
              _buildActionItem(
                title: 'رفع بيانات العينة',
                subtitle: 'رفع بيانات العينة إلى Firebase',
                icon: uploadIcon, // Use pre-created icon
                onTap: () async {
                  // Show loading dialog
                  final primaryColorAnimation = AlwaysStoppedAnimation<Color>(
                    AppColors.primaryColor,
                  );

                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (context) => Dialog(
                      backgroundColor: Colors.transparent,
                      child: GlassMorphism.dialog(
                        width: 200,
                        height: 150,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor:
                                  primaryColorAnimation, // Use pre-created animation
                            ),
                            const SizedBox(height: 20),
                            Text(
                              'جاري رفع البيانات...',
                              style: AppTextStyles.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );

                  try {
                    // Upload sample data
                    await SampleDataUploader.uploadAllSampleData();

                    // Close loading dialog
                    Navigator.pop(context);

                    // Show success message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'تم رفع بيانات العينة بنجاح!',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: AppColors.success,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  } catch (e) {
                    // Close loading dialog
                    Navigator.pop(context);

                    // Show error message
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'حدث خطأ أثناء رفع البيانات: $e',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        backgroundColor: AppColors.error,
                        duration: const Duration(seconds: 5),
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ).animate().slideY(
          duration: AppAnimations.medium,
          delay: const Duration(milliseconds: 450),
          curve: Curves.easeOutBack,
        ),
      ],
    );
  }

  Widget _buildAboutSection() {
    // Pre-create the icons to avoid const context issues
    final infoIcon = PhosphorIcons.info();
    final tagIcon = PhosphorIcons.tag();
    final fileTextIcon = PhosphorIcons.fileText();
    final lockIcon = PhosphorIcons.lock();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('حول التطبيق', infoIcon), // Use pre-created icon

        GlassMorphism.card(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              _buildActionItem(
                title: 'الإصدار',
                subtitle: '1.0.0',
                icon: tagIcon, // Use pre-created icon
                onTap: () {},
              ),

              const Divider(height: 32),

              _buildActionItem(
                title: 'شروط الاستخدام',
                subtitle: 'قراءة الشروط والأحكام',
                icon: fileTextIcon, // Use pre-created icon
                onTap: () {},
              ),

              const Divider(height: 32),

              _buildActionItem(
                title: 'سياسة الخصوصية',
                subtitle: 'معرفة كيفية حماية بياناتك',
                icon: lockIcon, // Use pre-created icon
                onTap: () {},
              ),
            ],
          ),
        ).animate().slideY(
          duration: AppAnimations.medium,
          delay: const Duration(milliseconds: 500),
          curve: Curves.easeOutBack,
        ),
      ],
    );
  }

  Widget _buildToggleItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: enabled
                ? AppColors.primaryColor.withOpacity(0.1)
                : AppColors.slate200,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: enabled ? AppColors.primaryColor : AppColors.textTertiary,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.titleMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  fontWeight: FontWeight.w600,
                  color: enabled
                      ? AppColors.textPrimary
                      : AppColors.textTertiary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: AppTextStyles.bodySmall.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                  color: enabled
                      ? AppColors.textSecondary
                      : AppColors.textTertiary,
                ),
              ),
            ],
          ),
        ),
        Neumorphism.toggle(
          value: value && enabled,
          onChanged: enabled ? onChanged : (_) {},
          activeColor: AppColors.primaryColor,
        ),
      ],
    );
  }

  Widget _buildSliderItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: AppColors.primaryColor, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontFamily: AppTextStyles.arabicFont,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodySmall.copyWith(
                      fontFamily: AppTextStyles.arabicFont,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${value.round()}',
              style: AppTextStyles.labelMedium.copyWith(
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Neumorphism.slider(
          value: value,
          min: min,
          max: max,
          onChanged: onChanged,
          activeColor: AppColors.primaryColor,
        ),
      ],
    );
  }

  Widget _buildActionItem({
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primaryColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontFamily: AppTextStyles.arabicFont,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: AppTextStyles.bodySmall.copyWith(
                    fontFamily: AppTextStyles.arabicFont,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            PhosphorIcons.caretLeft(),
            color: AppColors.textSecondary,
            size: 16,
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 350,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تغيير كلمة المرور',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 24),
              GlassMorphism.textField(
                hintText: 'كلمة المرور الحالية',
                obscureText: true,
                keyboardType: TextInputType.text,
                inputFormatters: [],
              ),
              const SizedBox(height: 16),
              GlassMorphism.textField(
                hintText: 'كلمة المرور الجديدة',
                obscureText: true,
                keyboardType: TextInputType.text,
                inputFormatters: [],
              ),
              const SizedBox(height: 16),
              GlassMorphism.textField(
                hintText: 'تأكيد كلمة المرور الجديدة',
                obscureText: true,
                keyboardType: TextInputType.text,
                inputFormatters: [],
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: GlassMorphism.button(
                      onPressed: () => Navigator.pop(context),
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
                        // تنفيذ تغيير كلمة المرور
                      },
                      height: 44,
                      color: AppColors.primaryColor,
                      child: Text(
                        'حفظ',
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

  void _showLanguageDialog() {
    final languages = ['العربية', 'English', 'Français'];

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: GlassMorphism.dialog(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'اختيار اللغة',
                style: AppTextStyles.headlineMedium.copyWith(
                  fontFamily: AppTextStyles.arabicFont,
                ),
              ),
              const SizedBox(height: 24),
              ...languages.map((language) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Neumorphism.radio<String>(
                    value: language,
                    groupValue: _selectedLanguage,
                    onChanged: (value) {
                      setState(() {
                        _selectedLanguage = value;
                      });
                      Navigator.pop(context);
                    },
                  ),
                );
              }).toList(),
            ],
          ),
        ),
      ),
    );
  }
}
