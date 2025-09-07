/*
 * ملف firebase_service.dart - خدمة Firebase
 * 
 * ماذا تفعل هذه الخدمة:
 * 1. تهيئة Firebase وإعداد الاتصال
 * 2. إدارة المصادقة والمستخدمين
 * 3. التعامل مع Firestore لحفظ البيانات
 * 4. إدارة Firebase Storage للملفات
 * 5. إرسال الإشعارات عبر FCM
 */

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

/*
 * كلاس FirebaseService - خدمة Firebase الرئيسية
 */
class FirebaseService {
  // ===== المثيلات الثابتة =====

  /// مثيل Firebase Auth للمصادقة
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// مثيل Firestore لقاعدة البيانات
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// مثيل Firebase Storage للملفات
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  /// مثيل Firebase Messaging للإشعارات
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // ===== الخصائص العامة =====

  /// الحصول على مثيل Firebase Auth
  static FirebaseAuth get auth => _auth;

  /// الحصول على مثيل Firestore
  static FirebaseFirestore get firestore => _firestore;

  /// الحصول على مثيل Firebase Storage
  static FirebaseStorage get storage => _storage;

  /// الحصول على مثيل Firebase Messaging
  static FirebaseMessaging get messaging => _messaging;

  /// الحصول على المستخدم الحالي
  static User? get currentUser => _auth.currentUser;

  /// التحقق من تسجيل الدخول
  static bool get isSignedIn => _auth.currentUser != null;

  /*
   * دالة initialize - تهيئة Firebase
   */
  static Future<void> initialize() async {
    try {
      // تهيئة Firebase
      await Firebase.initializeApp();

      // إعداد Firestore للعمل في وضع عدم الاتصال
      await _setupFirestore();

      // إعداد Firebase Messaging
      await _setupMessaging();

      debugPrint('✅ تم تهيئة Firebase بنجاح');
    } catch (e) {
      debugPrint('❌ خطأ في تهيئة Firebase: $e');
      rethrow;
    }
  }

  /*
   * دالة _setupFirestore - إعداد Firestore
   */
  static Future<void> _setupFirestore() async {
    try {
      // تمكين التخزين المؤقت للعمل بدون إنترنت
      // Handle the fact that enablePersistence might not be available on web
      if (!kIsWeb) {
        await _firestore.enablePersistence();
      }

      // إعداد إعدادات Firestore
      _firestore.settings = const Settings(
        persistenceEnabled: !kIsWeb, // Disable persistence on web
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      debugPrint('✅ تم إعداد Firestore بنجاح');
    } catch (e) {
      debugPrint('⚠️ تحذير في إعداد Firestore: $e');
      // لا نرمي الخطأ هنا لأن بعض الإعدادات قد تكون مُعدة مسبقاً
    }
  }

  /*
   * دالة _setupMessaging - إعداد Firebase Messaging
   */
  static Future<void> _setupMessaging() async {
    try {
      // طلب إذن الإشعارات
      NotificationSettings settings = await _messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        debugPrint('✅ تم منح إذن الإشعارات');

        // الحصول على FCM Token
        String? token = await _messaging.getToken();
        debugPrint('📱 FCM Token: $token');

        // حفظ التوكن في قاعدة البيانات إذا كان المستخدم مسجل دخول
        if (isSignedIn && token != null) {
          await _saveFCMToken(token);
        }
      } else {
        debugPrint('❌ تم رفض إذن الإشعارات');
      }

      // الاستماع لتحديث التوكن
      _messaging.onTokenRefresh.listen((newToken) {
        debugPrint('🔄 تم تحديث FCM Token: $newToken');
        if (isSignedIn) {
          _saveFCMToken(newToken);
        }
      });
    } catch (e) {
      debugPrint('❌ خطأ في إعداد Firebase Messaging: $e');
    }
  }

  /*
   * دالة _saveFCMToken - حفظ FCM Token
   */
  static Future<void> _saveFCMToken(String token) async {
    try {
      if (currentUser != null) {
        await _firestore.collection('users').doc(currentUser!.uid).update({
          'fcmToken': token,
          'lastTokenUpdate': FieldValue.serverTimestamp(),
        });
        debugPrint('✅ تم حفظ FCM Token');
      }
    } catch (e) {
      debugPrint('❌ خطأ في حفظ FCM Token: $e');
    }
  }

