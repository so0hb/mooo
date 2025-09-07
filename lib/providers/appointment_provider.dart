/*
 * ملف appointment_provider.dart - مزود المواعيد
 * 
 * ماذا يفعل هذا المزود:
 * 1. يدير حجز وإلغاء المواعيد
 * 2. يتعامل مع مقدمي الخدمات والأوقات المتاحة
 * 3. يرسل الإشعارات والتذكيرات
 * 4. يدعم البحث والتصفية
 * 5. يحفظ البيانات في Firestore
 */

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/appointment.dart';
import '../models/service_provider.dart';
import '../services/data_service.dart';

class AppointmentProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DataService _dataService = DataService();

  List<Appointment> _userAppointments = [];
  List<ServiceProvider> _serviceProviders = [];
  ServiceProvider? _selectedProvider;
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentUserId;

  // Getters
  List<Appointment> get userAppointments => _userAppointments;
  List<ServiceProvider> get serviceProviders => _serviceProviders;
  ServiceProvider? get selectedProvider => _selectedProvider;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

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
      loadUserAppointments();
    }
  }

  Future<void> loadServiceProviders() async {
    try {
      _setLoading(true);
      _setError(null);

      // استخدام خدمة البيانات لتحميل مقدمي الخدمات
      _serviceProviders = await _dataService.loadPublicServiceProviders();

      // إذا لم يوجد مقدمو خدمات، تحميل البيانات العينة
      if (_serviceProviders.isEmpty) {
        _serviceProviders = DataService.loadSampleServiceProviders();
      }
    } catch (e) {
      _setError('خطأ في تحميل مقدمي الخدمات: ${e.toString()}');
      debugPrint('خطأ في loadServiceProviders: $e');
      // في حالة الخطأ، استخدام البيانات العينة
      _serviceProviders = DataService.loadSampleServiceProviders();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUserAppointments() async {
    if (_currentUserId == null) return;

    try {
      _setLoading(true);
      _setError(null);

      final querySnapshot = await _firestore
          .collection('appointments')
          .where('userId', isEqualTo: _currentUserId)
          .orderBy('date', descending: true)
          .get();

      _userAppointments = querySnapshot.docs
          .map((doc) => Appointment.fromFirestore(doc))
          .toList();
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') {
        _setError('ليس لديك صلاحيات لعرض مواعيدك. يرجى تسجيل الدخول.');
        debugPrint('خطأ في الصلاحيات: ${e.message}');
      } else {
        _setError('خطأ في تحميل المواعيد: ${e.message}');
        debugPrint('خطأ في loadUserAppointments: $e');
      }
      _userAppointments = []; // تفريغ القائمة في حالة الخطأ
    } catch (e) {
      _setError('خطأ في تحميل المواعيد');
      debugPrint('خطأ في loadUserAppointments: $e');
      _userAppointments = []; // تفريغ القائمة في حالة الخطأ
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> bookAppointment({
    required String providerId,
    required DateTime appointmentDate,
    required String serviceType,
    String? notes,
  }) async {
    if (_currentUserId == null) {
      _setError('يجب تسجيل الدخول أولاً لحجز موعد');
      notifyListeners();
      return false;
    }

    try {
      _setLoading(true);
      _setError(null);

      await _firestore.collection('appointments').add({
        'userId': _currentUserId,
        'providerId': providerId,
        'date': Timestamp.fromDate(appointmentDate),
        'service': serviceType,
        'notes': notes,
        'status': 'scheduled',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await loadUserAppointments();
      return true;
    } catch (e) {
      _setError('خطأ في حجز الموعد: ${e.toString()}');
      debugPrint('خطأ في bookAppointment: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> cancelAppointment(String appointmentId) async {
    try {
      _setLoading(true);
      _setError(null);

      await _firestore.collection('appointments').doc(appointmentId).update({
        'status': 'cancelled',
        'cancelledAt': FieldValue.serverTimestamp(),
      });

      await loadUserAppointments();
      return true;
    } catch (e) {
      _setError('خطأ في إلغاء الموعد');
      debugPrint('خطأ في cancelAppointment: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void selectProvider(ServiceProvider provider) {
    _selectedProvider = provider;
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }

  // Add this new constructor to automatically load service providers
  AppointmentProvider() {
    // Don't automatically load service providers when provider is initialized
    // Service providers will be loaded when needed
  }
}
