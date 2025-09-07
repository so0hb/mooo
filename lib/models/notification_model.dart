/*
 * ملف notification_model.dart - نموذج الإشعار
 * 
 * ماذا يفعل هذا النموذج:
 * 1. يمثل بنية بيانات الإشعار
 * 2. يحتوي على جميع المعلومات المطلوبة للإشعار
 * 3. يدعم التحويل من وإلى JSON و Firestore
 * 4. يحتوي على دوال مساعدة للحسابات والتحقق
 */

import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

/*
 * تعداد NotificationType - أنواع الإشعارات
 */
enum NotificationType {
  courses, // إشعارات متعلقة بالدورات التعليمية
  appointments, // إشعارات متعلقة بالمواعيد
  tasks, // إشعارات متعلقة بالمهام
  system, // إشعارات النظام
  reminder, // إشعارات التذكير
  update, // إشعارات التحديث
}

/*
 * كلاس NotificationModel - نموذج الإشعار
 */
class NotificationModel {
  /// معرف الإشعار
  final String id;

  /// معرف المستخدم
  final String userId;

  /// عنوان الإشعار
  final String title;

  /// محتوى الإشعار
  final String body;

  /// نوع الإشعار
  final NotificationType type;

  /// هل الإشعار مقروء
  final bool isRead;

  /// بيانات إضافية
  final Map<String, dynamic>? data;

  /// تاريخ الإنشاء
  final DateTime createdAt;

  /// تاريخ آخر تحديث
  final DateTime updatedAt;

  /*
   * منشئ الكلاس الرئيسي
   */
  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    this.data,
    required this.createdAt,
    required this.updatedAt,
  });

  /*
   * منشئ فارغ للاستخدام في الحالات الاستثنائية
   */
  factory NotificationModel.empty() {
    return NotificationModel(
      id: '',
      userId: '',
      title: '',
      body: '',
      type: NotificationType.system,
      isRead: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /*
   * منشئ من Firestore Document
   */
  factory NotificationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return NotificationModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      body: data['body'] ?? '',
      type: _parseNotificationType(data['type']),
      isRead: data['isRead'] ?? false,
      data: data['data'] as Map<String, dynamic>?,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  /*
   * تحويل إلى Firestore Map
   */
  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'body': body,
      'type': type.toString().split('.').last,
      'isRead': isRead,
      'data': data,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /*
   * نسخ الكائن مع تعديلات
   */
  NotificationModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    NotificationType? type,
    bool? isRead,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // ===== الدوال المساعدة =====

  /*
   * تحويل نوع الإشعار من نص إلى تعداد
   */
  static NotificationType _parseNotificationType(String? typeString) {
    if (typeString == null) return NotificationType.system;

    switch (typeString.toLowerCase()) {
      case 'course':
        return NotificationType.courses;
      case 'appointment':
        return NotificationType.appointments;
      case 'task':
        return NotificationType.tasks;
      case 'system':
        return NotificationType.system;
      case 'reminder':
        return NotificationType.reminder;
      case 'update':
        return NotificationType.update;
      default:
        return NotificationType.system;
    }
  }

  /*
   * الحصول على لون نوع الإشعار
   */
  Color get typeColor {
    switch (type) {
      case NotificationType.courses:
        return const Color(0xFF4CAF50); // أخضر
      case NotificationType.appointments:
        return const Color(0xFF2196F3); // أزرق
      case NotificationType.tasks:
        return const Color(0xFFFF9800); // برتقالي
      case NotificationType.system:
        return const Color(0xFF9C27B0); // بنفسجي
      case NotificationType.reminder:
        return const Color(0xFFFF5722); // أحمر برتقالي
      case NotificationType.update:
        return const Color(0xFF00BCD4); // سماوي
    }
  }

  /*
   * الحصول على أيقونة نوع الإشعار
   */
  IconData get typeIcon {
    switch (type) {
      case NotificationType.courses:
        return Icons.school;
      case NotificationType.appointments:
        return Icons.calendar_today;
      case NotificationType.tasks:
        return Icons.task_alt;
      case NotificationType.system:
        return Icons.settings;
      case NotificationType.reminder:
        return Icons.alarm;
      case NotificationType.update:
        return Icons.update;
    }
  }

  /*
   * التحقق من المساواة
   */
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationModel && other.id == id;
  }

  /*
   * الحصول على hash code
   */
  @override
  int get hashCode => id.hashCode;

  /*
   * تمثيل نصي للكائن
   */
  @override
  String toString() {
    return 'NotificationModel(id: $id, title: $title, type: $type, isRead: $isRead)';
  }
}
