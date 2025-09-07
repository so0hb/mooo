import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../models/task.dart';
import '../../../providers/task_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/colors.dart';
import '../../../utils/text_styles.dart';
import '../../../widgets/shimmer_loading.dart';
import '../add_task_screen/add_task_screen.dart';
import '../task_details_screen/task_details_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  bool _isLoading = true;
  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];

  String _selectedFilter = 'الكل';
  String? _selectedPriority;
  String? _selectedCategory;
  String? _selectedStatus;
  String _searchQuery = '';

  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 4, vsync: this);
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _loadTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);

      // Fix: Use currentUser instead of user
      final userId = authProvider.currentUser!.uid;

      // Fix: Load tasks using the existing method
      await taskProvider.loadUserTasks();
      final tasks = taskProvider.userTasks;

      setState(() {
        _tasks = tasks;
        _filteredTasks = tasks;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحميل المهام: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('المهام'),
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: _showSearchDialog,
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.7),
          isScrollable: true,
          tabs: [
            Tab(
              text: 'الكل',
              icon: Badge(
                label: Text('${_getFilteredTasks(_tasks).length}'),
                child: const Icon(Icons.list),
              ),
            ),
            Tab(
              text: 'اليوم',
              icon: Badge(
                label: Text('${_getFilteredTasks(_tasks).length}'),
                child: const Icon(Icons.today),
              ),
            ),
            Tab(
              text: 'القادمة',
              icon: Badge(
                label: Text('${_getFilteredTasks(_tasks).length}'),
                child: const Icon(Icons.upcoming),
              ),
            ),
            Tab(
              text: 'المكتملة',
              icon: Badge(
                label: Text('${_getFilteredTasks(_tasks).length}'),
                child: const Icon(Icons.check_circle),
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const ShimmerLoading()
          : FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  if (_searchQuery.isNotEmpty || _selectedPriority != null)
                    _buildActiveFilters(),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildTaskList(_getFilteredTasks(_tasks)),
                        _buildTaskList(_getFilteredTasks(_tasks)),
                        _buildTaskList(_getFilteredTasks(_tasks)),
                        _buildTaskList(_getFilteredTasks(_tasks)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const AddTaskScreen()),
        ).then((_) => _loadTasks()),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('مهمة جديدة'),
      ),
    );
  }

  Widget _buildActiveFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(color: AppColors.grey.withValues(alpha: 0.3)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الفلاتر النشطة:',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_searchQuery.isNotEmpty)
                _buildFilterChip('البحث: "$_searchQuery"', () {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  });
                }),
              if (_selectedPriority != null)
                _buildFilterChip(
                  'الأولوية: ${_getPriorityText(_selectedPriority!)}',
                  () {
                    setState(() {
                      _selectedPriority = null;
                    });
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String text, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(Icons.close, size: 16, color: AppColors.primary),
          ),
        ],
      ),
    );
  }

  String _getPriorityText(String priority) {
    switch (priority) {
      case 'high':
        return 'عالية';
      case 'medium':
        return 'متوسطة';
      case 'low':
        return 'منخفضة';
      default:
        return 'غير محدد';
    }
  }

  Widget _buildTaskList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _loadTasks,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return _buildTaskItem(task, index);
        },
      ),
    );
  }

  Widget _buildTaskItem(Task task, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Text(
          task.title,
          style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            if (task.description.isNotEmpty)
              Text(
                task.description,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.category, size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 4),
                Text(
                  task.category,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  _getPriorityIcon(task.priority),
                  size: 16,
                  color: _getPriorityColor(task.priority),
                ),
                const SizedBox(width: 4),
                Text(
                  task.priorityText,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: _getPriorityColor(task.priority),
                  ),
                ),
              ],
            ),
            if (task.dueDate != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.schedule,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat('d MMM yyyy', 'ar').format(task.dueDate!),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  if (task.isOverdue)
                    Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'متأخرة',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getStatusColor(task.status).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                task.statusText,
                style: AppTextStyles.bodySmall.copyWith(
                  color: _getStatusColor(task.status),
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
              builder: (context) => TaskDetailsScreen(taskId: task.id),
            ),
          );
        },
      ),
    ).animate().fadeIn(delay: (index * 50).ms);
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
            child: Icon(Icons.task_alt, size: 64, color: AppColors.primary),
          ),
          const SizedBox(height: 24),
          Text(
            'لا توجد مهام',
            style: AppTextStyles.heading3.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'أضف مهمة جديدة للبدء في تنظيم وقتك',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddTaskScreen()),
            ).then((_) => _loadTasks()),
            icon: const Icon(Icons.add),
            label: const Text('إضافة مهمة'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
          ),
        ],
      ),
    ).animate().fadeIn().scale();
  }

  List<Task> _getFilteredTasks(List<Task> tasks) {
    var filteredTasks = tasks;

    // تطبيق فلتر البحث
    if (_searchQuery.isNotEmpty) {
      filteredTasks = filteredTasks.where((task) {
        return task.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            task.description.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            task.category.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    // تطبيق فلتر الأولوية
    if (_selectedPriority != null) {
      filteredTasks = filteredTasks.where((task) {
        return task.priority == _selectedPriority;
      }).toList();
    }

    return filteredTasks;
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'high':
        return AppColors.error;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.success;
      default:
        return AppColors.grey;
    }
  }

  IconData _getPriorityIcon(String priority) {
    switch (priority) {
      case 'high':
        return Icons.priority_high;
      case 'medium':
        return Icons.remove;
      case 'low':
        return Icons.keyboard_arrow_down;
      default:
        return Icons.help_outline;
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'in_progress':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      default:
        return AppColors.grey;
    }
  }

  String _formatDueDate(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDate = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (taskDate == today) {
      return 'اليوم ${DateFormat('h:mm a', 'ar').format(dueDate)}';
    } else if (taskDate == today.add(const Duration(days: 1))) {
      return 'غداً ${DateFormat('h:mm a', 'ar').format(dueDate)}';
    } else if (taskDate.isBefore(today)) {
      final difference = today.difference(taskDate).inDays;
      return 'متأخرة بـ $difference ${difference == 1 ? 'يوم' : 'أيام'}';
    } else {
      return DateFormat('d MMM yyyy', 'ar').format(dueDate);
    }
  }

  Future<void> _toggleTaskCompletion(Task task) async {
    try {
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);

      // Create updated task manually since copyWith doesn't exist
      final updatedTask = Task(
        id: task.id,
        userId: task.userId,
        title: task.title,
        description: task.description,
        category: task.category,
        priority: task.priority,
        status: task.isCompleted ? 'pending' : 'completed',
        dueDate: task.dueDate,
        subtasks: task.subtasks,
        tags: task.tags,
        createdAt: task.createdAt,
        updatedAt: DateTime.now(),
        completedAt: task.isCompleted ? null : DateTime.now(),
      );

      // Use updateTaskStatus instead of updateTask
      await taskProvider.updateTaskStatus(task.id, updatedTask.status);

      // Reload tasks to update the list
      await _loadTasks();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              task.isCompleted
                  ? 'تم إلغاء إكمال المهمة'
                  : 'تم تحديد المهمة كمكتملة',
            ),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في تحديث المهمة: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('البحث في المهام'),
        content: TextField(
          controller: _searchController,
          decoration: const InputDecoration(
            hintText: 'ابحث في العنوان، الوصف، أو الفئة...',
            prefixIcon: Icon(Icons.search),
          ),
          autofocus: true,
          onChanged: (value) {
            setState(() {
              _searchQuery = value;
            });
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
              });
              Navigator.pop(context);
            },
            child: const Text('مسح'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('بحث'),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تصفية المهام'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('الأولوية:'),
            const SizedBox(height: 8),
            DropdownButton<String?>(
              value: _selectedPriority,
              hint: const Text('الأولوية'),
              items: [
                const DropdownMenuItem(value: null, child: Text('الكل')),
                const DropdownMenuItem(value: 'high', child: Text('عالية')),
                const DropdownMenuItem(value: 'medium', child: Text('متوسطة')),
                const DropdownMenuItem(value: 'low', child: Text('منخفضة')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedPriority = value;
                });
                _filterTasks();
              },
              underline: const SizedBox(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _selectedPriority = null;
              });
              Navigator.pop(context);
            },
            child: const Text('مسح الفلاتر'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
  }

  void _filterTasks() {
    setState(() {
      List<Task> filtered = _tasks;

      // Filter by search query
      if (_searchQuery.isNotEmpty) {
        filtered = filtered.where((task) {
          return task.title.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ||
              task.description.toLowerCase().contains(
                _searchQuery.toLowerCase(),
              );
        }).toList();
      }

      // Filter by category
      if (_selectedCategory != null) {
        filtered = filtered
            .where((task) => task.category == _selectedCategory)
            .toList();
      }

      // Filter by priority
      if (_selectedPriority != null) {
        filtered = filtered
            .where((task) => task.priority == _selectedPriority)
            .toList();
      }

      // Filter by status
      if (_selectedStatus != null) {
        filtered = filtered
            .where((task) => task.status == _selectedStatus)
            .toList();
      }

      _filteredTasks = filtered;
    });
  }
}
