import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../models/service_provider.dart';
import '../../../providers/appointment_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_search_bar.dart';
import '../../../widgets/rating_stars.dart';
import '../../../widgets/shimmer_loading.dart';

class ServiceProvidersScreen extends StatefulWidget {
  final String? categoryId;
  final String? serviceType;

  const ServiceProvidersScreen({super.key, this.categoryId, this.serviceType});

  @override
  State<ServiceProvidersScreen> createState() => _ServiceProvidersScreenState();
}

class _ServiceProvidersScreenState extends State<ServiceProvidersScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  String? _errorMessage;
  List<ServiceProvider> _providers = [];
  List<ServiceProvider> _filteredProviders = [];
  String _searchQuery = '';
  String? _selectedCategory;
  bool _showAvailableOnly = false;
  String _sortBy = 'rating';
  String _selectedFilter = 'all';
  String _selectedSortBy = 'rating';

  final List<Map<String, dynamic>> _sortOptions = [
    {'value': 'rating', 'label': 'الأعلى تقييماً'},
    {'value': 'price_low', 'label': 'الأقل سعراً'},
    {'value': 'price_high', 'label': 'الأعلى سعراً'},
    {'value': 'distance', 'label': 'الأقرب مسافة'},
    {'value': 'availability', 'label': 'الأكثر توفراً'},
  ];

  final List<Map<String, dynamic>> _filterOptions = [
    {'value': 'all', 'label': 'الكل'},
    {'value': 'available', 'label': 'متاح الآن'},
    {'value': 'verified', 'label': 'موثق'},
    {'value': 'premium', 'label': 'مميز'},
  ];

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

    _loadProviders();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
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

      // Fix: Use the existing loadServiceProviders method
      await appointmentProvider.loadServiceProviders();
      setState(() {
        _providers = appointmentProvider.serviceProviders;
        _filteredProviders = appointmentProvider.serviceProviders;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'حدث خطأ أثناء تحميل مقدمي الخدمات: $e';
      });
    }
  }

  void _filterAndSortProviders() {
    setState(() {
      List<ServiceProvider> filtered = _providers;

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        filtered = filtered.where((provider) {
          return provider.name.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              provider.category.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              provider.services.any(
                (service) =>
                    service.toLowerCase().contains(_searchQuery.toLowerCase()),
              );
        }).toList();
      }

      // Filter by category
      if (_selectedCategory != null && _selectedCategory != 'الكل') {
        filtered = filtered
            .where((provider) => provider.category == _selectedCategory)
            .toList();
      }

      // Filter by availability (using isActive)
      if (_showAvailableOnly) {
        filtered = filtered.where((provider) => provider.isActive).toList();
      }

      // Sort by rating (descending)
      if (_sortBy == 'rating') {
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
      }
      // Sort by name (ascending)
      else if (_sortBy == 'name') {
        filtered.sort((a, b) => a.name.compareTo(b.name));
      }

      _filteredProviders = filtered;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.serviceType ?? 'مقدمو الخدمات'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
        ],
      ),
      body: _isLoading
          ? const ShimmerLoading()
          : FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  _buildSearchAndFilters(),
                  _buildResultsHeader(),
                  Expanded(
                    child: _filteredProviders.isEmpty
                        ? _buildEmptyState()
                        : RefreshIndicator(
                            onRefresh: _loadProviders,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _filteredProviders.length,
                              itemBuilder: (context, index) {
                                final provider = _filteredProviders[index];
                                return _buildProviderCard(provider, index);
                              },
                            ),
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          CustomSearchBar(
            controller: _searchController,
            hintText: 'البحث عن مقدم خدمة...',
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
              _filterAndSortProviders();
            },
            prefixIcon: const Icon(
              Icons.search,
              color: AppColors.textSecondary,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear,
                      color: AppColors.textSecondary,
                    ),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                      _filterAndSortProviders();
                    },
                  )
                : null,
          ),
          const SizedBox(height: 16),
          _buildFilterChips(),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _filterOptions.length,
        itemBuilder: (context, index) {
          final option = _filterOptions[index];
          final isSelected = _selectedFilter == option['value'];

          return Container(
            margin: const EdgeInsets.only(right: 8),
            child: FilterChip(
              selected: isSelected,
              label: Text(
                option['label'],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppColors.primary,
                  fontSize: 12,
                ),
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = option['value'];
                });
                _filterAndSortProviders();
              },
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.primary.withOpacity(0.1),
              side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultsHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Text(
            '${_filteredProviders.length} مقدم خدمة',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Spacer(),
          InkWell(
            onTap: _showSortBottomSheet,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.sort, size: 16, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    _sortOptions.firstWhere(
                      (option) => option['value'] == _selectedSortBy,
                    )['label'],
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 200.ms);
  }

  Widget _buildProviderCard(ServiceProvider provider, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () => _navigateToProviderDetails(provider),
        borderRadius: BorderRadius.circular(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with image and verification badge
            Stack(
              children: [
                Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    image: provider.imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(provider.imageUrl),
                            fit: BoxFit.cover,
                          )
                        : null,
                    color: provider.imageUrl.isEmpty
                        ? AppColors.primary.withOpacity(0.1)
                        : null,
                  ),
                  child: provider.imageUrl.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.person,
                            size: 48,
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
                if (provider.isActive)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.verified, size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'مفعل',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),

            // Provider info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          provider.name,
                          style: AppTextStyles.heading3.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: AppColors.grey,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Category and services
                  Row(
                    children: [
                      Icon(
                        Icons.category,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          provider.category,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),

                  // Services
                  if (provider.services.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        provider.services.join(' • '),
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Rating and stats
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Rating
                      Row(
                        children: [
                          Icon(Icons.star, size: 16, color: AppColors.warning),
                          const SizedBox(width: 4),
                          Text(
                            provider.formattedRating,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontWeight: FontWeight.bold,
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

                      // Availability status
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: provider.isActive
                              ? AppColors.success.withOpacity(0.1)
                              : AppColors.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              provider.isActive
                                  ? Icons.check_circle
                                  : Icons.cancel,
                              size: 16,
                              color: provider.isActive
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              provider.isActive ? 'متاح' : 'غير متاح',
                              style: AppTextStyles.bodySmall.copyWith(
                                color: provider.isActive
                                    ? AppColors.success
                                    : AppColors.error,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Action button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: provider.isActive
                          ? () => _navigateToBooking(provider)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        provider.isActive ? 'حجز موعد' : 'غير متاح',
                        style: AppTextStyles.button.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(delay: (index * 50).ms);
  }

  Widget _buildInfoChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(color: color, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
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
            child: Icon(
              Icons.search_off,
              size: 64,
              color: AppColors.primary.withOpacity(0.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'لم يتم العثور على مقدمي خدمات',
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'جرب تغيير معايير البحث أو الفلاتر',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _selectedFilter = 'all';
                _selectedSortBy = 'rating';
              });
              _filterAndSortProviders();
            },
            child: const Text('مسح الفلاتر'),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('فلترة النتائج', style: AppTextStyles.heading3),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _filterOptions.map((option) {
                final isSelected = _selectedFilter == option['value'];
                return FilterChip(
                  selected: isSelected,
                  label: Text(option['label']),
                  onSelected: (selected) {
                    setState(() {
                      _selectedFilter = option['value'];
                    });
                    _filterAndSortProviders();
                    Navigator.pop(context);
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showSortBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ترتيب النتائج', style: AppTextStyles.heading3),
            const SizedBox(height: 20),
            Column(
              children: _sortOptions.map((option) {
                final isSelected = _selectedSortBy == option['value'];
                return ListTile(
                  title: Text(option['label']),
                  leading: Radio<String>(
                    value: option['value'],
                    groupValue: _selectedSortBy,
                    onChanged: (value) {
                      setState(() {
                        _selectedSortBy = value!;
                      });
                      _filterAndSortProviders();
                      Navigator.pop(context);
                    },
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToProviderDetails(ServiceProvider provider) {
    Navigator.pushNamed(context, '/provider-details', arguments: provider.id);
  }

  void _navigateToBooking(ServiceProvider provider) {
    Navigator.pushNamed(
      context,
      '/book-appointment',
      arguments: {'providerId': provider.id, 'serviceType': widget.serviceType},
    );
  }
}
