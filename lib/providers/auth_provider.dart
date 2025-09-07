/*
 * ملف auth_provider.dart - مزود المصادقة
 * 
 * ماذا يفعل هذا المزود:
 * 1. يدير حالة المصادقة للمستخدم (تسجيل دخول/خروج)
 * 2. يتعامل مع Firebase Authentication
 * 3. يدعم تسجيل الدخول بالبريد الإلكتروني وكلمة المرور
 * 4. يدعم تسجيل الدخول عبر Google و Facebook
 * 5. يدير بيانات المستخدم الحالي
 * 6. يحفظ حالة تسجيل الدخول محلياً
 * 7. يتعامل مع أخطاء المصادقة ويعرض رسائل مفيدة
 */

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'dart:convert';
import 'dart:math';

// Import the user service
import '../services/user_service.dart';

/*
 * كلاس AuthProvider - مزود المصادقة
 * 
 * يرث من ChangeNotifier لإشعار الواجهات بالتغييرات
 */
class AuthProvider extends ChangeNotifier {
  // ===== المتغيرات الخاصة =====

  /// مثيل Firebase Auth
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  /// مثيل Google Sign In
  late final GoogleSignIn _googleSignIn;

  /// مثيل Firestore
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// المستخدم الحالي
  User? _currentUser;

  /// حالة التحميل
  bool _isLoading = false;

  /// رسالة الخطأ
  String? _errorMessage;

  /// حالة المصادقة
  bool _isAuthenticated = false;

  /// بيانات المستخدم الإضافية
  Map<String, dynamic>? _userData;

  // ===== الخصائص العامة =====

  /// الحصول على المستخدم الحالي
  User? get currentUser => _currentUser;

  /// الحصول على حالة التحميل
  bool get isLoading => _isLoading;

  /// الحصول على رسالة الخطأ
  String? get errorMessage => _errorMessage;

  /// الحصول على حالة المصادقة
  bool get isAuthenticated => _isAuthenticated;

  /// الحصول على بيانات المستخدم الإضافية
  Map<String, dynamic>? get userData => _userData;

  /// الحصول على معرف المستخدم
  String? get userId => _currentUser?.uid;

  /// الحصول على البريد الإلكتروني للمستخدم
  String? get userEmail => _currentUser?.email;

  /// الحصول على اسم المستخدم
  String? get userName => _currentUser?.displayName;

  /// الحصول على صورة المستخدم
  String? get userPhotoUrl => _currentUser?.photoURL;

  /*
   * منشئ الكلاس - يستمع لتغييرات حالة المصادقة
   */
  AuthProvider() {
    // Initialize Google Sign In with proper configuration
    _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

    _initializeAuthListener();
  }

  get sha256 => true;

