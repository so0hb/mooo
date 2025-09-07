import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/notification_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  bool _courseNotifications = true;
  bool _appointmentNotifications = true;
  bool _taskNotifications = true;
  bool _systemNotifications = true;

  @override
  void initState() {
    super.initState();
    // Load current settings from provider
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCurrentSettings();
    });
  }

  void _loadCurrentSettings() {
    final notificationProvider = Provider.of<NotificationProvider>(
      context,
      listen: false,
    );
    // In a real app, you would load settings from shared preferences or Firestore
    setState(() {
      _notificationsEnabled = notificationProvider.notificationsEnabled;
      _soundEnabled = notificationProvider.soundEnabled;
      _vibrationEnabled = notificationProvider.vibrationEnabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات الإشعارات'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // General Notifications Toggle
          _buildSectionHeader('الإعدادات العامة'),
          _buildToggleItem(
            title: 'تفعيل الإشعارات',
            subtitle: 'تلقي الإشعارات من التطبيق',
            value: _notificationsEnabled,
            onChanged: (value) {
              setState(() {
                _notificationsEnabled = value;
              });
              // Save to provider
              final notificationProvider = Provider.of<NotificationProvider>(
                context,
                listen: false,
              );
              notificationProvider.setNotificationsEnabled(value);
            },
          ),
          const SizedBox(height: 16),
          _buildToggleItem(
            title: 'الصوت',
            subtitle: 'تشغيل صوت عند استلام إشعار',
            value: _soundEnabled,
            onChanged: (value) {
              setState(() {
                _soundEnabled = value;
              });
              // Save to provider
              final notificationProvider = Provider.of<NotificationProvider>(
                context,
                listen: false,
              );
              notificationProvider.setSoundEnabled(value);
            },
          ),
          const SizedBox(height: 16),
          _buildToggleItem(
            title: 'الاهتزاز',
            subtitle: 'اهتزاز الجهاز عند استلام إشعار',
            value: _vibrationEnabled,
            onChanged: (value) {
              setState(() {
                _vibrationEnabled = value;
              });
              // Save to provider
              final notificationProvider = Provider.of<NotificationProvider>(
                context,
                listen: false,
              );
              notificationProvider.setVibrationEnabled(value);
            },
          ),

          const SizedBox(height: 32),

          // Notification Categories
          _buildSectionHeader('أنواع الإشعارات'),
          _buildToggleItem(
            title: 'إشعارات الدورات',
            subtitle: 'الإشعارات المتعلقة بالدورات التعليمية',
            value: _courseNotifications,
            onChanged: (value) {
              setState(() {
                _courseNotifications = value;
              });
              // Save to provider
            },
          ),
          const SizedBox(height: 16),
          _buildToggleItem(
            title: 'إشعارات المواعيد',
            subtitle: 'الإشعارات المتعلقة بالمواعيد والاجتماعات',
            value: _appointmentNotifications,
            onChanged: (value) {
              setState(() {
                _appointmentNotifications = value;
              });
              // Save to provider
            },
          ),
          const SizedBox(height: 16),
          _buildToggleItem(
            title: 'إشعارات المهام',
            subtitle: 'الإشعارات المتعلقة بالمهام والمشاريع',
            value: _taskNotifications,
            onChanged: (value) {
              setState(() {
                _taskNotifications = value;
              });
              // Save to provider
            },
          ),
          const SizedBox(height: 16),
          _buildToggleItem(
            title: 'إشعارات النظام',
            subtitle: 'الإشعارات المتعلقة بتحديثات النظام',
            value: _systemNotifications,
            onChanged: (value) {
              setState(() {
                _systemNotifications = value;
              });
              // Save to provider
            },
          ),

          const SizedBox(height: 32),

          // Notification Preferences
          _buildSectionHeader('تفضيلات الإشعارات'),
          _buildPreferenceItem(
            title: 'وقت عدم الإزعاج',
            subtitle: 'لا ترسل إشعارات في هذا الوقت',
            trailing: const Text('9:00 م - 8:00 ص'),
            onTap: _showDoNotDisturbDialog,
          ),
          const SizedBox(height: 16),
          _buildPreferenceItem(
            title: 'تكرار الإشعارات',
            subtitle: 'عدد مرات تكرار الإشعارات المهمة',
            trailing: const Text('مرة واحدة'),
            onTap: _showRepeatDialog,
          ),

          const SizedBox(height: 32),

          // Reset Settings Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _resetSettings,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'إعادة تعيين الإعدادات',
                style: AppTextStyles.buttonLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Text(
        title,
        style: AppTextStyles.headingSmall.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildToggleItem({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        title: Text(
          title,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
        trailing: Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _buildPreferenceItem({
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        title: Text(
          title,
          style: AppTextStyles.titleMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(subtitle, style: AppTextStyles.bodySmall),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }

  void _showDoNotDisturbDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('وقت عدم الإزعاج'),
        content: const Text('اختر الوقت الذي لا تريد تلقي إشعارات فيه'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Save settings
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _showRepeatDialog() {
    final repeatOptions = ['مرة واحدة', 'مرتين', 'ثلاث مرات', 'بشكل مستمر'];
    String selectedOption = repeatOptions[0];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تكرار الإشعارات'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: repeatOptions
                  .map(
                    (option) => RadioListTile<String>(
                      title: Text(option),
                      value: option,
                      groupValue: selectedOption,
                      onChanged: (value) {
                        setState(() {
                          selectedOption = value!;
                        });
                      },
                    ),
                  )
                  .toList(),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Save settings
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _resetSettings() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد إعادة التعيين'),
        content: const Text(
          'هل أنت متأكد من رغبتك في إعادة تعيين جميع إعدادات الإشعارات؟',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _notificationsEnabled = true;
                _soundEnabled = true;
                _vibrationEnabled = true;
                _courseNotifications = true;
                _appointmentNotifications = true;
                _taskNotifications = true;
                _systemNotifications = true;
              });
              // Save to provider
              final notificationProvider = Provider.of<NotificationProvider>(
                context,
                listen: false,
              );
              notificationProvider.resetSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تمت إعادة تعيين الإعدادات بنجاح'),
                ),
              );
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }
}
