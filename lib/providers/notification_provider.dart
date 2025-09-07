/*
 * ملف notification_provider.dart - مزود الإشعارات
 * 
 * ماذا يفعل هذا المزود:
 * 1. إدارة الإشعارات المحلية والبعيدة
 * 2. تحميل الإشعارات من Firestore
 * 3. تحديث حالة الإشعارات (مقروءة/غير مقروءة)
 * 4. حذف الإشعارات
 * 5. مزامنة الإشعارات مع الخادم
 */

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationProvider with ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  // Notification settings
  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  // ===== الخصائص =====

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;

  // ===== الدوال =====

  /*
   * دالة loadNotifications - تحميل إشعارات المستخدم
   */
  Future<void> loadNotifications(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      _notifications = snapshot.docs
          .map((doc) => NotificationModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      debugPrint('❌ خطأ في تحميل الإشعارات: $e');
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /*
   * دالة addNotification - إضافة إشعار جديد
   */
  Future<void> addNotification(NotificationModel notification) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(notification.id)
          .set(notification.toFirestore());

      _notifications.insert(0, notification);
      notifyListeners();
    } catch (e) {
      debugPrint('❌ خطأ في إضافة الإشعار: $e');
    }
  }

  /*
   * دالة markAsRead - تحديد إشعار كمقروء
   */
  Future<void> markAsRead(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).update({
        'isRead': true,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        _notifications[index] = _notifications[index].copyWith(
          isRead: true,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('❌ خطأ في تحديد الإشعار كمقروء: $e');
    }
  }

  /*
   * دالة markAllAsRead - تحديد جميع الإشعارات كمقروءة
   */
  Future<void> markAllAsRead(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .where('isRead', isEqualTo: false)
          .get();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {
          'isRead': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      _notifications = _notifications.map((n) {
        return n.copyWith(isRead: true, updatedAt: DateTime.now());
      }).toList();

      notifyListeners();
    } catch (e) {
      debugPrint('❌ خطأ في تحديد جميع الإشعارات كمقروءة: $e');
    }
  }

  /*
   * دالة deleteNotification - حذف إشعار
   */
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _firestore.collection('notifications').doc(notificationId).delete();

      _notifications.removeWhere((n) => n.id == notificationId);
      notifyListeners();
    } catch (e) {
      debugPrint('❌ خطأ في حذف الإشعار: $e');
    }
  }

  /*
   * دالة clearAllNotifications - مسح جميع الإشعارات
   */
  Future<void> clearAllNotifications(String userId) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: userId)
          .get();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();

      _notifications.clear();
      notifyListeners();
    } catch (e) {
      debugPrint('❌ خطأ في مسح جميع الإشعارات: $e');
    }
  }

  /*
   * دالة getUnreadCount - الحصول على عدد الإشعارات غير المقروءة
   */
  int getUnreadCount() {
    return _notifications.where((n) => !n.isRead).length;
  }

  /*
   * دالة setNotificationsEnabled - تفعيل/تعطيل الإشعارات
   */
  void setNotificationsEnabled(bool enabled) {
    _notificationsEnabled = enabled;
    notifyListeners();
  }

  /*
   * دالة setSoundEnabled - تفعيل/تعطيل صوت الإشعارات
   */
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    notifyListeners();
  }

  /*
   * دالة setVibrationEnabled - تفعيل/تعطيل اهتزاز الإشعارات
   */
  void setVibrationEnabled(bool enabled) {
    _vibrationEnabled = enabled;
    notifyListeners();
  }

  /*
   * دالة resetSettings - إعادة تعيين إعدادات الإشعارات
   */
  void resetSettings() {
    _notificationsEnabled = true;
    _soundEnabled = true;
    _vibrationEnabled = true;
    notifyListeners();
  }

  /*
   * دالة dispose - تنظيف الموارد
   */
  @override
  void dispose() {
    _notifications.clear();
    super.dispose();
  }
}
