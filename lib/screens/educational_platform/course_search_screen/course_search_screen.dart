import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../models/course.dart';
import '../../../providers/course_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/custom_search_bar.dart';
import '../../../widgets/rating_stars.dart';
import '../../../widgets/shimmer_loading.dart';
import '../course_details_screen/course_details_screen.dart';

class CourseSearchScreen extends StatefulWidget {
  final String? initialQuery;

  const CourseSearchScreen({super.key, this.initialQuery});

  @override
  State<CourseSearchScreen> createState() => _CourseSearchScreenState();
}

class _CourseSearchScreenState extends State<CourseSearchScreen>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isLoading = false;
  bool _hasMore = true;
  List<Course> _searchResults = [];
  List<String> _recentSearches = [];
  List<String> _popularSearches = [
    'Flutter',
    'Firebase',
    'UI/UX',
    'JavaScript',
    'Python',
    'React',
    'Node.js',
    'Mobile Development',
    'Web Development',
  ];

  String _currentQuery = '';
  String _selectedCategory = 'الكل';
  String _selectedLevel = 'الكل';
  String _selectedLanguage = 'الكل';
  RangeValues _priceRange = const RangeValues(0, 1000);
  double _minRating = 0;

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

    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      _performSearch(widget.initialQuery!);
    }

    _loadRecentSearches();
    _animationController.forward();

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreResults();
    }
  }

  Future<void> _loadRecentSearches() async {
    try {
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );
      final recent = await courseProvider.getRecentSearches();

      setState(() {
        _recentSearches = recent;
      });
    } catch (e) {
      debugPrint('خطأ في تحميل البحثات الأخيرة: $e');
    }
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _currentQuery = query;
      _searchResults.clear();
      _hasMore = true;
    });

    try {
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );

      // حفظ البحث في التاريخ
      await courseProvider.saveRecentSearch(query);

      // تنفيذ البحث مع الفلاتر
      final results = await courseProvider.searchCourses(
        query: query,
        category: _selectedCategory == 'الكل' ? null : _selectedCategory,
        level: _selectedLevel == 'الكل' ? null : _selectedLevel,
        language: _selectedLanguage == 'الكل' ? null : _selectedLanguage,
        minPrice: _priceRange.start,
        maxPrice: _priceRange.end,
        minRating: _minRating,
        limit: 20,
      );

      setState(() {
        _searchResults = results;
        _isLoading = false;
        _hasMore = results.length >= 20;
      });

      // تحديث البحثات الأخيرة
      _loadRecentSearches();
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في البحث: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _loadMoreResults() async {
    if (!_hasMore || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );

      final moreResults = await courseProvider.searchCourses(
        query: _currentQuery,
        category: _selectedCategory == 'الكل' ? null : _selectedCategory,
        level: _selectedLevel == 'الكل' ? null : _selectedLevel,
        language: _selectedLanguage == 'الكل' ? null : _selectedLanguage,
        minPrice: _priceRange.start,
        maxPrice: _priceRange.end,
        minRating: _minRating,
        offset: _searchResults.length,
        limit: 20,
      );

      setState(() {
        _searchResults.addAll(moreResults);
        _hasMore = moreResults.length >= 20;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('البحث في الدورات'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            _buildSearchHeader(),
            Expanded(
              child: _currentQuery.isEmpty
                  ? _buildSearchSuggestions()
                  : _buildSearchResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          CustomSearchBar(
            controller: _searchController,
            hintText: 'ابحث عن الدورات، المدربين، المواضيع...',
            onSubmitted: _performSearch,
            backgroundColor: Colors.white,
            suffixIcon: IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => _performSearch(_searchController.text),
            ),
          ),
          if (_currentQuery.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.search,
                  color: Colors.white.withOpacity(0.8),
                  size: 16,
                ),
                const SizedBox(width: 8),
                Text(
                  'نتائج البحث عن: "$_currentQuery"',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
                const Spacer(),
                Text(
                  '${_searchResults.length} نتيجة',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    ).animate().slideY(begin: -1, end: 0);
  }

  Widget _buildSearchSuggestions() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_recentSearches.isNotEmpty) ...[
            Text('البحثات الأخيرة', style: AppTextStyles.heading3),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _recentSearches
                  .map(
                    (search) => _buildSearchChip(
                      search,
                      Icons.history,
                      () => _performSearch(search),
                      onDelete: () => _removeRecentSearch(search),
                    ),
                  )
                  .toList(),
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 24),
          ],

          Text('البحثات الشائعة', style: AppTextStyles.heading3),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _popularSearches
                .map(
                  (search) => _buildSearchChip(
                    search,
                    Icons.trending_up,
                    () => _performSearch(search),
                  ),
                )
                .toList(),
          ).animate().fadeIn(delay: 400.ms),
        ],
      ),
    );
  }

  Widget _buildSearchChip(
    String text,
    IconData icon,
    VoidCallback onTap, {
    VoidCallback? onDelete,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.grey.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 8),
            Text(
              text,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            if (onDelete != null) ...[
              const SizedBox(width: 8),
              GestureDetector(
                onTap: onDelete,
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading && _searchResults.isEmpty) {
      return const Center(child: ShimmerLoading());
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text(
              'لا توجد نتائج',
              style: AppTextStyles.heading3.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'جرب البحث بكلمات مختلفة أو قم بتعديل الفلاتر',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(20),
      itemCount: _searchResults.length + (_hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _searchResults.length) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          );
        }

        final course = _searchResults[index];
        return _buildCourseCard(course, index);
      },
    );
  }

  Widget _buildCourseCard(Course course, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CourseDetailsScreen(courseId: course.id),
          ),
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: CachedNetworkImage(
                  imageUrl: course.imageUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const ShimmerLoading(),
                  errorWidget: (context, url, error) => Container(
                    width: 80,
                    height: 80,
                    color: AppColors.grey.withOpacity(0.3),
                    child: const Icon(Icons.image_not_supported),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      course.title,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      course.instructorName,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        RatingStars(rating: course.rating, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          '${course.rating}',
                          style: AppTextStyles.bodySmall,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '(${course.reviewsCount})',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getLevelColor(
                              course.level,
                            ).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            course.level,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: _getLevelColor(course.level),
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (course.price > 0)
                          Text(
                            '${course.price.toStringAsFixed(0)} ${course.currency}',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else
                          Text(
                            'مجاني',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: (100 * index).ms).slideX();
  }

  Color _getLevelColor(String level) {
    switch (level) {
      case 'مبتدئ':
        return AppColors.success;
      case 'متوسط':
        return AppColors.warning;
      case 'متقدم':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildFilterSheet(),
    );
  }

  Widget _buildFilterSheet() {
    return StatefulBuilder(
      builder: (context, setModalState) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      'تصفية النتائج',
                      style: AppTextStyles.heading3.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          _selectedCategory = 'الكل';
                          _selectedLevel = 'الكل';
                          _selectedLanguage = 'الكل';
                          _priceRange = const RangeValues(0, 1000);
                          _minRating = 0;
                        });
                      },
                      child: Text(
                        'إعادة تعيين',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFilterSection(
                        'الفئة',
                        DropdownButton<String>(
                          value: _selectedCategory,
                          isExpanded: true,
                          items:
                              [
                                    'الكل',
                                    'البرمجة',
                                    'التصميم',
                                    'التسويق',
                                    'الأعمال',
                                  ]
                                  .map(
                                    (category) => DropdownMenuItem(
                                      value: category,
                                      child: Text(category),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            setModalState(() {
                              _selectedCategory = value!;
                            });
                          },
                        ),
                      ),
                      _buildFilterSection(
                        'المستوى',
                        DropdownButton<String>(
                          value: _selectedLevel,
                          isExpanded: true,
                          items: ['الكل', 'مبتدئ', 'متوسط', 'متقدم']
                              .map(
                                (level) => DropdownMenuItem(
                                  value: level,
                                  child: Text(level),
                                ),
                              )
                              .toList(),
                          onChanged: (value) {
                            setModalState(() {
                              _selectedLevel = value!;
                            });
                          },
                        ),
                      ),
                      _buildFilterSection(
                        'نطاق السعر',
                        Column(
                          children: [
                            RangeSlider(
                              values: _priceRange,
                              min: 0,
                              max: 1000,
                              divisions: 20,
                              labels: RangeLabels(
                                '${_priceRange.start.round()}',
                                '${_priceRange.end.round()}',
                              ),
                              onChanged: (values) {
                                setModalState(() {
                                  _priceRange = values;
                                });
                              },
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('${_priceRange.start.round()} ريال'),
                                Text('${_priceRange.end.round()} ريال'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      _buildFilterSection(
                        'التقييم الأدنى',
                        Slider(
                          value: _minRating,
                          min: 0,
                          max: 5,
                          divisions: 5,
                          label: '${_minRating.round()} نجوم',
                          onChanged: (value) {
                            setModalState(() {
                              _minRating = value;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                          _performSearch(_currentQuery);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: const Text('تطبيق الفلاتر'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterSection(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        child,
        const SizedBox(height: 20),
      ],
    );
  }

  void _removeRecentSearch(String search) async {
    try {
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );
      await courseProvider.removeRecentSearch(search);
      _loadRecentSearches();
    } catch (e) {
      debugPrint('خطأ في حذف البحث: $e');
    }
  }
}
