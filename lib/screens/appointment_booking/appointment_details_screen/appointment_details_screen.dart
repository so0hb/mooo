import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../models/appointment.dart';
import '../../../providers/appointment_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_button.dart';

class AppointmentDetailsScreen extends StatefulWidget {
  final Appointment appointment;

  const AppointmentDetailsScreen({super.key, required this.appointment});

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  bool _isLoading = false;
  late Appointment _appointment;

  @override
  void initState() {
    super.initState();

    _appointment = widget.appointment;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: Curves.easeOutCubic,
          ),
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
      appBar: AppBar(
        title: const Text('تفاصيل الموعد'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              if (_canReschedule())
                const PopupMenuItem(
                  value: 'reschedule',
                  child: Row(
                    children: [
                      Icon(Icons.edit_calendar),
                      SizedBox(width: 8),
                      Text('إعادة جدولة'),
                    ],
                  ),
                ),
              if (_canCancel())
                const PopupMenuItem(
                  value: 'cancel',
                  child: Row(
                    children: [
                      Icon(Icons.cancel, color: Colors.red),
                      SizedBox(width: 8),
                      Text('إلغاء الموعد', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 8),
                    Text('مشاركة'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildStatusHeader(),
                _buildAppointmentDetails(),
                _buildProviderInfo(),
                _buildServiceInfo(),
                if (_appointment.location.isNotEmpty) _buildLocationInfo(),
                if (_appointment.notes != null &&
                    _appointment.notes!.isNotEmpty)
                  _buildNotesSection(),
                _buildActionButtons(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    Color statusColor;
    IconData statusIcon;
    String statusText;
    String statusDescription;

    switch (_appointment.status) {
      case 'pending':
        statusColor = AppColors.warning;
        statusIcon = Icons.pending;
        statusText = 'في الانتظار';
        statusDescription = 'الموعد في انتظار التأكيد من مقدم الخدمة';
        break;
      case 'confirmed':
        statusColor = AppColors.primaryColor;
        statusIcon = Icons.check_circle;
        statusText = 'مؤكد';
        statusDescription = 'تم تأكيد الموعد من مقدم الخدمة';
        break;
      case 'completed':
        statusColor = AppColors.success;
        statusIcon = Icons.task_alt;
        statusText = 'مكتمل';
        statusDescription = 'تم إنجاز الموعد بنجاح';
        break;
      case 'cancelled':
        statusColor = AppColors.error;
        statusIcon = Icons.cancel;
        statusText = 'مُلغى';
        statusDescription = 'تم إلغاء الموعد';
        break;
      default:
        statusColor = AppColors.error;
        statusIcon = Icons.help;
        statusText = 'غير معروف';
        statusDescription = 'حالة غير معروفة';
        break;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [statusColor, statusColor.withValues(alpha: 0.8)],
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(statusIcon, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 16),
          Text(
            statusText,
            style: AppTextStyles.heading2.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            statusDescription,
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ).animate().slideY(begin: -0.5, end: 0);
  }

  Widget _buildAppointmentDetails() {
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
          Text('تفاصيل الموعد', style: AppTextStyles.heading3),
          const SizedBox(height: 20),
          _buildDetailRow(
            Icons.calendar_today,
            'التاريخ',
            DateFormat('EEEE، d MMMM yyyy', 'ar').format(_appointment.dateTime),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            Icons.access_time,
            'الوقت',
            DateFormat('h:mm a', 'ar').format(_appointment.dateTime),
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            Icons.timer,
            'المدة',
            '${_appointment.duration} دقيقة',
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            Icons.payment,
            'السعر',
            '${_appointment.price.toStringAsFixed(0)} ${_appointment.currency}',
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            Icons.confirmation_number,
            'رقم الحجز',
            _appointment.id.substring(0, 8).toUpperCase(),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms).slideX();
  }

  Widget _buildProviderInfo() {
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
          Text('مقدم الخدمة', style: AppTextStyles.heading3),
          const SizedBox(height: 16),
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary.withOpacity(0.1),
                child: Text(
                  _appointment.providerName.substring(0, 1),
                  style: AppTextStyles.heading2.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _appointment.providerName,
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'مقدم خدمة معتمد',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: _contactProvider,
                icon: Icon(Icons.phone, color: AppColors.primary),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 300.ms).slideX();
  }

  Widget _buildServiceInfo() {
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
          Text('الخدمة', style: AppTextStyles.heading3),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.medical_services,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _appointment.serviceTitle,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 400.ms).slideX();
  }

  Widget _buildLocationInfo() {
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
          Text('الموقع', style: AppTextStyles.heading3),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.location_on, color: AppColors.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _appointment.location,
                  style: AppTextStyles.bodyMedium,
                ),
              ),
              IconButton(
                onPressed: _openLocation,
                icon: Icon(Icons.directions, color: AppColors.primary),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms).slideX();
  }

  Widget _buildNotesSection() {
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
          Text('الملاحظات', style: AppTextStyles.heading3),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.grey.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _appointment.notes ?? '',
              style: AppTextStyles.bodyMedium.copyWith(
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 600.ms).slideX();
  }

  Widget _buildActionButtons() {
    final isUpcoming = _appointment.dateTime.isAfter(DateTime.now());
    final canReschedule = _canReschedule();
    final canCancel = _canCancel();

    if (!isUpcoming && _appointment.status != 'pending') {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (canReschedule)
            CustomButton(
              text: 'إعادة جدولة الموعد',
              onPressed: _rescheduleAppointment,
              icon: Icons.edit_calendar,
              backgroundColor: AppColors.primary,
            ),
          if (canReschedule && canCancel) const SizedBox(height: 12),
          if (canCancel)
            CustomButton(
              text: 'إلغاء الموعد',
              onPressed: _cancelAppointment,
              icon: Icons.cancel,
              backgroundColor: AppColors.error,
            ),
        ],
      ),
    ).animate().fadeIn(delay: 700.ms).slideY();
  }

  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _canReschedule() {
    return _appointment.status == 'confirmed' &&
        _appointment.dateTime.isAfter(
          DateTime.now().add(const Duration(hours: 24)),
        );
  }

  bool _canCancel() {
    return (_appointment.status == 'pending' ||
            _appointment.status == 'confirmed') &&
        _appointment.dateTime.isAfter(DateTime.now());
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'reschedule':
        _rescheduleAppointment();
        break;
      case 'cancel':
        _cancelAppointment();
        break;
      case 'share':
        _shareAppointment();
        break;
    }
  }

  Future<void> _rescheduleAppointment() async {
    final result = await Navigator.pushNamed(
      context,
      '/reschedule-appointment',
      arguments: _appointment,
    );

    if (result == true) {
      // إعادة تحميل تفاصيل الموعد
      Navigator.pop(context, true);
    }
  }

  Future<void> _cancelAppointment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الإلغاء'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('هل أنت متأكد من إلغاء هذا الموعد؟'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: AppColors.warning, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'قد تطبق رسوم إلغاء حسب سياسة مقدم الخدمة',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لا'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('نعم، إلغاء'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() {
        _isLoading = true;
      });

      try {
        final appointmentProvider = Provider.of<AppointmentProvider>(
          context,
          listen: false,
        );

        await appointmentProvider.cancelAppointment(_appointment.id);

        setState(() {
          _appointment = Appointment(
            id: _appointment.id,
            userId: _appointment.userId,
            providerId: _appointment.providerId,
            providerName: _appointment.providerName,
            serviceType: _appointment.serviceType,
            serviceTitle: _appointment.serviceTitle,
            appointmentDate: _appointment.appointmentDate,
            status: 'cancelled',
            notes: _appointment.notes,
            location: _appointment.location,
            duration: _appointment.duration,
            price: _appointment.price,
            currency: _appointment.currency,
            createdAt: _appointment.createdAt,
            cancelledAt: DateTime.now(),
            completedAt: _appointment.completedAt,
          );
          _isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إلغاء الموعد بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطأ في إلغاء الموعد: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _shareAppointment() {
    final appointmentInfo =
        '''
تفاصيل الموعد:
الخدمة: ${_appointment.serviceTitle}
مقدم الخدمة: ${_appointment.providerName}
التاريخ: ${DateFormat('EEEE، d MMMM yyyy', 'ar').format(_appointment.dateTime)}
الوقت: ${DateFormat('h:mm a', 'ar').format(_appointment.dateTime)}
المدة: ${_appointment.duration} دقيقة
${_appointment.location.isNotEmpty ? 'الموقع: ${_appointment.location}' : ''}
رقم الحجز: ${_appointment.id.substring(0, 8).toUpperCase()}
    ''';

    // يمكن استخدام مكتبة share_plus هنا
    // Share.share(appointmentInfo);

    // للآن سنعرض الرسالة في dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('مشاركة الموعد'),
        content: SingleChildScrollView(child: Text(appointmentInfo)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  void _contactProvider() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'التواصل مع ${_appointment.providerName}',
              style: AppTextStyles.heading3,
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.phone, color: AppColors.primary),
              title: const Text('اتصال هاتفي'),
              onTap: () {
                Navigator.pop(context);
                _makePhoneCall();
              },
            ),
            ListTile(
              leading: Icon(Icons.message, color: AppColors.primary),
              title: const Text('رسالة نصية'),
              onTap: () {
                Navigator.pop(context);
                _sendSMS();
              },
            ),
            ListTile(
              leading: Icon(Icons.email, color: AppColors.primary),
              title: const Text('بريد إلكتروني'),
              onTap: () {
                Navigator.pop(context);
                _sendEmail();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _makePhoneCall() async {
    // يمكن إضافة رقم الهاتف من بيانات مقدم الخدمة
    const phoneNumber = 'tel:+966500000000';
    if (await canLaunchUrl(Uri.parse(phoneNumber))) {
      await launchUrl(Uri.parse(phoneNumber));
    }
  }

  void _sendSMS() async {
    const smsUrl = 'sms:+966500000000';
    if (await canLaunchUrl(Uri.parse(smsUrl))) {
      await launchUrl(Uri.parse(smsUrl));
    }
  }

  void _sendEmail() async {
    const emailUrl = 'mailto:provider@example.com';
    if (await canLaunchUrl(Uri.parse(emailUrl))) {
      await launchUrl(Uri.parse(emailUrl));
    }
  }

  void _openLocation() async {
    final encodedLocation = Uri.encodeComponent(_appointment.location);
    final mapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$encodedLocation';

    if (await canLaunchUrl(Uri.parse(mapsUrl))) {
      await launchUrl(Uri.parse(mapsUrl));
    }
  }
}