  /*
   * دالة createUserDocument - إنشاء مستند المستخدم
   */
  static Future<void> createUserDocument(
    User user, {
    String? displayName,
    String? phoneNumber,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final userDoc = _firestore.collection('users').doc(user.uid);

      // التحقق من وجود المستند
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        // إنشاء مستند جديد
        final userData = {
          'uid': user.uid,
          'email': user.email,
          'displayName': displayName ?? user.displayName ?? '',
          'phoneNumber': phoneNumber ?? user.phoneNumber ?? '',
          'photoURL': user.photoURL ?? '',
          'emailVerified': user.emailVerified,
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
          'isActive': true,
          'role': 'user', // الدور الافتراضي
          'preferences': {
            'language': 'ar',
            'notifications': true,
            'theme': 'light',
          },
          ...?additionalData,
        };

        await userDoc.set(userData);
        debugPrint('✅ تم إنشاء مستند المستخدم');
      } else {
        // تحديث آخر تسجيل دخول
        await userDoc.update({'lastLoginAt': FieldValue.serverTimestamp()});
        debugPrint('✅ تم تحديث آخر تسجيل دخول');
      }
    } catch (e) {
      debugPrint('❌ خطأ في إنشاء مستند المستخدم: $e');
      rethrow;
    }
  }

  /*
   * دالة uploadFile - رفع ملف إلى Firebase Storage
   */
  static Future<String?> uploadFile({
    required File file,
    required String path,
    String? fileName,
    Function(double)? onProgress,
  }) async {
    try {
      // إنشاء اسم الملف إذا لم يتم تمريره
      fileName ??=
          '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';

      // إنشاء مرجع الملف
      final ref = _storage.ref().child('$path/$fileName');

      // رفع الملف
      final uploadTask = ref.putFile(file);

      // تتبع التقدم
      if (onProgress != null) {
        uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
          final progress = snapshot.bytesTransferred / snapshot.totalBytes;
          onProgress(progress);
        });
      }

      // انتظار اكتمال الرفع
      final snapshot = await uploadTask;

      // الحصول على رابط التحميل
      final downloadURL = await snapshot.ref.getDownloadURL();

      debugPrint('✅ تم رفع الملف: $downloadURL');
      return downloadURL;
    } catch (e) {
      debugPrint('❌ خطأ في رفع الملف: $e');
      return null;
    }
  }

  /*
   * دالة deleteFile - حذف ملف من Firebase Storage
   */
  static Future<bool> deleteFile(String downloadURL) async {
    try {
      // الحصول على مرجع الملف من الرابط
      final ref = _storage.refFromURL(downloadURL);

      // حذف الملف
      await ref.delete();

      debugPrint('✅ تم حذف الملف');
      return true;
    } catch (e) {
      debugPrint('❌ خطأ في حذف الملف: $e');
      return false;
    }
  }

  /*
   * دالة sendNotificationToUser - إرسال إشعار إلى مستخدم
   */
  static Future<bool> sendNotificationToUser({
    required String userId,
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      // إنشاء الإشعار في قاعدة البيانات
      await _firestore.collection('notifications').add({
        'userId': userId,
        'title': title,
        'body': body,
        'data': data ?? {},
        'isRead': false,
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ تم إنشاء الإشعار في قاعدة البيانات');

      // هنا يمكن إضافة كود إرسال الإشعار عبر FCM
      // باستخدام Cloud Functions أو خدمة خارجية

      return true;
    } catch (e) {
      debugPrint('❌ خطأ في إرسال الإشعار: $e');
      return false;
    }
  }

  /*
   * دالة getUserNotifications - الحصول على إشعارات المستخدم
   */
  static Stream<QuerySnapshot> getUserNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots();
  }

  /*
   * دالة markNotificationAsRead - تمييز الإشعار كمقروء
   */
  static Future<void> markNotificationAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
      });

      debugPrint('✅ تم تمييز الإشعار كمقروء');
    } catch (e) {
      debugPrint('❌ خطأ في تمييز الإشعار: $e');
    }
  }

  /*
   * دالة batchWrite - كتابة متعددة
   */
  static Future<bool> batchWrite(List<Map<String, dynamic>> operations) async {
    try {
      final batch = _firestore.batch();

      for (final operation in operations) {
        final type = operation['type'] as String;
        final collection = operation['collection'] as String;
        final docId = operation['docId'] as String?;
        final data = operation['data'] as Map<String, dynamic>;

        final docRef = docId != null
            ? _firestore.collection(collection).doc(docId)
            : _firestore.collection(collection).doc();

        switch (type) {
          case 'set':
            batch.set(docRef, data);
            break;
          case 'update':
            batch.update(docRef, data);
            break;
          case 'delete':
            batch.delete(docRef);
            break;
        }
      }

      await batch.commit();
      debugPrint('✅ تم تنفيذ العمليات المتعددة');
      return true;
    } catch (e) {
      debugPrint('❌ خطأ في العمليات المتعددة: $e');
      return false;
    }
  }

  /*
   * دالة backup - نسخ احتياطي للبيانات
   */
  static Future<Map<String, dynamic>?> backupUserData(String userId) async {
    try {
      final userData = <String, dynamic>{};

      // نسخ بيانات المستخدم
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (userDoc.exists) {
        userData['user'] = userDoc.data();
      }

      // نسخ المهام
      final tasksQuery = await _firestore
          .collection('tasks')
          .where('userId', isEqualTo: userId)
          .get();
      userData['tasks'] = tasksQuery.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();

      // نسخ المواعيد
      final appointmentsQuery = await _firestore
          .collection('appointments')
          .where('userId', isEqualTo: userId)
          .get();
      userData['appointments'] = appointmentsQuery.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();

      // نسخ التسجيلات في الدورات
      final enrollmentsQuery = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .get();
      userData['enrollments'] = enrollmentsQuery.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();

      debugPrint('✅ تم إنشاء النسخة الاحتياطية');
      return userData;
    } catch (e) {
      debugPrint('❌ خطأ في إنشاء النسخة الاحتياطية: $e');
      return null;
    }
  }

  /*
   * دالة cleanup - تنظيف البيانات القديمة
   */
  static Future<void> cleanup() async {
    try {
      final now = DateTime.now();
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));

      // حذف الإشعارات القديمة
      final oldNotifications = await _firestore
          .collection('notifications')
          .where('createdAt', isLessThan: Timestamp.fromDate(thirtyDaysAgo))
          .get();

      final batch = _firestore.batch();
      for (final doc in oldNotifications.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
      debugPrint('✅ تم تنظيف ${oldNotifications.docs.length} إشعار قديم');
    } catch (e) {
      debugPrint('❌ خطأ في تنظيف البيانات: $e');
    }
  }

  /*
   * دالة getCourses - الحصول على جميع الدورات
   */
  static Future<List<Map<String, dynamic>>> getCourses() async {
    try {
      final querySnapshot = await _firestore
          .collection('courses')
          .where('isPublished', isEqualTo: true)
          .orderBy('createdAt', descending: true)
          .get();

      return querySnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      debugPrint('❌ خطأ في الحصول على الدورات: $e');
      return [];
    }
  }

  /*
   * دالة getCourseById - الحصول على دورة بالمعرف
   */
  static Future<Map<String, dynamic>?> getCourseById(String courseId) async {
    try {
      final doc = await _firestore.collection('courses').doc(courseId).get();

      if (doc.exists) {
        return {'id': doc.id, ...doc.data()!};
      }

      return null;
    } catch (e) {
      debugPrint('❌ خطأ في الحصول على الدورة: $e');
      return null;
    }
  }

  /*
   * دالة getUserEnrollments - الحصول على تسجيلات المستخدم
   */
  static Future<List<Map<String, dynamic>>> getUserEnrollments(
    String userId,
  ) async {
    try {
      final querySnapshot = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .get();

      return querySnapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
    } catch (e) {
      debugPrint('❌ خطأ في الحصول على تسجيلات المستخدم: $e');
      return [];
    }
  }

  /*
   * دالة enrollInCourse - التسجيل في دورة
   */
  static Future<bool> enrollInCourse(String userId, String courseId) async {
    try {
      // التحقق من التسجيل المسبق
      final existingEnrollment = await _firestore
          .collection('enrollments')
          .where('userId', isEqualTo: userId)
          .where('courseId', isEqualTo: courseId)
          .get();

      if (existingEnrollment.docs.isNotEmpty) {
        debugPrint('المستخدم مسجل في هذه الدورة بالفعل');
        return false;
      }

      // إنشاء تسجيل جديد
      await _firestore.collection('enrollments').add({
        'userId': userId,
        'courseId': courseId,
        'enrolledAt': FieldValue.serverTimestamp(),
        'progress': 0.0,
        'completedLessons': [],
        'lastAccessedAt': FieldValue.serverTimestamp(),
      });

      debugPrint('✅ تم التسجيل في الدورة بنجاح');
      return true;
    } catch (e) {
      debugPrint('❌ خطأ في التسجيل في الدورة: $e');
      return false;
    }
  }
}
