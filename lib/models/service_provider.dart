/*
 * ملف service_provider.dart - نموذج مقدم الخدمة
 */

import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceProvider {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final String category;
  final List<String> services;
  final double rating;
  final int reviewsCount;
  final String location;
  final String phone;
  final String email;
  final List<String> workingDays;
  final String workingHours;
  final bool isActive;
  final DateTime createdAt;

  const ServiceProvider({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.category,
    required this.services,
    required this.rating,
    required this.reviewsCount,
    required this.location,
    required this.phone,
    required this.email,
    required this.workingDays,
    required this.workingHours,
    required this.isActive,
    required this.createdAt,
  });

  factory ServiceProvider.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return ServiceProvider(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      category: data['category'] ?? '',
      services: List<String>.from(data['services'] ?? []),
      rating: (data['rating'] ?? 0.0).toDouble(),
      reviewsCount: data['reviewsCount'] ?? 0,
      location: data['location'] ?? '',
      phone: data['phone'] ?? '',
      email: data['email'] ?? '',
      workingDays: List<String>.from(data['workingDays'] ?? []),
      workingHours: data['workingHours'] ?? '',
      isActive: data['isActive'] ?? true,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'imageUrl': imageUrl,
      'category': category,
      'services': services,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'location': location,
      'phone': phone,
      'email': email,
      'workingDays': workingDays,
      'workingHours': workingHours,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  String get formattedRating => rating.toStringAsFixed(1);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ServiceProvider && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
