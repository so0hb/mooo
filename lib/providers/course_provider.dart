/*
 * ملف course_provider.dart - مزود الدورات التعليمية
 * 
 * ماذا يفعل هذا المزود:
 * 1. يدير قائمة الدورات المتاحة والمسجل بها المستخدم
 * 2. يتعامل مع Firestore لحفظ وتحميل بيانات الدورات
 * 3. يدعم البحث والتصفية في الدورات
 * 4. يتتبع تقدم المستخدم في كل دورة
 * 5. يدير المفضلة والتقييمات
 * 6. يحفظ البيانات محلياً للوصول السريع
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course.dart';
import '../models/lesson.dart';
import '../services/data_service.dart';

/*
 * كلاس CourseProvider - مزود الدورات التعليمية
 */
class CourseProvider extends ChangeNotifier {
  // ===== المتغيرات الخاصة =====

  /// مثيل Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// مثيل خدمة البيانات
  final DataService _dataService = DataService();

  /// قائمة جميع الدورات المتاحة
  List<Course> _allCourses = [];

  /// قائمة الدورات المسجل بها المستخدم
  List<Course> _userCourses = [];

  /// قائمة الدورات المفضلة
  List<Course> _favoriteCourses = [];

  /// الدورة المحددة حالياً
  Course? _selectedCourse;

  /// الدرس المحدد حالياً
  Lesson? _selectedLesson;

  /// حالة التحميل
  bool _isLoading = false;

  /// رسالة الخطأ
  String? _errorMessage;

  /// نص البحث الحالي
  String _searchQuery = '';

  /// التصنيف المحدد للتصفية
  String? _selectedCategory;

  /// مستوى الصعوبة المحدد للتصفية
  String? _selectedLevel;

  /// ترتيب النتائج
  String _sortBy = 'newest';

  /// معرف المستخدم الحالي
  String? _currentUserId;

  // ===== الخصائص العامة =====

  /// الحصول على جميع الدورات
  List<Course> get allCourses => _allCourses;

  /// الحصول على دورات المستخدم
  List<Course> get userCourses => _userCourses;

  /// الحصول على الدورات المفضلة
  List<Course> get favoriteCourses => _favoriteCourses;

  /// الحصول على الدورة المحددة
  Course? get selectedCourse => _selectedCourse;

  /// الحصول على الدرس المحدد
  Lesson? get selectedLesson => _selectedLesson;

  /// الحصول على حالة التحميل
  bool get isLoading => _isLoading;

  /// الحصول على رسالة الخطأ
  String? get errorMessage => _errorMessage;

  /// الحصول على نص البحث
  String get searchQuery => _searchQuery;

  /// الحصول على التصنيف المحدد
  String? get selectedCategory => _selectedCategory;

  /// الحصول على المستوى المحدد
  String? get selectedLevel => _selectedLevel;

  /// الحصول على ترتيب النتائج
  String get sortBy => _sortBy;

  /// الحصول على الدورات المفلترة
  List<Course> get filteredCourses {
    List<Course> filtered = List.from(_allCourses);

    // تطبيق البحث
    if (_searchQuery.isNotEmpty) {
      filtered = filtered
          .where(
            (course) =>
                course.title.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                course.description.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ) ||
                course.instructor.toLowerCase().contains(
                  _searchQuery.toLowerCase(),
                ),
          )
          .toList();
    }

    // تطبيق تصفية التصنيف
    if (_selectedCategory != null && _selectedCategory!.isNotEmpty) {
      filtered = filtered
          .where((course) => course.category == _selectedCategory)
          .toList();
    }

    // تطبيق تصفية المستوى
    if (_selectedLevel != null && _selectedLevel!.isNotEmpty) {
      filtered = filtered
          .where((course) => course.level == _selectedLevel)
          .toList();
    }

    // تطبيق الترتيب
    switch (_sortBy) {
      case 'newest':
        filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case 'oldest':
        filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        break;
      case 'rating':
        filtered.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'price_low':
        filtered.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_high':
        filtered.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'duration':
        filtered.sort((a, b) => a.duration.compareTo(b.duration));
        break;
    }

