/*
 * ملف notification_service.dart - خدمة الإشعارات المحلية
 * 
 * ماذا تفعل هذه الخدمة:
 * 1. إدارة الإشعارات المحلية
 * 2. جدولة الإشعارات المستقبلية
 * 3. إرسال تذكيرات المواعيد والمهام
 * 4. إدارة أذونات الإشعارات
 * 5. تخصيص أصوات وأنماط الإشعارات
 */

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static bool _isInitialized = false;

  /*
   * دالة initialize - تهيئة خدمة الإشعارات
   */
  static Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // تهيئة المناطق الزمنية
      tz.initializeTimeZones();

      // إعدادات Android
      const androidSettings = AndroidInitializationSettings(
        '@mipmap/ic_launcher',
      );

      // إعدادات iOS
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      // الإعدادات العامة
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      // تهيئة الإشعارات
      await _notifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      _isInitialized = true;
      debugPrint('✅ تم تهيئة خدمة الإشعارات');
    } catch (e) {
      debugPrint('❌ خطأ في تهيئة الإشعارات: $e');
    }
  }

  /*
   * دالة _onNotificationTapped - معالج النقر على الإشعار
   */
  static void _onNotificationTapped(NotificationResponse response) {
    debugPrint('تم النقر على الإشعار: ${response.payload}');
    // يمكن إضافة منطق التنقل هنا
  }

  /*
   * دالة requestPermissions - طلب أذونات الإشعارات
   */
  static Future<bool> requestPermissions() async {
    try {
      final result = await _notifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();

      return result ?? false;
    } catch (e) {
      debugPrint('❌ خطأ في طلب أذونات الإشعارات: $e');
      return false;
    }
  }

  /*
   * دالة showInstantNotification - عرض إشعار فوري
   */
  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
    Priority priority = Priority.defaultPriority,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'instant_notifications',
        'الإشعارات الفورية',
        channelDescription: 'إشعارات فورية للأحداث المهمة',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.show(id, title, body, details, payload: payload);
      debugPrint('✅ تم عرض الإشعار الفوري');
    } catch (e) {
      debugPrint('❌ خطأ في عرض الإشعار: $e');
    }
  }

  /*
   * دالة scheduleNotification - جدولة إشعار مستقبلي
   */
  static Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'scheduled_notifications',
        'الإشعارات المجدولة',
        channelDescription: 'إشعارات مجدولة للمواعيد والمهام',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const details = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        tz.TZDateTime.from(scheduledDate, tz.local),
        details,
        payload: payload,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );

      debugPrint('✅ تم جدولة الإشعار لـ $scheduledDate');
    } catch (e) {
      debugPrint('❌ خطأ في جدولة الإشعار: $e');
    }
  }

  /*
   * دالة scheduleAppointmentReminder - تذكير موعد
   */
  static Future<void> scheduleAppointmentReminder({
    required String appointmentId,
    required String providerName,
    required DateTime appointmentDate,
    int minutesBefore = 30,
  }) async {
    final reminderTime = appointmentDate.subtract(
      Duration(minutes: minutesBefore),
    );

    if (reminderTime.isBefore(DateTime.now())) {
      debugPrint('⚠️ وقت التذكير في الماضي');
      return;
    }

    await scheduleNotification(
      id: appointmentId.hashCode,
      title: 'تذكير موعد',
      body: 'لديك موعد مع $providerName خلال $minutesBefore دقيقة',
      scheduledDate: reminderTime,
      payload: 'appointment:$appointmentId',
    );
  }

  /*
   * دالة scheduleTaskReminder - تذكير مهمة
   */
  static Future<void> scheduleTaskReminder({
    required String taskId,
    required String taskTitle,
    required DateTime dueDate,
    int hoursBefore = 2,
  }) async {
    final reminderTime = dueDate.subtract(Duration(hours: hoursBefore));

    if (reminderTime.isBefore(DateTime.now())) {
      debugPrint('⚠️ وقت التذكير في الماضي');
      return;
    }

    await scheduleNotification(
      id: taskId.hashCode,
      title: 'تذكير مهمة',
      body: 'مهمة "$taskTitle" مستحقة خلال $hoursBefore ساعات',
      scheduledDate: reminderTime,
      payload: 'task:$taskId',
    );
  }

  /*
   * دالة cancelNotification - إلغاء إشعار
   */
  static Future<void> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
      debugPrint('✅ تم إلغاء الإشعار $id');
    } catch (e) {
      debugPrint('❌ خطأ في إلغاء الإشعار: $e');
    }
  }

  /*
   * دالة cancelAllNotifications - إلغاء جميع الإشعارات
   */
  static Future<void> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      debugPrint('✅ تم إلغاء جميع الإشعارات');
    } catch (e) {
      debugPrint('❌ خطأ في إلغاء الإشعارات: $e');
    }
  }

  /*
   * دالة getPendingNotifications - الحصول على الإشعارات المعلقة
   */
  static Future<List<PendingNotificationRequest>>
  getPendingNotifications() async {
    try {
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      debugPrint('❌ خطأ في الحصول على الإشعارات المعلقة: $e');
      return [];
    }
  }
}
