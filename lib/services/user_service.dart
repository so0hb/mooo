/*
 * ملف user_service.dart - خدمة تنسيق المستخدم
 * 
 * ماذا تفعل هذه الخدمة:
 * 1. تنسيق بين مزود المصادقة ومقدمي الخدمات الأخرى
 * 2. إشعار جميع المقدمي الخدمات بتغيير حالة المستخدم
 * 3. إدارة تحميل البيانات الأولية بعد تسجيل الدخول
 */

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/course_provider.dart';
import '../providers/appointment_provider.dart';
import '../providers/task_provider.dart';

/// Service to coordinate user state changes between providers
class UserService {
  /// Notify all providers of user state change
  static void notifyProvidersOfUserChange(BuildContext context) {
    try {
      // الحصول على مزود المصادقة
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final userId = authProvider.userId;

      // إشعار مزود الدورات
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );
      courseProvider.setCurrentUserId(userId);

      // إشعار مزود المواعيد
      final appointmentProvider = Provider.of<AppointmentProvider>(
        context,
        listen: false,
      );
      appointmentProvider.setCurrentUserId(userId);

      // إشعار مزود المهام
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      taskProvider.setCurrentUserId(userId);

      // تحميل البيانات الأولية إذا كان المستخدم مسجل دخول
      if (userId != null) {
        _loadInitialData(context);
      }
    } catch (e) {
      debugPrint('خطأ في إشعار مقدمي الخدمات: $e');
    }
  }

  /// تحميل البيانات الأولية بعد تسجيل الدخول
  static Future<void> _loadInitialData(BuildContext context) async {
    try {
      // تحميل بيانات المستخدم
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.loadUserData();

      // تحميل الدورات
      final courseProvider = Provider.of<CourseProvider>(
        context,
        listen: false,
      );
      await courseProvider.loadUserCourses();

      // تحميل المواعيد
      final appointmentProvider = Provider.of<AppointmentProvider>(
        context,
        listen: false,
      );
      await appointmentProvider.loadUserAppointments();

      // تحميل المهام
      final taskProvider = Provider.of<TaskProvider>(context, listen: false);
      await taskProvider.loadUserTasks();
    } catch (e) {
      debugPrint('خطأ في تحميل البيانات الأولية: $e');
    }
  }
}