    return filtered;
  }

  /// الحصول على التصنيفات المتاحة
  List<String> get availableCategories {
    final categories = _allCourses
        .map((course) => course.category)
        .toSet()
        .toList();
    categories.sort();
    return categories;
  }

  /// الحصول على المستويات المتاحة
  List<String> get availableLevels {
    final levels = _allCourses.map((course) => course.level).toSet().toList();
    // ترتيب المستويات حسب الصعوبة
    const levelOrder = ['مبتدئ', 'متوسط', 'متقدم', 'خبير'];
    levels.sort(
      (a, b) => levelOrder.indexOf(a).compareTo(levelOrder.indexOf(b)),
    );
    return levels;
  }

  /*
   * دالة _setLoading - تعيين حالة التحميل
   */
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  /*
   * دالة _setError - تعيين رسالة الخطأ
   */
  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  /*
   * دالة setCurrentUserId - تعيين معرف المستخدم الحالي
   */
  void setCurrentUserId(String? userId) {
    _currentUserId = userId;
    if (userId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        loadUserCourses();
      });
    }
  }

  /*
   * دالة loadAllCourses - تحميل جميع الدورات المتاحة
   */
  Future<void> loadAllCourses() async {
    try {
      _setLoading(true);
      _setError(null);

      // استخدام خدمة البيانات لتحميل الدورات العامة
      _allCourses = await _dataService.loadPublicCourses();

      // إذا لم توجد دورات، تحميل البيانات العينة
      if (_allCourses.isEmpty) {
        _allCourses = DataService.loadSampleCourses();
      }

      // تحميل الدورات المفضلة
      await _loadFavoriteCourses();
    } catch (e) {
      _setError('خطأ في تحميل الدورات: ${e.toString()}');
      debugPrint('خطأ في loadAllCourses: $e');
      // في حالة الخطأ، استخدام البيانات العينة
      _allCourses = DataService.loadSampleCourses();
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة loadUserCourses - تحميل دورات المستخدم
   */
  Future<void> loadUserCourses() async {
    if (_currentUserId == null) return;

    try {
      _setLoading(true);
      _setError(null);

      // تحميل الدورات المسجل بها المستخدم
      final enrollmentsSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: _currentUserId)
          .get();

      final courseIds = enrollmentsSnapshot.docs
          .map((doc) => doc.data()['courseId'] as String)
          .toList();

      if (courseIds.isNotEmpty) {
        final coursesSnapshot = await _firestore
            .collection('courses')
            .where(FieldPath.documentId, whereIn: courseIds)
            .get();

        _userCourses = coursesSnapshot.docs
            .map((doc) => Course.fromFirestore(doc))
            .toList();
      } else {
        _userCourses = [];
      }

      // تحميل الدورات المفضلة
      await _loadFavoriteCourses();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        _setError('ليس لديك صلاحيات لعرض دوراتك. يرجى تسجيل الدخول.');
        debugPrint('خطأ في الصلاحيات: ${e.message}');
      } else {
        _setError('خطأ في تحميل دورات المستخدم: ${e.message}');
        debugPrint('خطأ في loadUserCourses: $e');
      }
      _userCourses = []; // تفريغ القائمة في حالة الخطأ
    } catch (e) {
      _setError('خطأ في تحميل دورات المستخدم');
      debugPrint('خطأ في loadUserCourses: $e');
      _userCourses = []; // تفريغ القائمة في حالة الخطأ
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة _loadFavoriteCourses - تحميل الدورات المفضلة
   */
  Future<void> _loadFavoriteCourses() async {
    if (_currentUserId == null) return;

    try {
      final favoritesSnapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: _currentUserId)
          .where('type', isEqualTo: 'course')
          .get();

      final courseIds = favoritesSnapshot.docs
          .map((doc) => doc.data()['itemId'] as String)
          .toList();

      if (courseIds.isNotEmpty) {
        final coursesSnapshot = await _firestore
            .collection('courses')
            .where(FieldPath.documentId, whereIn: courseIds)
            .get();

        _favoriteCourses = coursesSnapshot.docs
            .map((doc) => Course.fromFirestore(doc))
            .toList();
      } else {
        _favoriteCourses = [];
      }
    } catch (e) {
      debugPrint('خطأ في _loadFavoriteCourses: $e');
    }
  }

  /*
   * دالة getCourseById - الحصول على دورة بالمعرف
   */
  Future<Course?> getCourseById(String courseId) async {
    try {
      // البحث في القوائم المحلية أولاً
      Course? course = _allCourses.firstWhere(
        (c) => c.id == courseId,
        orElse: () => _userCourses.firstWhere(
          (c) => c.id == courseId,
          orElse: () => Course.empty(),
        ),
      );

      debugPrint('جاري البحث عن الدورة بمعرف: $courseId');

      if (course.id.isNotEmpty) {
        debugPrint('تم العثور على الدورة محليًا: ${course.title}');
        return course;
      }

      debugPrint('الدورة غير موجودة محليًا، جاري البحث في Firestore...');

      // إذا لم توجد محلياً، تحميل من Firestore
      final doc = await _firestore.collection('courses').doc(courseId).get();

      if (doc.exists) {
        debugPrint('تم العثور على الدورة في Firestore: ${doc.data()}');
        try {
          return Course.fromFirestore(doc);
        } catch (e) {
          debugPrint('خطأ في تحويل بيانات الدورة: $e');
          return null;
        }
      }

      debugPrint('الدورة غير موجودة في Firestore: $courseId');
      return null;
    } catch (e) {
      debugPrint('خطأ في getCourseById: $e');
      return null;
    }
  }

  /*
   * دالة selectCourse - تحديد دورة
   */
  void selectCourse(Course course) {
    _selectedCourse = course;
    notifyListeners();
  }

  /*
   * دالة selectLesson - تحديد درس
   */
  void selectLesson(Lesson lesson) {
    _selectedLesson = lesson;
    notifyListeners();
  }

  /*
   * دالة enrollInCourse - التسجيل في دورة
   */
  Future<bool> enrollInCourse(String courseId) async {
    if (_currentUserId == null) {
      _setError('يجب تسجيل الدخول أولاً للتسجيل في الدورة');
      notifyListeners();
      return false;
    }

    try {
      _setLoading(true);
      _setError(null);

      // التحقق من التسجيل المسبق
      final existingEnrollment = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: _currentUserId)
          .where('courseId', isEqualTo: courseId)
          .get();

      if (existingEnrollment.docs.isNotEmpty) {
        _setError('أنت مسجل في هذه الدورة بالفعل');
        return false;
      }

      // إنشاء تسجيل جديد
      await _firestore.collection('enrollments').add({
        'userId': _currentUserId,
        'courseId': courseId,
        'enrolledAt': FieldValue.serverTimestamp(),
        'progress': 0.0,
        'completedLessons': [],
        'lastAccessedAt': FieldValue.serverTimestamp(),
      });

      // إعادة تحميل دورات المستخدم
      await loadUserCourses();

      return true;
    } catch (e) {
      _setError('خطأ في التسجيل في الدورة: ${e.toString()}');
      debugPrint('خطأ في enrollInCourse: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة unenrollFromCourse - إلغاء التسجيل من دورة
   */
  Future<bool> unenrollFromCourse(String courseId) async {
    if (_currentUserId == null) return false;

    try {
      _setLoading(true);
      _setError(null);

      // البحث عن التسجيل
      final enrollmentSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: _currentUserId)
          .where('courseId', isEqualTo: courseId)
          .get();

      if (enrollmentSnapshot.docs.isNotEmpty) {
        // حذف التسجيل
        await enrollmentSnapshot.docs.first.reference.delete();

        // إعادة تحميل دورات المستخدم
        await loadUserCourses();

        return true;
      }

      return false;
    } catch (e) {
      _setError('خطأ في إلغاء التسجيل من الدورة');
      debugPrint('خطأ في unenrollFromCourse: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة toggleFavorite - تبديل حالة المفضلة
   */
  Future<bool> toggleFavorite(String courseId) async {
    if (_currentUserId == null) {
      _setError('يجب تسجيل الدخول أولاً لإضافة المفضلة');
      notifyListeners();
      return false;
    }

    try {
      final favoriteSnapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: _currentUserId)
          .where('itemId', isEqualTo: courseId)
          .where('type', isEqualTo: 'course')
          .get();

      if (favoriteSnapshot.docs.isNotEmpty) {
        // إزالة من المفضلة
        await favoriteSnapshot.docs.first.reference.delete();
      } else {
        // إضافة للمفضلة
        await _firestore.collection('favorites').add({
          'userId': _currentUserId,
          'itemId': courseId,
          'type': 'course',
          'addedAt': FieldValue.serverTimestamp(),
        });
      }

      // إعادة تحميل المفضلة
      await _loadFavoriteCourses();

      return true;
    } catch (e) {
      _setError('خطأ في إضافة المفضلة: ${e.toString()}');
      debugPrint('خطأ في toggleFavorite: $e');
      return false;
    }
  }

  /*
   * دالة isFavorite - التحقق من كون الدورة مفضلة
   */
  bool isFavorite(String courseId) {
    return _favoriteCourses.any((course) => course.id == courseId);
  }

  /*
   * دالة isEnrolled - التحقق من التسجيل في الدورة
   */
  bool isEnrolled(String courseId) {
    return _userCourses.any((course) => course.id == courseId);
  }

  /*
   * دالة updateProgress - تحديث تقدم المستخدم
   */
  Future<bool> updateProgress(String courseId, String lessonId) async {
    if (_currentUserId == null) return false;

    try {
      // البحث عن التسجيل
      final enrollmentSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: _currentUserId)
          .where('courseId', isEqualTo: courseId)
          .get();

      if (enrollmentSnapshot.docs.isNotEmpty) {
        final enrollmentDoc = enrollmentSnapshot.docs.first;
        final enrollmentData = enrollmentDoc.data();

        List<String> completedLessons = List<String>.from(
          enrollmentData['completedLessons'] ?? [],
        );

        // إضافة الدرس للدروس المكتملة إذا لم يكن موجود
        if (!completedLessons.contains(lessonId)) {
          completedLessons.add(lessonId);

          // حساب النسبة المئوية للتقدم
          final course = await getCourseById(courseId);
          double progress = 0.0;

          if (course != null && course.lessons.isNotEmpty) {
            progress = completedLessons.length / course.lessons.length;
          }

          // تحديث البيانات
          await enrollmentDoc.reference.update({
            'completedLessons': completedLessons,
            'progress': progress,
            'lastAccessedAt': FieldValue.serverTimestamp(),
          });
        }

        return true;
      }

      return false;
    } catch (e) {
      debugPrint('خطأ في updateProgress: $e');
      return false;
    }
  }

  /*
   * دالة getCourseProgress - الحصول على تقدم المستخدم في دورة
   */
  Future<double> getCourseProgress(String courseId) async {
    if (_currentUserId == null) return 0.0;

    try {
      final enrollmentSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: _currentUserId)
          .where('courseId', isEqualTo: courseId)
          .get();

      if (enrollmentSnapshot.docs.isNotEmpty) {
        final enrollmentData = enrollmentSnapshot.docs.first.data();
        return (enrollmentData['progress'] ?? 0.0).toDouble();
      }

      return 0.0;
    } catch (e) {
      debugPrint('خطأ في getCourseProgress: $e');
      return 0.0;
    }
  }

  /*
   * دالة getUserEnrolledCourses - الحصول على دورات المستخدم المسجل فيها
   */
  Future<List<Course>> getUserEnrolledCourses(String userId) async {
    try {
      final enrollmentsSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .get();

      final courseIds = enrollmentsSnapshot.docs
          .map((doc) => doc.data()['courseId'] as String)
          .toList();

      if (courseIds.isNotEmpty) {
        final coursesSnapshot = await _firestore
            .collection('courses')
            .where(FieldPath.documentId, whereIn: courseIds)
            .get();

        return coursesSnapshot.docs
            .map((doc) => Course.fromFirestore(doc))
            .toList();
      }

      return [];
    } catch (e) {
      debugPrint('خطأ في getUserEnrolledCourses: $e');
      return [];
    }
  }

  /*
   * دالة getUserCompletedCourses - الحصول على دورات المستخدم المكتملة
   */
  Future<List<Course>> getUserCompletedCourses(String userId) async {
    try {
      final enrollmentsSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .where('progress', isEqualTo: 1.0)
          .get();

      final courseIds = enrollmentsSnapshot.docs
          .map((doc) => doc.data()['courseId'] as String)
          .toList();

      if (courseIds.isNotEmpty) {
        final coursesSnapshot = await _firestore
            .collection('courses')
            .where(FieldPath.documentId, whereIn: courseIds)
            .get();

        return coursesSnapshot.docs
            .map((doc) => Course.fromFirestore(doc))
            .toList();
      }

      return [];
    } catch (e) {
      debugPrint('خطأ في getUserCompletedCourses: $e');
      return [];
    }
  }

  /*
   * دالة getUserWishlistCourses - الحصول على دورات المستخدم في قائمة الأمنيات
   */
  Future<List<Course>> getUserWishlistCourses(String userId) async {
    try {
      final favoritesSnapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: userId)
          .where('type', isEqualTo: 'course')
          .get();

      final courseIds = favoritesSnapshot.docs
          .map((doc) => doc.data()['itemId'] as String)
          .toList();

      if (courseIds.isNotEmpty) {
        final coursesSnapshot = await _firestore
            .collection('courses')
            .where(FieldPath.documentId, whereIn: courseIds)
            .get();

        return coursesSnapshot.docs
            .map((doc) => Course.fromFirestore(doc))
            .toList();
      }

      return [];
    } catch (e) {
      debugPrint('خطأ في getUserWishlistCourses: $e');
      return [];
    }
  }

  /*
   * دالة getUserCoursesProgress - الحصول على تقدم المستخدم في الدورات
   */
  Future<Map<String, double>> getUserCoursesProgress(String userId) async {
    try {
      final enrollmentsSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .get();

      final progressMap = <String, double>{};

      for (var doc in enrollmentsSnapshot.docs) {
        final data = doc.data();
        final courseId = data['courseId'] as String;
        final progress = (data['progress'] ?? 0.0).toDouble();
        progressMap[courseId] = progress;
      }

      return progressMap;
    } catch (e) {
      debugPrint('خطأ في getUserCoursesProgress: $e');
      return {};
    }
  }

  /*
   * دالة removeFromWishlist - إزالة دورة من قائمة الأمنيات
   */
  Future<bool> removeFromWishlist(String userId, String courseId) async {
    try {
      final favoriteSnapshot = await _firestore
          .collection('favorites')
          .where('userId', isEqualTo: userId)
          .where('itemId', isEqualTo: courseId)
          .where('type', isEqualTo: 'course')
          .get();

      if (favoriteSnapshot.docs.isNotEmpty) {
        await favoriteSnapshot.docs.first.reference.delete();
        return true;
      }

      return false;
    } catch (e) {
      debugPrint('خطأ في removeFromWishlist: $e');
      return false;
    }
  }

  /*
   * دالة isUserEnrolled - التحقق من تسجيل المستخدم في دورة
   */
  Future<bool> isUserEnrolled(String userId, String courseId) async {
    try {
      final enrollmentSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .where('courseId', isEqualTo: courseId)
          .get();

      return enrollmentSnapshot.docs.isNotEmpty;
    } catch (e) {
      debugPrint('خطأ في isUserEnrolled: $e');
      return false;
    }
  }

  /*
   * دالة getRecentSearches - الحصول على البحثات الأخيرة
   */
  Future<List<String>> getRecentSearches() async {
    if (_currentUserId == null) return [];

    try {
      final snapshot = await _firestore
          .collection('user_searches')
          .doc(_currentUserId)
          .collection('recent')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      return snapshot.docs.map((doc) => doc.data()['query'] as String).toList();
    } catch (e) {
      debugPrint('خطأ في getRecentSearches: $e');
      return [];
    }
  }

  /*
   * دالة saveRecentSearch - حفظ بحث حديث
   */
  Future<void> saveRecentSearch(String query) async {
    if (_currentUserId == null) return;

    try {
      final docRef = _firestore
          .collection('user_searches')
          .doc(_currentUserId)
          .collection('recent')
          .doc(query);

      await docRef.set({
        'query': query,
        'timestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('خطأ في saveRecentSearch: $e');
    }
  }

  /*
   * دالة removeRecentSearch - إزالة بحث من التاريخ
   */
  Future<void> removeRecentSearch(String query) async {
    if (_currentUserId == null) return;

    try {
      await _firestore
          .collection('user_searches')
          .doc(_currentUserId)
          .collection('recent')
          .doc(query)
          .delete();
    } catch (e) {
      debugPrint('خطأ في removeRecentSearch: $e');
    }
  }

  /*
   * دالة searchCourses - البحث في الدورات
   */
  Future<List<Course>> searchCourses({
    required String query,
    String? category,
    String? level,
    String? language,
    double minPrice = 0,
    double maxPrice = double.infinity,
    double minRating = 0,
    int offset = 0,
    int limit = 20,
  }) async {
    try {
      Query queryRef = _firestore
          .collection('courses')
          .where('isPublished', isEqualTo: true);

      // تطبيق البحث النصي
      if (query.isNotEmpty) {
        queryRef = queryRef.where(
          'searchTerms',
          arrayContains: query.toLowerCase(),
        );
      }

      // تطبيق التصنيف
      if (category != null && category != 'الكل') {
        queryRef = queryRef.where('category', isEqualTo: category);
      }

      // تطبيق المستوى
      if (level != null && level != 'الكل') {
        queryRef = queryRef.where('level', isEqualTo: level);
      }

      // تطبيق اللغة
      if (language != null && language != 'الكل') {
        queryRef = queryRef.where('language', isEqualTo: language);
      }

      // تطبيق التقييم الأدنى
      if (minRating > 0) {
        queryRef = queryRef.where('rating', isGreaterThanOrEqualTo: minRating);
      }

      // تطبيق الترتيب
      queryRef = queryRef.orderBy('createdAt', descending: true);

      // تطبيق التصفح
      if (offset > 0) {
        // Firestore doesn't support offset directly, so we'll need to handle this differently
        // For now, we'll just limit the results
      }

      final snapshot = await queryRef.limit(limit).get();

      return snapshot.docs.map((doc) => Course.fromFirestore(doc)).toList();
    } catch (e) {
      debugPrint('خطأ في searchCourses: $e');
      return [];
    }
  }

  /*
   * دالة setSearchQuery - تعيين نص البحث
   */
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  /*
   * دالة setSelectedCategory - تعيين التصنيف المحدد
   */
  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  /*
   * دالة setSelectedLevel - تعيين المستوى المحدد
   */
  void setSelectedLevel(String? level) {
    _selectedLevel = level;
    notifyListeners();
  }

  /*
   * دالة setSortBy - تعيين ترتيب النتائج
   */
  void setSortBy(String sortBy) {
    _sortBy = sortBy;
    notifyListeners();
  }

  /*
   * دالة clearFilters - مسح جميع المرشحات
   */
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _selectedLevel = null;
    _sortBy = 'newest';
    notifyListeners();
  }

  /*
   * دالة clearError - مسح رسالة الخطأ
   */
  void clearError() {
    _setError(null);
  }

  /*
   * دالة refresh - تحديث جميع البيانات
   */
  Future<void> refresh() async {
    await Future.wait([loadAllCourses(), loadUserCourses()]);
  }

  // Add this new constructor to automatically load courses
  CourseProvider() {
    // Don't automatically load courses when provider is initialized
    // Courses will be loaded when needed
  }
}
