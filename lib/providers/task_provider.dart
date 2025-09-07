/*
 * ملف task_provider.dart - مزود المهام
 * 
 * ماذا يفعل هذا المزود:
 * 1. يدير إنشاء وتحديث وحذف المهام
 * 2. يتتبع حالة المهام (جديدة، قيد التنفيذ، مكتملة)
 * 3. يدعم التصنيفات والأولويات
 * 4. يرسل التذكيرات والإشعارات
 * 5. يحفظ البيانات في Firestore
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';
import '../services/data_service.dart';

class TaskProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DataService _dataService = DataService();

  List<Task> _userTasks = [];
  List<String> _categories = [];
  String? _selectedCategory;
  String _selectedPriority = 'all';
  String _selectedStatus = 'all';
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentUserId;

  // Getters
  List<Task> get userTasks => _userTasks;
  List<String> get categories => _categories;
  String? get selectedCategory => _selectedCategory;
  String get selectedPriority => _selectedPriority;
  String get selectedStatus => _selectedStatus;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<Task> get filteredTasks {
    List<Task> filtered = List.from(_userTasks);

    if (_selectedCategory != null) {
      filtered = filtered
          .where((task) => task.category == _selectedCategory)
          .toList();
    }

    if (_selectedPriority != 'all') {
      filtered = filtered
          .where((task) => task.priority == _selectedPriority)
          .toList();
    }

    if (_selectedStatus != 'all') {
      filtered = filtered
          .where((task) => task.status == _selectedStatus)
          .toList();
    }

    return filtered;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  void setCurrentUserId(String? userId) {
    _currentUserId = userId;
    if (userId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        loadUserTasks();
      });
    }
  }

  Future<void> loadUserTasks() async {
    if (_currentUserId == null) return;

    try {
      _setLoading(true);
      _setError(null);

      // استخدام خدمة البيانات لتحميل مهام المستخدم
      _userTasks = await _dataService.loadUserTasks(_currentUserId!);

      _loadCategories();
    } catch (e) {
      _setError('خطأ في تحميل المهام: ${e.toString()}');
      debugPrint('خطأ في loadUserTasks: $e');
      _userTasks = []; // تفريغ القائمة في حالة الخطأ
    } finally {
      _setLoading(false);
    }
  }

  void _loadCategories() {
    final categories = _userTasks.map((task) => task.category).toSet().toList();
    categories.sort();
    _categories = categories;
  }

  Future<bool> createTask({
    required String title,
    required String description,
    required String category,
    required String priority,
    DateTime? dueDate,
  }) async {
    if (_currentUserId == null) return false;

    try {
      _setLoading(true);
      _setError(null);

      await _firestore.collection('tasks').add({
        'userId': _currentUserId,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'status': 'pending',
        'dueDate': dueDate != null ? Timestamp.fromDate(dueDate) : null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      await loadUserTasks();
      return true;
    } catch (e) {
      _setError('خطأ في إنشاء المهمة');
      debugPrint('خطأ في createTask: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateTaskStatus(String taskId, String status) async {
    try {
      await _firestore.collection('tasks').doc(taskId).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
        if (status == 'completed') 'completedAt': FieldValue.serverTimestamp(),
      });

      await loadUserTasks();
      return true;
    } catch (e) {
      _setError('خطأ في تحديث حالة المهمة');
      debugPrint('خطأ في updateTaskStatus: $e');
      return false;
    }
  }

  Future<bool> deleteTask(String taskId) async {
    try {
      await _firestore.collection('tasks').doc(taskId).delete();
      await loadUserTasks();
      return true;
    } catch (e) {
      _setError('خطأ في حذف المهمة');
      debugPrint('خطأ في deleteTask: $e');
      return false;
    }
  }

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedPriority(String priority) {
    _selectedPriority = priority;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void clearFilters() {
    _selectedCategory = null;
    _selectedPriority = 'all';
    _selectedStatus = 'all';
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }

  // Add this new constructor to automatically load tasks
  TaskProvider() {
    // Don't automatically load tasks when provider is initialized
    // Tasks will be loaded when needed
  }
}
