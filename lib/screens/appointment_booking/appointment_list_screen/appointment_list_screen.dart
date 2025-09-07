import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../models/appointment.dart';
import '../../../providers/appointment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_button.dart';
import '../book_appointment_screen/book_appointment_screen.dart';
import '../appointment_details_screen/appointment_details_screen.dart';

class AppointmentListScreen extends StatefulWidget {
  const AppointmentListScreen({super.key});

  @override
  State<AppointmentListScreen> createState() => _AppointmentListScreenState();
}

class _AppointmentListScreenState extends State<AppointmentListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool _isLoading = false;
  bool _isCalendarView = false;
  String? _errorMessage;
  Map<String, dynamic> _filterOptions = {'status': 'all', 'provider': 'all'};

  List<Appointment> _upcomingAppointments = [];
  List<Appointment> _pastAppointments = [];
  List<Appointment> _cancelledAppointments = [];
  Map<DateTime, List<Appointment>> _appointmentsByDate = {};

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _loadAppointments();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadAppointments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final appointmentProvider = Provider.of<AppointmentProvider>(
        context,
        listen: false,
      );

      // Fix: Use currentUser instead of user
      final userId = authProvider.currentUser!.uid;

      // Fix: Load appointments using the existing method
      await appointmentProvider.loadUserAppointments();
      final allAppointments = appointmentProvider.userAppointments;

      // Separate appointments by type
      _upcomingAppointments = allAppointments
          .where(
            (appointment) =>
                (appointment.isPending || appointment.isConfirmed) &&
                appointment.appointmentDate.isAfter(DateTime.now()),
          )
          .toList();

      _pastAppointments = allAppointments
          .where(
            (appointment) =>
                appointment.isCompleted ||
                appointment.appointmentDate.isBefore(DateTime.now()),
          )
          .toList();

      _cancelledAppointments = allAppointments
          .where((appointment) => appointment.isCancelled)
          .toList();

      // Group appointments by date for calendar
      final appointmentsByDate = <DateTime, List<Appointment>>{};
      for (var appointment in allAppointments) {
        final date = DateTime(
          appointment.appointmentDate.year,
          appointment.appointmentDate.month,
          appointment.appointmentDate.day,
        );
        if (appointmentsByDate.containsKey(date)) {
          appointmentsByDate[date]!.add(appointment);
        } else {
          appointmentsByDate[date] = [appointment];
        }
      }
      _appointmentsByDate = appointmentsByDate;

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'حدث خطأ أثناء تحميل المواعيد: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مواعيدي'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(_isCalendarView ? Icons.list : Icons.calendar_month),
            onPressed: () {
              setState(() {
                _isCalendarView = !_isCalendarView;
              });
            },
          ),
        ],
        bottom: _isCalendarView
            ? null
            : TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withOpacity(0.7),
                tabs: [
                  Tab(
                    text: 'القادمة',
                    icon: Badge(
                      label: Text('${_upcomingAppointments.length}'),
                      child: const Icon(Icons.schedule),
                    ),
                  ),
                  Tab(
                    text: 'السابقة',
                    icon: Badge(
                      label: Text('${_pastAppointments.length}'),
                      child: const Icon(Icons.history),
                    ),
                  ),
                  Tab(
                    text: 'المُلغاة',
                    icon: Badge(
                      label: Text('${_cancelledAppointments.length}'),
                      child: const Icon(Icons.cancel),
                    ),
                  ),
                ],
              ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : FadeTransition(
              opacity: _fadeAnimation,
              child: _isCalendarView ? _buildCalendarView() : _buildListView(),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookAppointmentScreen(),
          ),
        ).then((_) => _loadAppointments()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('حجز موعد'),
      ),
    );
  }

  Widget _buildListView() {
    return TabBarView(
      controller: _tabController,
      children: [_buildUpcomingTab(), _buildPastTab(), _buildCancelledTab()],
    );
  }

  Widget _buildCalendarView() {
    return Column(
      children: [
        Container(
          color: Colors.white,
          child: TableCalendar<Appointment>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) {
              return isSameDay(_selectedDay, day);
            },
            calendarFormat: _calendarFormat,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: (day) {
              return _appointmentsByDate[day] ?? [];
            },
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, date, events) {
                if (events.isEmpty) return const SizedBox.shrink();

                return Container(
                  margin: const EdgeInsets.all(1),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '${events.length}',
                    style: AppTextStyles.caption.copyWith(
                      color: Colors.white,
                      fontSize: 10,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const Divider(height: 1),
        _buildSelectedDateHeader(),
        Expanded(child: _buildSelectedDayAppointments()),
      ],
    );
  }

  Widget _buildSelectedDateHeader() {
    if (_selectedDay == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.calendar_today,
              color: Colors.white,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              DateFormat('EEEE، d MMMM yyyy', 'ar').format(_selectedDay!),
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDayAppointments() {
    final appointments = _appointmentsByDate[_selectedDay] ?? [];

    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              'لا توجد مواعيد في هذا اليوم',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              DateFormat('EEEE، d MMMM yyyy', 'ar').format(_selectedDay!),
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        final appointment = appointments[index];
        return _buildAppointmentCard(appointment, index);
      },
    );
  }

  Widget _buildUpcomingTab() {
    if (_upcomingAppointments.isEmpty) {
      return _buildEmptyState(
        icon: Icons.schedule,
        title: 'لا توجد مواعيد قادمة',
        subtitle: 'احجز موعدك الأول للبدء',
        actionText: 'حجز موعد',
        onAction: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookAppointmentScreen(),
          ),
        ).then((_) => _loadAppointments()),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _upcomingAppointments.length,
        itemBuilder: (context, index) {
          final appointment = _upcomingAppointments[index];
          return _buildAppointmentCard(appointment, index);
        },
      ),
    );
  }

  Widget _buildPastTab() {
    if (_pastAppointments.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'لا توجد مواعيد سابقة',
        subtitle: 'ستظهر هنا المواعيد التي تمت',
        actionText: 'حجز موعد جديد',
        onAction: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookAppointmentScreen(),
          ),
        ).then((_) => _loadAppointments()),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _pastAppointments.length,
        itemBuilder: (context, index) {
          final appointment = _pastAppointments[index];
          return _buildAppointmentCard(appointment, index);
        },
      ),
    );
  }

  Widget _buildCancelledTab() {
    if (_cancelledAppointments.isEmpty) {
      return _buildEmptyState(
        icon: Icons.cancel_outlined,
        title: 'لا توجد مواعيد مُلغاة',
        subtitle: 'ستظهر هنا المواعيد التي تم إلغاؤها',
        actionText: 'حجز موعد جديد',
        onAction: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const BookAppointmentScreen(),
          ),
        ).then((_) => _loadAppointments()),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadAppointments,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _cancelledAppointments.length,
        itemBuilder: (context, index) {
          final appointment = _cancelledAppointments[index];
          return _buildAppointmentCard(appointment, index);
        },
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 64, color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            subtitle,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: Text(actionText),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  Widget _buildAppointmentCard(Appointment appointment, int index) {
    final isUpcoming = appointment.appointmentDate.isAfter(DateTime.now());
    final isCancelled = appointment.status == 'cancelled';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          appointment.serviceTitle,
          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              appointment.providerName,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat(
                    'd MMM yyyy',
                    'ar',
                  ).format(appointment.appointmentDate),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  DateFormat(
                    'h:mm a',
                    'ar',
                  ).format(appointment.appointmentDate),
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(appointment.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                appointment.statusText,
                style: AppTextStyles.bodySmall.copyWith(
                  color: _getStatusColor(appointment.status),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: AppColors.primary,
          size: 16,
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AppointmentDetailsScreen(appointment: appointment),
            ),
          );
        },
      ),
    ).animate().fadeIn(delay: (index * 50).ms);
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
        return AppColors.primary;
      default:
        return AppColors.grey;
    }
  }

  Future<void> _rescheduleAppointment(Appointment appointment) async {
    final result = await Navigator.pushNamed(
      context,
      '/reschedule-appointment',
      arguments: appointment,
    );

    if (result == true) {
      _loadAppointments();
    }
  }

  Future<void> _cancelAppointment(Appointment appointment) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد الإلغاء'),
        content: const Text('هل أنت متأكد من إلغاء هذا الموعد؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('لا'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('نعم'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final appointmentProvider = Provider.of<AppointmentProvider>(
          context,
          listen: false,
        );

        await appointmentProvider.cancelAppointment(appointment.id);
        await _loadAppointments();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم إلغاء الموعد بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      } catch (e) {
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
}