  /*
   * دالة _initializeAuthListener - إعداد مستمع تغييرات المصادقة
   */
  void _initializeAuthListener() {
    _firebaseAuth.authStateChanges().listen((User? user) {
      _currentUser = user;
      _isAuthenticated = user != null;

      if (user != null) {
        _loadUserData();
      } else {
        _userData = null;
      }

      notifyListeners();
    });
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
   * دالة checkAuthStatus - التحقق من حالة المصادقة
   */
  Future<void> checkAuthStatus() async {
    try {
      _setLoading(true);
      _setError(null);

      // التحقق من المستخدم الحالي
      _currentUser = _firebaseAuth.currentUser;
      _isAuthenticated = _currentUser != null;

      if (_currentUser != null) {
        await _loadUserData();
      }
    } catch (e) {
      _setError('خطأ في التحقق من حالة المصادقة');
      debugPrint('خطأ في checkAuthStatus: $e');
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة signInWithEmailAndPassword - تسجيل الدخول بالبريد الإلكتروني
   */
  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    try {
      _setLoading(true);
      _setError(null);

      // محاولة تسجيل الدخول
      final UserCredential userCredential = await _firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);

      if (userCredential.user != null) {
        _currentUser = userCredential.user;
        _isAuthenticated = true;
        await _loadUserData();
        return true;
      }

      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('حدث خطأ غير متوقع أثناء تسجيل الدخول');
      debugPrint('خطأ في signInWithEmailAndPassword: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة registerWithEmailAndPassword - إنشاء حساب جديد
   */
  Future<bool> registerWithEmailAndPassword({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      // إنشاء الحساب
      final UserCredential userCredential = await _firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);

      if (userCredential.user != null) {
        // تحديث الملف الشخصي
        await userCredential.user!.updateDisplayName(fullName);

        // حفظ البيانات الإضافية في Firestore
        await _saveUserDataToFirestore(
          userId: userCredential.user!.uid,
          fullName: fullName,
          email: email,
          phone: phone,
        );

        _currentUser = userCredential.user;
        _isAuthenticated = true;
        await _loadUserData();

        return true;
      }

      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('حدث خطأ غير متوقع أثناء إنشاء الحساب');
      debugPrint('خطأ في registerWithEmailAndPassword: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة signInAnonymously - تسجيل الدخول كمستخدم مجهول
   */
  Future<bool> signInAnonymously() async {
    try {
      _setLoading(true);
      _setError(null);

      // محاولة تسجيل الدخول كمستخدم مجهول
      final UserCredential userCredential = await _firebaseAuth
          .signInAnonymously();

      if (userCredential.user != null) {
        _currentUser = userCredential.user;
        _isAuthenticated = true;
        await _loadUserData();
        return true;
      }

      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('حدث خطأ غير متوقع أثناء تسجيل الدخول كمستخدم مجهول');
      debugPrint('خطأ في signInAnonymously: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة signInWithGoogle - تسجيل الدخول عبر Google
   */
  Future<bool> signInWithGoogle() async {
    try {
      _setLoading(true);
      _setError(null);

      // For web, we need to use a different approach
      if (kIsWeb) {
        // Create a GoogleAuthProvider instance
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        googleProvider.addScope('profile');

        // Sign in with popup for web
        final UserCredential userCredential = await _firebaseAuth
            .signInWithPopup(googleProvider);

        if (userCredential.user != null) {
          _currentUser = userCredential.user;
          _isAuthenticated = true;

          // حفظ البيانات إذا كان مستخدم جديد
          if (userCredential.additionalUserInfo?.isNewUser == true) {
            await _saveUserDataToFirestore(
              userId: userCredential.user!.uid,
              fullName: userCredential.user!.displayName ?? '',
              email: userCredential.user!.email ?? '',
              phone: '',
              photoUrl: userCredential.user!.photoURL,
            );
          }

          await _loadUserData();
          return true;
        }
      } else {
        // For mobile platforms
        // بدء عملية تسجيل الدخول عبر Google
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          // المستخدم ألغى العملية
          return false;
        }

        // الحصول على بيانات المصادقة
        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        // إنشاء بيانات اعتماد Firebase
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        // تسجيل الدخول في Firebase
        final UserCredential userCredential = await _firebaseAuth
            .signInWithCredential(credential);

        if (userCredential.user != null) {
          _currentUser = userCredential.user;
          _isAuthenticated = true;

          // حفظ البيانات إذا كان مستخدم جديد
          if (userCredential.additionalUserInfo?.isNewUser == true) {
            await _saveUserDataToFirestore(
              userId: userCredential.user!.uid,
              fullName: userCredential.user!.displayName ?? '',
              email: userCredential.user!.email ?? '',
              phone: '',
              photoUrl: userCredential.user!.photoURL,
            );
          }

          await _loadUserData();
          return true;
        }
      }

      return false;
    } catch (e) {
      _setError('حدث خطأ أثناء تسجيل الدخول عبر Google: ${e.toString()}');
      debugPrint('خطأ في signInWithGoogle: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة signInWithFacebook - تسجيل الدخول عبر Facebook
   */
  Future<bool> signInWithFacebook() async {
    try {
      _setLoading(true);
      _setError(null);

      // بدء عملية تسجيل الدخول عبر Facebook
      final LoginResult result = await FacebookAuth.instance.login();

      if (result.status == LoginStatus.success) {
        // إنشاء بيانات اعتماد Firebase
        final OAuthCredential credential = FacebookAuthProvider.credential(
          result.accessToken!.tokenString,
        );

        // تسجيل الدخول في Firebase
        final UserCredential userCredential = await _firebaseAuth
            .signInWithCredential(credential);

        if (userCredential.user != null) {
          _currentUser = userCredential.user;
          _isAuthenticated = true;

          // حفظ البيانات إذا كان مستخدم جديد
          if (userCredential.additionalUserInfo?.isNewUser == true) {
            await _saveUserDataToFirestore(
              userId: userCredential.user!.uid,
              fullName: userCredential.user!.displayName ?? '',
              email: userCredential.user!.email ?? '',
              phone: '',
              photoUrl: userCredential.user!.photoURL,
            );
          }

          await _loadUserData();
          return true;
        }
      }

      return false;
    } catch (e) {
      _setError('حدث خطأ أثناء تسجيل الدخول عبر Facebook');
      debugPrint('خطأ في signInWithFacebook: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة signInWithApple - تسجيل الدخول عبر Apple
   */
  Future<bool> signInWithApple() async {
    try {
      _setLoading(true);
      _setError(null);

      // Generate nonce for Apple Sign In
      final rawNonce = generateNonce();
      final nonce = sha256ofString(rawNonce);

      // Request credential for the current user from Apple
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      // Create an OAuth credential from the Apple ID credential
      final oauthCredential = OAuthProvider(
        "apple.com",
      ).credential(idToken: appleCredential.identityToken, rawNonce: rawNonce);

      // Sign in to Firebase with the OAuth credential
      final UserCredential userCredential = await _firebaseAuth
          .signInWithCredential(oauthCredential);

      if (userCredential.user != null) {
        _currentUser = userCredential.user;
        _isAuthenticated = true;

        // Save user data if it's a new user
        if (userCredential.additionalUserInfo?.isNewUser == true) {
          String fullName = '';
          if (appleCredential.givenName != null &&
              appleCredential.familyName != null) {
            fullName =
                '${appleCredential.givenName} ${appleCredential.familyName}';
          } else if (appleCredential.givenName != null) {
            fullName = appleCredential.givenName!;
          }

          await _saveUserDataToFirestore(
            userId: userCredential.user!.uid,
            fullName: fullName,
            email: userCredential.user!.email ?? '',
            phone: '',
            photoUrl: userCredential.user!.photoURL,
          );
        }

        await _loadUserData();
        return true;
      }

      return false;
    } catch (e) {
      _setError('حدث خطأ أثناء تسجيل الدخول عبر Apple: ${e.toString()}');
      debugPrint('خطأ في signInWithApple: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Generates a cryptographically secure random nonce, to be included in the sign-in request.
  String generateNonce([int length = 32]) {
    final charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  /// Returns the sha256 hash of [input] in hex notation.
  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /*
   * دالة sendPasswordResetEmail - إرسال بريد إعادة تعيين كلمة المرور
   */
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      _setLoading(true);
      _setError(null);

      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('حدث خطأ أثناء إرسال بريد إعادة التعيين');
      debugPrint('خطأ في sendPasswordResetEmail: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة signOut - تسجيل الخروج
   */
  Future<void> signOut() async {
    try {
      _setLoading(true);
      _setError(null);

      // تسجيل الخروج من Firebase
      await _firebaseAuth.signOut();

      // تسجيل الخروج من Google (only for mobile)
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }

      // تسجيل الخروج من Facebook
      await FacebookAuth.instance.logOut();

      // مسح البيانات المحلية
      await _clearLocalData();

      _currentUser = null;
      _isAuthenticated = false;
      _userData = null;
    } catch (e) {
      _setError('حدث خطأ أثناء تسجيل الخروج');
      debugPrint('خطأ في signOut: $e');
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة _saveUserDataToFirestore - حفظ بيانات المستخدم في Firestore
   */
  Future<void> _saveUserDataToFirestore({
    required String userId,
    required String fullName,
    required String email,
    required String phone,
    String? photoUrl,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'fullName': fullName,
        'email': email,
        'phone': phone,
        'photoUrl': photoUrl,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('خطأ في حفظ بيانات المستخدم: $e');
    }
  }

  /*
   * دالة _loadUserData - تحميل بيانات المستخدم من Firestore
   */
  Future<void> _loadUserData() async {
    if (_currentUser == null) return;

    try {
      final doc = await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .get();

      if (doc.exists) {
        _userData = doc.data();
      }
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        debugPrint('خطأ في الصلاحيات عند تحميل بيانات المستخدم: ${e.message}');
        _userData = {}; // تعيين بيانات فارغة بدلاً من null
      } else {
        debugPrint('خطأ في تحميل بيانات المستخدم: $e');
      }
    } catch (e) {
      debugPrint('خطأ في تحميل بيانات المستخدم: $e');
    }
  }

  /*
   * دالة loadUserData - تحميل بيانات المستخدم (عامة)
   */
  Future<void> loadUserData() async {
    await _loadUserData();
    notifyListeners();
  }

  /*
   * دالة updateUserProfile - تحديث الملف الشخصي للمستخدم
   */
  Future<bool> updateUserProfile({
    String? fullName,
    String? phone,
    String? photoUrl,
  }) async {
    if (_currentUser == null) return false;

    try {
      _setLoading(true);
      _setError(null);

      // تحديث Firebase Auth
      if (fullName != null) {
        await _currentUser!.updateDisplayName(fullName);
      }

      if (photoUrl != null) {
        await _currentUser!.updatePhotoURL(photoUrl);
      }

      // تحديث Firestore
      final updateData = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (fullName != null) updateData['fullName'] = fullName;
      if (phone != null) updateData['phone'] = phone;
      if (photoUrl != null) updateData['photoUrl'] = photoUrl;

      await _firestore
          .collection('users')
          .doc(_currentUser!.uid)
          .update(updateData);

      // إعادة تحميل البيانات
      await _loadUserData();

      return true;
    } catch (e) {
      _setError('حدث خطأ أثناء تحديث الملف الشخصي');
      debugPrint('خطأ في updateUserProfile: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /*
   * دالة saveCredentials - حفظ بيانات الدخول محلياً
   */
  Future<void> saveCredentials(String email, bool rememberMe) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (rememberMe) {
        await prefs.setString('saved_email', email);
        await prefs.setBool('remember_me', true);
      } else {
        await prefs.remove('saved_email');
        await prefs.setBool('remember_me', false);
      }
    } catch (e) {
      debugPrint('خطأ في حفظ بيانات الدخول: $e');
    }
  }

  /*
   * دالة getSavedCredentials - الحصول على بيانات الدخول المحفوظة
   */
  Future<Map<String, dynamic>?> getSavedCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rememberMe = prefs.getBool('remember_me') ?? false;

      if (rememberMe) {
        final email = prefs.getString('saved_email');
        return {'email': email, 'rememberMe': rememberMe};
      }

      return null;
    } catch (e) {
      debugPrint('خطأ في الحصول على بيانات الدخول المحفوظة: $e');
      return null;
    }
  }

  /*
   * دالة hasSeenOnboarding - التحقق من مشاهدة شاشات التعريف
   */
  Future<bool> hasSeenOnboarding() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('has_seen_onboarding') ?? false;
    } catch (e) {
      debugPrint('خطأ في التحقق من شاشات التعريف: $e');
      return false;
    }
  }

  /*
   * دالة setOnboardingSeen - تعيين مشاهدة شاشات التعريف
   */
  Future<void> setOnboardingSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('has_seen_onboarding', true);
    } catch (e) {
      debugPrint('خطأ في تعيين مشاهدة شاشات التعريف: $e');
    }
  }

  /*
   * دالة _clearLocalData - مسح البيانات المحلية
   */
  Future<void> _clearLocalData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('saved_email');
      await prefs.setBool('remember_me', false);
    } catch (e) {
      debugPrint('خطأ في مسح البيانات المحلية: $e');
    }
  }

  /*
   * دالة _getAuthErrorMessage - الحصول على رسالة خطأ مفهومة
   */
  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'لا يوجد حساب مرتبط بهذا البريد الإلكتروني';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مستخدم بالفعل';
      case 'weak-password':
        return 'كلمة المرور ضعيفة جداً';
      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';
      case 'user-disabled':
        return 'تم تعطيل هذا الحساب';
      case 'too-many-requests':
        return 'تم تجاوز عدد المحاولات المسموح. حاول مرة أخرى لاحقاً';
      case 'operation-not-allowed':
        return 'هذه العملية غير مسموحة';
      case 'network-request-failed':
        return 'خطأ في الاتصال بالإنترنت';
      default:
        return 'حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى';
    }
  }

  /*
   * دالة clearError - مسح رسالة الخطأ
   */
  void clearError() {
    _setError(null);
  }
}
