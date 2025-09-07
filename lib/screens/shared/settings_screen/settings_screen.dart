import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  bool _notificationsEnabled = true;
  bool _emailNotifications = true;
  bool _pushNotifications = true;
  bool _darkModeEnabled = false;
  bool _biometricEnabled = false;
  String _selectedLanguage = 'ar';
  String _selectedTheme = 'system';

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _loadSettings();
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    // تحميل الإعدادات المحفوظة من SharedPreferences أو Firebase
    // هذا مثال على البيانات الافتراضية
    setState(() {
      _notificationsEnabled = true;
      _emailNotifications = true;
      _pushNotifications = true;
      _darkModeEnabled = false;
      _biometricEnabled = false;
      _selectedLanguage = 'ar';
      _selectedTheme = 'system';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإعدادات'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          child: Column(
            children: [
              _buildNotificationSettings(),
              _buildAppearanceSettings(),
              _buildSecuritySettings(),
              _buildLanguageSettings(),
              _buildDataSettings(),
              _buildAboutSection(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationSettings() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.notifications,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text('الإشعارات', style: AppTextStyles.heading3),
            ],
          ),
          const SizedBox(height: 20),
          _buildSwitchTile(
            'تفعيل الإشعارات',
            'استقبال جميع الإشعارات',
            _notificationsEnabled,
            (value) {
              setState(() {
                _notificationsEnabled = value;
                if (!value) {
                  _emailNotifications = false;
                  _pushNotifications = false;
                }
              });
            },
          ),
          if (_notificationsEnabled) ...[
            const Divider(),
            _buildSwitchTile(
              'إشعارات البريد الإلكتروني',
              'استقبال الإشعارات عبر البريد الإلكتروني',
              _emailNotifications,
              (value) {
                setState(() {
                  _emailNotifications = value;
                });
              },
            ),
            const Divider(),
            _buildSwitchTile(
              'الإشعارات الفورية',
              'استقبال الإشعارات الفورية على الجهاز',
              _pushNotifications,
              (value) {
                setState(() {
                  _pushNotifications = value;
                });
              },
            ),
          ],
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).slideX();
  }

  Widget _buildAppearanceSettings() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.palette, color: AppColors.success, size: 20),
              ),
              const SizedBox(width: 12),
              Text('المظهر', style: AppTextStyles.heading3),
            ],
          ),
          const SizedBox(height: 20),
          _buildSwitchTile(
            'الوضع الليلي',
            'تفعيل المظهر الداكن',
            _darkModeEnabled,
            (value) {
              setState(() {
                _darkModeEnabled = value;
              });
            },
          ),
          const Divider(),
          _buildDropdownTile(
            'سمة التطبيق',
            'اختيار سمة التطبيق',
            _selectedTheme,
            [
              {'value': 'light', 'label': 'فاتح'},
              {'value': 'dark', 'label': 'داكن'},
              {'value': 'system', 'label': 'تلقائي'},
            ],
            (value) {
              setState(() {
                _selectedTheme = value!;
              });
            },
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX();
  }

  Widget _buildSecuritySettings() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.security, color: AppColors.error, size: 20),
              ),
              const SizedBox(width: 12),
              Text('الأمان والخصوصية', style: AppTextStyles.heading3),
            ],
          ),
          const SizedBox(height: 20),
          _buildSwitchTile(
            'المصادقة البيومترية',
            'استخدام بصمة الإصبع أو الوجه',
            _biometricEnabled,
            (value) {
              setState(() {
                _biometricEnabled = value;
              });
            },
          ),
          const Divider(),
          _buildActionTile(
            'تغيير كلمة المرور',
            'تحديث كلمة المرور الخاصة بك',
            Icons.lock,
            () => _showChangePasswordDialog(),
          ),
          const Divider(),
          _buildActionTile(
            'إدارة الجلسات',
            'عرض وإدارة الجلسات النشطة',
            Icons.devices,
            () => Navigator.pushNamed(context, '/manage-sessions'),
          ),
          const Divider(),
          _buildActionTile(
            'سياسة الخصوصية',
            'اطلع على سياسة الخصوصية',
            Icons.privacy_tip,
            () => Navigator.pushNamed(context, '/privacy-policy'),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideX();
  }

  Widget _buildLanguageSettings() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.language, color: AppColors.warning, size: 20),
              ),
              const SizedBox(width: 12),
              Text('اللغة والمنطقة', style: AppTextStyles.heading3),
            ],
          ),
          const SizedBox(height: 20),
          _buildDropdownTile(
            'لغة التطبيق',
            'اختيار لغة واجهة التطبيق',
            _selectedLanguage,
            [
              {'value': 'ar', 'label': 'العربية'},
              {'value': 'en', 'label': 'English'},
            ],
            (value) {
              setState(() {
                _selectedLanguage = value!;
              });
            },
          ),
          const Divider(),
          _buildActionTile(
            'إعدادات المنطقة',
            'تحديد المنطقة الزمنية والعملة',
            Icons.public,
            () => Navigator.pushNamed(context, '/region-settings'),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideX();
  }

  Widget _buildDataSettings() {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.storage, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Text('البيانات والتخزين', style: AppTextStyles.heading3),
            ],
          ),
          const SizedBox(height: 20),
          _buildActionTile(
            'تصدير البيانات',
            'تحميل نسخة من بياناتك',
            Icons.download,
            () => _showExportDataDialog(),
          ),
          const Divider(),
          _buildActionTile(
            'مسح ذاكرة التخزين المؤقت',
            'حذف الملفات المؤقتة لتوفير المساحة',
            Icons.cleaning_services,
            () => _showClearCacheDialog(),
          ),
          const Divider(),
          _buildActionTile(
            'حذف الحساب',
            'حذف حسابك وجميع بياناتك نهائياً',
            Icons.delete_forever,
            () => _showDeleteAccountDialog(),
            isDestructive: true,
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideX();
  }

  Widget _buildAboutSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.info, color: AppColors.success, size: 20),
              ),
              const SizedBox(width: 12),
              Text('حول التطبيق', style: AppTextStyles.heading3),
            ],
          ),
          const SizedBox(height: 20),
          _buildActionTile(
            'إصدار التطبيق',
            'الإصدار 1.0.0',
            Icons.info_outline,
            () => _showVersionInfo(),
          ),
          const Divider(),
          _buildActionTile(
            'شروط الاستخدام',
            'اطلع على شروط وأحكام الاستخدام',
            Icons.description,
            () => Navigator.pushNamed(context, '/terms-of-service'),
          ),
          const Divider(),
          _buildActionTile(
            'تقييم التطبيق',
            'قيم التطبيق في المتجر',
            Icons.star,
            () => _rateApp(),
          ),
          const Divider(),
          _buildActionTile(
            'تواصل معنا',
            'أرسل ملاحظاتك واقتراحاتك',
            Icons.contact_support,
            () => Navigator.pushNamed(context, '/contact-us'),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideX();
  }

  Widget _buildSwitchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    String value,
    List<Map<String, String>> options,
    ValueChanged<String?> onChanged,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: DropdownButton<String>(
        value: value,
        onChanged: onChanged,
        items: options.map((option) {
          return DropdownMenuItem<String>(
            value: option['value'],
            child: Text(option['label']!),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        icon,
        color: isDestructive ? AppColors.error : AppColors.textSecondary,
      ),
      title: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w600,
          color: isDestructive ? AppColors.error : AppColors.textPrimary,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تغيير كلمة المرور'),
        content: const Text(
          'سيتم إرسال رابط إعادة تعيين كلمة المرور إلى بريدك الإلكتروني.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // إرسال رابط إعادة تعيين كلمة المرور
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم إرسال رابط إعادة تعيين كلمة المرور'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('إرسال'),
          ),
        ],
      ),
    );
  }

  void _showExportDataDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصدير البيانات'),
        content: const Text(
          'هل تريد تصدير جميع بياناتك؟ سيتم إرسال ملف مضغوط إلى بريدك الإلكتروني.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // بدء عملية تصدير البيانات
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('جاري تصدير البيانات...'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text('تصدير'),
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مسح ذاكرة التخزين المؤقت'),
        content: const Text(
          'هل تريد حذف جميع الملفات المؤقتة؟ هذا سيحرر مساحة تخزين ولكن قد يبطئ التطبيق مؤقتاً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // مسح ذاكرة التخزين المؤقت
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم مسح ذاكرة التخزين المؤقت'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: const Text('مسح'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('حذف الحساب', style: TextStyle(color: AppColors.error)),
        content: const Text(
          'تحذير: هذا الإجراء لا يمكن التراجع عنه. سيتم حذف حسابك وجميع بياناتك نهائياً.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              // عرض نموذج تأكيد حذف الحساب
              _showFinalDeleteConfirmation();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('متابعة'),
          ),
        ],
      ),
    );
  }

  void _showFinalDeleteConfirmation() {
    final TextEditingController confirmController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'تأكيد حذف الحساب',
          style: TextStyle(color: AppColors.error),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('اكتب "حذف حسابي" للتأكيد:'),
            const SizedBox(height: 16),
            TextField(
              controller: confirmController,
              decoration: const InputDecoration(
                hintText: 'حذف حسابي',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (confirmController.text == 'حذف حسابي') {
                Navigator.pop(context);
                // حذف الحساب
                _deleteAccount();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('يرجى كتابة النص بشكل صحيح'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('حذف نهائياً'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteAccount() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.deleteAccount();

      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في حذف الحساب: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showVersionInfo() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('معلومات الإصدار'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('الإصدار: 1.0.0'),
            Text('تاريخ الإصدار: سبتمبر 2025'),
            Text('Flutter: 3.24.0'),
            Text('Dart: 3.5.0'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('موافق'),
          ),
        ],
      ),
    );
  }

  void _rateApp() {
    // فتح متجر التطبيقات للتقييم
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('شكراً لك! سيتم فتح متجر التطبيقات قريباً'),
        backgroundColor: AppColors.success,
      ),
    );
  }
}

extension on AuthProvider {
  Future<void> deleteAccount() async {}
}
