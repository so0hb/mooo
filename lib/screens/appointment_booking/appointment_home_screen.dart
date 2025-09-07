/*
 * ملف appointment_home_screen.dart - الشاشة الرئيسية لقسم المواعيد
 * 
 * ماذا تفعل هذه الشاشة:
 * 1. تعرض المواعيد القادمة والسابقة
 * 2. تحتوي على زر لحجز موعد جديد
 * 3. تعرض مقدمي الخدمات المتاحين
 * 4. تدعم البحث والتصفية
 * 5. تظهر حالة المواعيد المختلفة
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/appointment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/colors.dart';
import '../../utils/text_styles.dart';
import '../../utils/constants.dart';
import '../../widgets/custom_card.dart';
import '../../widgets/custom_button.dart';

class AppointmentHomeScreen extends StatefulWidget {
  const AppointmentHomeScreen({super.key});

  @override
  State<AppointmentHomeScreen> createState() => _AppointmentHomeScreenState();
}

class _AppointmentHomeScreenState extends State<AppointmentHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initializeAnimation();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  void _initializeAnimation() {
    _animationController = AnimationController(
      duration: AppConstants.animationDurationMedium,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  void _loadData() {
    final appointmentProvider = Provider.of<AppointmentProvider>(
      context,
      listen: false,
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    appointmentProvider.setCurrentUserId(authProvider.userId);
    appointmentProvider.loadServiceProviders();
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
        title: const Text('حجز المواعيد'),
        backgroundColor: AppColors.appointmentColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.pushNamed(context, '/book-appointment');
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.backgroundGradient,
        ),
        child: AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppConstants.spacingLarge),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuickActionsSection(),
                    const SizedBox(height: AppConstants.spacingXLarge),
                    _buildUpcomingAppointmentsSection(),
                    const SizedBox(height: AppConstants.spacingXLarge),
                    _buildServiceProvidersSection(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الإجراءات السريعة',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: AppConstants.spacingMedium),
        Row(
          children: [
            Expanded(
              child: ActionCard(
                title: 'حجز موعد جديد',
                description: 'احجز موعدك مع مقدم الخدمة المناسب',
                icon: Icons.add_circle_outline,
                color: AppColors.primary,
                buttonText: 'حجز الآن',
                onPressed: () {
                  Navigator.pushNamed(context, '/book-appointment');
                },
              ),
            ),
            const SizedBox(width: AppConstants.spacingMedium),
            Expanded(
              child: ActionCard(
                title: 'مواعيدي',
                description: 'عرض وإدارة مواعيدك الحالية',
                icon: Icons.calendar_today,
                color: AppColors.primaryColor,
                buttonText: 'عرض',
                onPressed: () {
                  Navigator.pushNamed(context, '/appointments');
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildUpcomingAppointmentsSection() {
    return Consumer<AppointmentProvider>(
      builder: (context, appointmentProvider, child) {
        final upcomingAppointments = appointmentProvider.userAppointments
            .where(
              (appointment) =>
                  appointment.appointmentDate.isAfter(DateTime.now()) &&
                  !appointment.isCancelled,
            )
            .take(3)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'المواعيد القادمة',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (upcomingAppointments.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/appointments');
                    },
                    child: const Text('عرض الكل'),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMedium),

            if (upcomingAppointments.isEmpty)
              CustomCard(
                child: Column(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 64,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(height: AppConstants.spacingMedium),
                    Text(
                      'لا توجد مواعيد قادمة',
                      style: AppTextStyles.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingSmall),
                    Text(
                      'احجز موعدك الأول الآن',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spacingLarge),
                    CustomButton(
                      text: 'حجز موعد',
                      onPressed: () {
                        Navigator.pushNamed(context, '/book-appointment');
                      },
                      gradient: AppColors.appointmentGradient,
                    ),
                  ],
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: upcomingAppointments.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppConstants.spacingMedium),
                itemBuilder: (context, index) {
                  final appointment = upcomingAppointments[index];
                  return CustomCard(
                    onTap: () {
                      // عرض تفاصيل الموعد
                      // Navigator.pushNamed(context, '/appointment-details');
                      // For now, we'll navigate to the appointments list screen
                      Navigator.pushNamed(context, '/appointments');
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              appointment.providerName,
                              style: AppTextStyles.bodyLarge.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppConstants.spacingSmall,
                                vertical: AppConstants.spacingXSmall,
                              ),
                              decoration: BoxDecoration(
                                color: _getStatusColor(
                                  appointment.status as String,
                                ).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusSmall,
                                ),
                              ),
                              child: Text(
                                appointment.statusText,
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: _getStatusColor(
                                    appointment.status as String,
                                  ),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingSmall),
                        Text(
                          appointment.serviceType,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spacingSmall),
                        Row(
                          children: [
                            Icon(
                              Icons.access_time,
                              size: 16,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDateTime(appointment.appointmentDate),
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (appointment.notes != null &&
                            appointment.notes!.isNotEmpty) ...[
                          const SizedBox(height: AppConstants.spacingSmall),
                          Text(
                            'ملاحظات: ${appointment.notes}',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildServiceProvidersSection() {
    return Consumer<AppointmentProvider>(
      builder: (context, appointmentProvider, child) {
        final providers = appointmentProvider.serviceProviders.take(5).toList();

        if (providers.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'مقدمو الخدمات المميزون',
                  style: AppTextStyles.headlineSmall.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/provider-details');
                  },
                  child: const Text('عرض الكل'),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMedium),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: providers.length,
                itemBuilder: (context, index) {
                  final provider = providers[index];
                  return Container(
                    width: 180,
                    margin: const EdgeInsets.only(
                      right: AppConstants.spacingMedium,
                    ),
                    child: CustomCard(
                      onTap: () {
                        appointmentProvider.selectProvider(provider);
                        // فتح تفاصيل مقدم الخدمة
                        Navigator.pushNamed(context, '/provider-details');
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: NetworkImage(provider.imageUrl),
                            backgroundColor: AppColors.grey300,
                            onBackgroundImageError: (error, stackTrace) {},
                            child: provider.imageUrl.isEmpty
                                ? const Icon(Icons.person)
                                : null,
                          ),
                          const SizedBox(height: AppConstants.spacingMedium),
                          Text(
                            provider.name,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: AppConstants.spacingXSmall),
                          Text(
                            provider.category,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppConstants.spacingSmall),
                          Row(
                            children: [
                              Icon(
                                Icons.star,
                                color: AppColors.warning,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                provider.formattedRating,
                                style: AppTextStyles.bodySmall.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '(${provider.reviewsCount})',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            child: CustomButton(
                              text: 'حجز موعد',
                              onPressed: () {
                                appointmentProvider.selectProvider(provider);
                                // فتح شاشة حجز موعد مع هذا المقدم
                                Navigator.pushNamed(
                                  context,
                                  '/book-appointment',
                                );
                              },
                              backgroundColor: AppColors.appointmentColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'confirmed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      case 'completed':
        return AppColors.info;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = dateTime.difference(now);

    if (difference.inDays == 0) {
      return 'اليوم ${_formatTime(dateTime)}';
    } else if (difference.inDays == 1) {
      return 'غداً ${_formatTime(dateTime)}';
    } else {
      return '${dateTime.day}/${dateTime.month} ${_formatTime(dateTime)}';
    }
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'م' : 'ص';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return '$displayHour:$minute $period';
  }
}
