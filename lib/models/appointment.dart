/*
 * ملف appointment.dart - نموذج الموعد
 */

import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String id;
  final String userId;
  final String providerId;
  final String providerName;
  final String serviceType;
  final String serviceTitle;
  final DateTime appointmentDate;
  final DateTime dateTime; // Alias for appointmentDate
  final String status; // pending, confirmed, cancelled, completed
  final String? notes;
  final String location;
  final int duration; // in minutes
  final double price;
  final String currency;
  final DateTime createdAt;
  final DateTime? cancelledAt;
  final DateTime? completedAt;

  const Appointment({
    required this.id,
    required this.userId,
    required this.providerId,
    required this.providerName,
    required this.serviceType,
    required this.serviceTitle,
    required this.appointmentDate,
    required this.status,
    this.notes,
    required this.location,
    required this.duration,
    required this.price,
    required this.currency,
    required this.createdAt,
    this.cancelledAt,
    this.completedAt,
  }) : dateTime = appointmentDate;

  factory Appointment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Appointment(
      id: doc.id,
      userId: data['userId'] ?? '',
      providerId: data['providerId'] ?? '',
      providerName: data['providerName'] ?? '',
      serviceType: data['serviceType'] ?? '',
      serviceTitle: data['serviceTitle'] ?? data['serviceType'] ?? '',
      appointmentDate: (data['appointmentDate'] as Timestamp).toDate(),
      status: data['status'] ?? 'pending',
      notes: data['notes'],
      location: data['location'] ?? '',
      duration: data['duration'] ?? 60,
      price: (data['price'] ?? 0.0).toDouble(),
      currency: data['currency'] ?? 'YER',
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      cancelledAt: data['cancelledAt'] != null
          ? (data['cancelledAt'] as Timestamp).toDate()
          : null,
      completedAt: data['completedAt'] != null
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'providerId': providerId,
      'providerName': providerName,
      'serviceType': serviceType,
      'serviceTitle': serviceTitle,
      'appointmentDate': Timestamp.fromDate(appointmentDate),
      'status': status,
      'notes': notes,
      'location': location,
      'duration': duration,
      'price': price,
      'currency': currency,
      'createdAt': Timestamp.fromDate(createdAt),
      'cancelledAt': cancelledAt != null
          ? Timestamp.fromDate(cancelledAt!)
          : null,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
    };
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';

  String get statusText {
    switch (status) {
      case 'pending':
        return 'في الانتظار';
      case 'confirmed':
        return 'مؤكد';
      case 'cancelled':
        return 'ملغي';
      case 'completed':
        return 'مكتمل';
      default:
        return 'غير معروف';
    }
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Appointment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
