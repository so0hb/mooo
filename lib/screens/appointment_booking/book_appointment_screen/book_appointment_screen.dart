import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../models/appointment.dart';
import '../../../models/service_provider.dart';
import '../../../providers/appointment_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_button.dart';
import '../service_providers_screen/service_providers_screen.dart';

class BookAppointmentScreen extends StatefulWidget {
  final ServiceProvider? preSelectedProvider;
  final String? preSelectedService;

  const BookAppointmentScreen({
    super.key,
    this.preSelectedProvider,
    this.preSelectedService,
  });

  @override
  State<BookAppointmentScreen> createState() => _BookAppointmentScreenState();
}

class _BookAppointmentScreenState extends State<BookAppointmentScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _notesController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  int _currentPage = 0;
  ServiceProvider? _selectedProvider;
  String? _selectedService;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _isLoading = false;
  String? _errorMessage;

  List<ServiceProvider> _providers = [];
  List<String> _services = [];

  @override
  void initState() {
    super.initState();

    // تعيين القيم المحددة مسبقاً
    _selectedProvider = widget.preSelectedProvider;
    _selectedService = widget.preSelectedService;

    _loadInitialData();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final appointmentProvider = Provider.of<AppointmentProvider>(
        context,
        listen: false,
      );

      // تحميل مقدمي الخدمة
      await appointmentProvider.loadServiceProviders();
      final providers = appointmentProvider.serviceProviders;

      setState(() {
        _providers = providers;
        _isLoading = false;
      });

      // إذا كان هناك مقدم خدمة محدد مسبقاً، تحميل خدماته
      if (_selectedProvider != null) {
        await _loadProviderServices(_selectedProvider!.id);
        _currentPage = 1;
        _pageController.animateToPage(
          1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل البيانات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadProviders() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final appointmentProvider = Provider.of<AppointmentProvider>(
        context,
        listen: false,
      );

      // Load service providers using the existing method
      await appointmentProvider.loadServiceProviders();
      setState(() {
        _providers = appointmentProvider.serviceProviders;
        _isLoading = false;
      });

      // If there's a pre-selected provider, select it
      if (widget.preSelectedProvider != null) {
        _selectProvider(widget.preSelectedProvider!);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'حدث خطأ أثناء تحميل مقدمي الخدمات: $e';
      });
    }
  }

  Future<void> _loadProviderServices(String providerId) async {
    try {
      final appointmentProvider = Provider.of<AppointmentProvider>(
        context,
        listen: false,
      );

      // الحصول على الخدمات من مزود الخدمة
      final provider = _providers.firstWhere((p) => p.id == providerId);
      final services = provider.services;

      setState(() {
        _services = services;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل الخدمات: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _loadServices(ServiceProvider provider) {
    setState(() {
      _services = provider.services;

      // If there's a pre-selected service, select it
      if (widget.preSelectedService != null &&
          provider.services.contains(widget.preSelectedService)) {
        _selectedService = widget.preSelectedService;
      } else if (provider.services.isNotEmpty) {
        _selectedService = provider.services.first;
      }
    });
  }

  void _selectProvider(ServiceProvider provider) {
    setState(() {
      _selectedProvider = provider;
      _selectedService = null;
      _selectedDate = null;
      _selectedTime = null;
    });

    _loadServices(provider);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حجز موعد'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _buildStepIndicator(),
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _buildProviderSelectionStep(),
                      _buildServiceSelectionStep(),
                      _buildDateTimeSelectionStep(),
                      _buildDetailsStep(),
                      _buildConfirmationStep(),
                    ],
                  ),
                ),
                _buildNavigationButtons(),
              ],
            ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: List.generate(5, (index) {
          final isActive = index <= _currentPage;
          final isCompleted = index < _currentPage;

          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isActive
                        ? Colors.white
                        : Colors.white.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: isCompleted
                        ? Icon(Icons.check, color: AppColors.primary, size: 18)
                        : Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isActive
                                  ? AppColors.primary
                                  : Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                if (index < 4)
                  Expanded(
                    child: Container(
                      height: 2,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: isCompleted
                          ? Colors.white
                          : Colors.white.withOpacity(0.3),
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    ).animate().slideY(begin: -1, end: 0);
  }

  Widget _buildProviderSelectionStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('اختر مقدم الخدمة', style: AppTextStyles.heading2),
          const SizedBox(height: 8),
          Text(
            'اختر مقدم الخدمة المناسب لاحتياجاتك',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              itemCount: _providers.length,
              itemBuilder: (context, index) {
                final provider = _providers[index];
                final isSelected = _selectedProvider?.id == provider.id;

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.grey.withOpacity(0.3),
                      width: isSelected ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () async {
                      setState(() {
                        _selectedProvider = provider;
                        _selectedService = null;
                        _services.clear();
                      });

                      await _loadProviderServices(provider.id);
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 30,
                            backgroundImage: NetworkImage(provider.imageUrl),
                            backgroundColor: AppColors.grey.withOpacity(0.3),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  provider.name,
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  provider.category,
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Icon(
                                      Icons.star,
                                      size: 16,
                                      color: AppColors.warning,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${provider.rating}',
                                      style: AppTextStyles.bodySmall,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '(${provider.reviewsCount} تقييم)',
                                      style: AppTextStyles.bodySmall.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: AppColors.primary,
                              size: 24,
                            ),
                        ],
                      ),
                    ),
                  ),
                ).animate().fadeIn(delay: (100 * index).ms).slideX();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceSelectionStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('اختر الخدمة', style: AppTextStyles.heading2),
          const SizedBox(height: 8),
          Text(
            'اختر الخدمة التي تريد حجز موعد لها',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          if (_services.isEmpty)
            const Center(child: CircularProgressIndicator())
          else
            Expanded(
              child: ListView.builder(
                itemCount: _services.length,
                itemBuilder: (context, index) {
                  final service = _services[index];
                  final isSelected = _selectedService == service;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.grey.withOpacity(0.3),
                        width: isSelected ? 2 : 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedService = service;
                        });
                      },
                      borderRadius: BorderRadius.circular(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        service,
                                        style: AppTextStyles.bodyMedium
                                            .copyWith(
                                              fontWeight: FontWeight.w600,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color: AppColors.primary,
                                    size: 24,
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ).animate().fadeIn(delay: (100 * index).ms).slideX();
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDateTimeSelectionStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('اختر التاريخ والوقت', style: AppTextStyles.heading2),
          const SizedBox(height: 8),
          Text(
            'اختر التاريخ والوقت المناسب لموعدك',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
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
                    child: TableCalendar(
                      firstDay: DateTime.now(),
                      lastDay: DateTime.now().add(const Duration(days: 90)),
                      focusedDay: _selectedDate ?? DateTime.now(),
                      selectedDayPredicate: (day) =>
                          isSameDay(_selectedDate, day),
                      startingDayOfWeek: StartingDayOfWeek.saturday,
                      calendarStyle: const CalendarStyle(
                        outsideDaysVisible: false,
                        selectedDecoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        todayDecoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      headerStyle: const HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        titleTextStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onDaySelected: (selectedDay, focusedDay) async {
                        setState(() {
                          _selectedDate = selectedDay;
                        });
                      },
                      enabledDayPredicate: (day) {
                        // منع اختيار الأيام السابقة
                        return day.isAfter(
                          DateTime.now().subtract(const Duration(days: 1)),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('الأوقات المتاحة', style: AppTextStyles.heading3),
                  const SizedBox(height: 12),
                  if (_selectedDate == null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Text(
                          'اختر التاريخ أولاً',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: List.generate(24, (hour) {
                        final time = TimeOfDay(hour: hour, minute: 0);
                        final isSelected = _selectedTime == time;

                        return InkWell(
                          onTap: () {
                            setState(() {
                              _selectedTime = time;
                            });
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.grey.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              time.format(context),
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textPrimary,
                                fontWeight: isSelected
                                    ? FontWeight.w600
                                    : FontWeight.normal,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تفاصيل إضافية', style: AppTextStyles.heading2),
          const SizedBox(height: 8),
          Text(
            'أضف أي تفاصيل إضافية للموعد',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'الموقع (اختياري)',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      hintText: 'أدخل موقع الموعد',
                      prefixIcon: const Icon(Icons.location_on),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      _notesController.text = value;
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'ملاحظات (اختياري)',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'أضف أي ملاحظات أو متطلبات خاصة',
                      prefixIcon: const Icon(Icons.note),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      _notesController.text = value;
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationStep() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('تأكيد الحجز', style: AppTextStyles.heading2),
          const SizedBox(height: 8),
          Text(
            'راجع تفاصيل موعدك قبل التأكيد',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Container(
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
                    _buildConfirmationItem(
                      'مقدم الخدمة',
                      _selectedProvider?.name ?? '',
                      Icons.person,
                    ),
                    const Divider(height: 32),
                    _buildConfirmationItem(
                      'الخدمة',
                      _selectedService ?? '',
                      Icons.medical_services,
                    ),
                    const Divider(height: 32),
                    _buildConfirmationItem(
                      'التاريخ',
                      _selectedDate != null
                          ? DateFormat(
                              'EEEE، d MMMM yyyy',
                              'ar',
                            ).format(_selectedDate!)
                          : '',
                      Icons.calendar_today,
                    ),
                    const Divider(height: 32),
                    _buildConfirmationItem(
                      'الوقت',
                      _selectedTime != null
                          ? _selectedTime!.format(context)
                          : '',
                      Icons.access_time,
                    ),
                    const Divider(height: 32),
                    _buildConfirmationItem('المدة', '30 دقيقة', Icons.timer),
                    const Divider(height: 32),
                    _buildConfirmationItem('السعر', '100 ريال', Icons.payment),
                    if (_notesController.text.isNotEmpty) ...[
                      const Divider(height: 32),
                      _buildConfirmationItem(
                        'الملاحظات',
                        _notesController.text,
                        Icons.note,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationItem(String title, String value, IconData icon) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
              const SizedBox(height: 4),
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

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        children: [
          if (_currentPage > 0)
            Expanded(
              child: OutlinedButton(
                onPressed: _goToPreviousStep,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('السابق'),
              ),
            ),
          if (_currentPage > 0) const SizedBox(width: 16),
          Expanded(
            child: CustomButton(
              text: _currentPage == 4 ? 'تأكيد الحجز' : 'التالي',
              onPressed: _canProceed() ? _goToNextStep : null,
              isLoading: _isLoading,
            ),
          ),
        ],
      ),
    );
  }

  bool _canProceed() {
    switch (_currentPage) {
      case 0:
        return _selectedProvider != null;
      case 1:
        return _selectedService != null;
      case 2:
        return _selectedDate != null && _selectedTime != null;
      case 3:
        return true; // التفاصيل اختيارية
      case 4:
        return true; // جاهز للتأكيد
      default:
        return false;
    }
  }

  void _goToPreviousStep() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });

      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToNextStep() {
    if (_currentPage < 4) {
      setState(() {
        _currentPage++;
      });

      _pageController.animateToPage(
        _currentPage,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _confirmBooking();
    }
  }

  Future<void> _confirmBooking() async {
    await _bookAppointment();
  }

  Future<void> _bookAppointment() async {
    if (_formKey.currentState!.validate()) {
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

        // Create appointment date from selected date and time
        final appointmentDate = DateTime(
          _selectedDate!.year,
          _selectedDate!.month,
          _selectedDate!.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        );

        // Fix: Create Appointment object instead of AppointmentModel
        final appointment = Appointment(
          id: '',
          userId: userId,
          providerId: _selectedProvider!.id,
          providerName: _selectedProvider!.name,
          serviceType: _selectedService!,
          serviceTitle: _selectedService!,
          appointmentDate: appointmentDate,
          status: 'pending',
          notes: _notesController.text.trim().isNotEmpty
              ? _notesController.text.trim()
              : null,
          location: _selectedProvider!.location,
          duration: 60, // Default duration
          price: 0.0, // Default price
          currency: 'YER', // Default currency
          createdAt: DateTime.now(),
        );

        // Fix: Call bookAppointment with required parameters
        final success = await appointmentProvider.bookAppointment(
          providerId: _selectedProvider!.id,
          appointmentDate: appointmentDate,
          serviceType: _selectedService!,
          notes: appointment.notes,
        );

        setState(() {
          _isLoading = false;
        });

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('تم حجز الموعد بنجاح'),
              backgroundColor: AppColors.success,
            ),
          );

          // Navigate back with success result
          Navigator.pop(context, true);
        }
      } catch (e) {
        setState(() {
          _isLoading = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('خطأ في حجز الموعد: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
