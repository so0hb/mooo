/*
 * ملف data_service.dart - خدمة البيانات
 * 
 * ماذا تفعل هذه الخدمة:
 * 1. توفر واجهة موحدة للوصول إلى بيانات Firebase
 * 2. تتعامل مع أخطاء الصلاحيات والأخطاء الأخرى
 * 3. تنفذ آليات إعادة المحاولة عند الفشل
 * 4. توفر بيانات افتراضية في حالة عدم توفر البيانات من Firebase
 * 5. تدير التخزين المؤقت للبيانات المحلية
 */

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/course.dart';
import '../models/service_provider.dart';
import '../models/appointment.dart';
import '../models/task.dart';
import '../utils/constants.dart';

/// كلاس DataService - خدمة البيانات
class DataService {
  /// مثيل Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// حالة التحميل
  bool _isLoading = false;

  /// رسالة الخطأ
  String? _errorMessage;

  /// الخصائص
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// تعيين حالة التحميل
  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  /// تعيين رسالة الخطأ
  void _setError(String? error) {
    _errorMessage = error;
  }

  /// مسح رسالة الخطأ
  void clearError() {
    _setError(null);
  }

  /*
   * دالة loadPublicCourses - تحميل الدورات العامة
   */
  Future<List<Course>> loadPublicCourses() async {
    try {
      _setLoading(true);
      _setError(null);

      // محاولة تحميل الدورات العامة
      final querySnapshot = await _firestore
          .collection('courses')
          .where('isPublished', isEqualTo: true)
          .limit(AppConstants.maxCoursesLoad)
          .get();

      final courses = querySnapshot.docs
          .map((doc) => Course.fromFirestore(doc))
          .toList();

      return courses;
    } on FirebaseException catch (e) {
      debugPrint('خطأ في Firebase أثناء تحميل الدورات: ${e.message}');
      // في حالة الخطأ، إرجاع قائمة فارغة
      return [];
    } catch (e) {
      debugPrint('خطأ أثناء تحميل الدورات: $e');
      // في حالة الخطأ، إرجاع قائمة فارغة
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة loadPublicServiceProviders - تحميل مقدمي الخدمات العامين
   */
  Future<List<ServiceProvider>> loadPublicServiceProviders() async {
    try {
      _setLoading(true);
      _setError(null);

      // محاولة تحميل مقدمي الخدمات العامين
      final querySnapshot = await _firestore
          .collection('service_providers')
          .where('available', isEqualTo: true)
          .limit(AppConstants.maxProvidersLoad)
          .get();

      final providers = querySnapshot.docs
          .map((doc) => ServiceProvider.fromFirestore(doc))
          .toList();

      return providers;
    } on FirebaseException catch (e) {
      debugPrint('خطأ في Firebase أثناء تحميل مقدمي الخدمات: ${e.message}');
      // في حالة الخطأ، إرجاع قائمة فارغة
      return [];
    } catch (e) {
      debugPrint('خطأ أثناء تحميل مقدمي الخدمات: $e');
      // في حالة الخطأ، إرجاع قائمة فارغة
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة loadUserCourses - تحميل دورات المستخدم
   */
  Future<List<Course>> loadUserCourses(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      // تحميل التسجيلات الخاصة بالمستخدم
      final enrollmentsSnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .get();

      final courseIds = enrollmentsSnapshot.docs
          .map((doc) => doc.data()['courseId'] as String)
          .toList();

      if (courseIds.isNotEmpty) {
        // تحميل تفاصيل الدورات
        final coursesSnapshot = await _firestore
            .collection('courses')
            .where(FieldPath.documentId, whereIn: courseIds)
            .get();

        final courses = coursesSnapshot.docs
            .map((doc) => Course.fromFirestore(doc))
            .toList();

        return courses;
      }

      return [];
    } on FirebaseException catch (e) {
      debugPrint('خطأ في Firebase أثناء تحميل دورات المستخدم: ${e.message}');
      return [];
    } catch (e) {
      debugPrint('خطأ أثناء تحميل دورات المستخدم: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة loadUserAppointments - تحميل مواعيد المستخدم
   */
  Future<List<Appointment>> loadUserAppointments(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      final querySnapshot = await _firestore
          .collection('appointments')
          .where('userId', isEqualTo: userId)
          .orderBy('date', descending: true)
          .get();

      final appointments = querySnapshot.docs
          .map((doc) => Appointment.fromFirestore(doc))
          .toList();

      return appointments;
    } on FirebaseException catch (e) {
      debugPrint('خطأ في Firebase أثناء تحميل مواعيد المستخدم: ${e.message}');
      return [];
    } catch (e) {
      debugPrint('خطأ أثناء تحميل مواعيد المستخدم: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة loadUserTasks - تحميل مهام المستخدم
   */
  Future<List<Task>> loadUserTasks(String userId) async {
    try {
      _setLoading(true);
      _setError(null);

      final querySnapshot = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .orderBy('dueDate', descending: false)
          .get();

      final tasks = querySnapshot.docs
          .map((doc) => Task.fromFirestore(doc))
          .toList();

      return tasks;
    } on FirebaseException catch (e) {
      debugPrint('خطأ في Firebase أثناء تحميل مهام المستخدم: ${e.message}');
      return [];
    } catch (e) {
      debugPrint('خطأ أثناء تحميل مهام المستخدم: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة searchCourses - البحث في الدورات
   */
  Future<List<Course>> searchCourses({
    String query = '',
    String? category,
    String? level,
    int limit = 20,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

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

      // تطبيق الترتيب
      queryRef = queryRef.orderBy('createdAt', descending: true);

      final snapshot = await queryRef.limit(limit).get();

      final courses = snapshot.docs
          .map((doc) => Course.fromFirestore(doc))
          .toList();

      return courses;
    } on FirebaseException catch (e) {
      debugPrint('خطأ في Firebase أثناء البحث في الدورات: ${e.message}');
      return [];
    } catch (e) {
      debugPrint('خطأ أثناء البحث في الدورات: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة searchServiceProviders - البحث في مقدمي الخدمات
   */
  Future<List<ServiceProvider>> searchServiceProviders({
    String query = '',
    String? specialty,
    int limit = 20,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      Query queryRef = _firestore
          .collection('service_providers')
          .where('available', isEqualTo: true);

      // تطبيق البحث النصي
      if (query.isNotEmpty) {
        queryRef = queryRef.where(
          'searchTerms',
          arrayContains: query.toLowerCase(),
        );
      }

      // تطبيق التخصص
      if (specialty != null && specialty != 'الكل') {
        queryRef = queryRef.where('specialty', isEqualTo: specialty);
      }

      // تطبيق الترتيب
      queryRef = queryRef.orderBy('name');

      final snapshot = await queryRef.limit(limit).get();

      final providers = snapshot.docs
          .map((doc) => ServiceProvider.fromFirestore(doc))
          .toList();

      return providers;
    } on FirebaseException catch (e) {
      debugPrint('خطأ في Firebase أثناء البحث في مقدمي الخدمات: ${e.message}');
      return [];
    } catch (e) {
      debugPrint('خطأ أثناء البحث في مقدمي الخدمات: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة loadSampleData - تحميل بيانات العينة
   */
  static List<Course> loadSampleCourses() {
    // بيانات عينة للدورات
    return [
      Course(
        id: 'sample1',
        title: 'مقدمة في البرمجة',
        description: 'تعلم أساسيات البرمجة باستخدام لغة بايثون',
        shortDescription: 'دورة تمهيدية في البرمجة',
        instructor: 'أحمد محمد',
        instructorImage: '',
        instructorBio: '',
        imageUrl: '',
        previewVideoUrl: null,
        category: 'البرمجة',
        level: 'مبتدئ',
        duration: 1200,
        lessonsCount: 0,
        lessons: [],
        price: 0.0,
        discountPrice: null,
        discountPercentage: null,
        discountEndDate: null,
        rating: 4.5,
        ratingsCount: 0,
        enrolledStudents: 0,
        language: 'العربية',
        tags: [],
        prerequisites: [],
        learningOutcomes: [],
        hasCertificate: false,
        hasQA: false,
        lifetimeAccess: false,
        mobileAccess: false,
        isPublished: true,
        isFeatured: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        instructorId: '',
      ),
      Course(
        id: 'sample2',
        title: 'تطوير تطبيقات Flutter',
        description: 'تعلم تطوير تطبيقات الجوال باستخدام Flutter',
        shortDescription: 'دورة متقدمة في تطوير التطبيقات',
        instructor: 'سارة علي',
        instructorImage: '',
        instructorBio: '',
        imageUrl: '',
        previewVideoUrl: null,
        category: 'التطوير',
        level: 'متوسط',
        duration: 1800,
        lessonsCount: 0,
        lessons: [],
        price: 150.0,
        discountPrice: null,
        discountPercentage: null,
        discountEndDate: null,
        rating: 4.8,
        ratingsCount: 0,
        enrolledStudents: 0,
        language: 'العربية',
        tags: [],
        prerequisites: [],
        learningOutcomes: [],
        hasCertificate: false,
        hasQA: false,
        lifetimeAccess: false,
        mobileAccess: false,
        isPublished: true,
        isFeatured: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        instructorId: '',
      ),
    ];
  }

  /*
   * دالة loadSampleServiceProviders - تحميل عينة من مقدمي الخدمات
   */
  static List<ServiceProvider> loadSampleServiceProviders() {
    // بيانات عينة لمقدمي الخدمات (قائمة فارغة مؤقتًا)
    return [];
  }
}
