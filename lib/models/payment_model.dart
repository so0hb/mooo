/*
 * نماذج البيانات للدفع والمحافظ اليمنية
 */

import 'package:cloud_firestore/cloud_firestore.dart';

/// أنواع الدفع
enum PaymentType {
  courseEnrollment,
  appointment,
  service,
  subscription,
  other,
  course,
}

/// حالات الدفع
enum PaymentStatus {
  pending,
  processing,
  completed,
  failed,
  cancelled,
  refunded,
}

/// طلب الدفع
class PaymentRequest {
  final String id;
  final String walletType;
  final double amount;
  final double fees;
  final double totalAmount;
  final String currency;
  final String description;
  final String userId;
  final String referenceId;
  final PaymentType type;
  final PaymentStatus status;
  final Map<String, dynamic> metadata;
  final DateTime createdAt;
  final DateTime? updatedAt;

  PaymentRequest({
    required this.id,
    required this.walletType,
    required this.amount,
    required this.fees,
    required this.totalAmount,
    required this.currency,
    required this.description,
    required this.userId,
    required this.referenceId,
    required this.type,
    required this.status,
    required this.metadata,
    required this.createdAt,
    this.updatedAt,
  });

  /// تحويل إلى Map للحفظ في Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'walletType': walletType,
      'amount': amount,
      'fees': fees,
      'totalAmount': totalAmount,
      'currency': currency,
      'description': description,
      'userId': userId,
      'referenceId': referenceId,
      'type': type.toString().split('.').last,
      'status': status.toString().split('.').last,
      'metadata': metadata,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  /// إنشاء من Map
  factory PaymentRequest.fromMap(Map<String, dynamic> map) {
    return PaymentRequest(
      id: map['id'] ?? '',
      walletType: map['walletType'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      fees: (map['fees'] ?? 0).toDouble(),
      totalAmount: (map['totalAmount'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'YER',
      description: map['description'] ?? '',
      userId: map['userId'] ?? '',
      referenceId: map['referenceId'] ?? '',
      type: _parsePaymentType(map['type']),
      status: _parsePaymentStatus(map['status']),
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// نسخ مع تحديث
  PaymentRequest copyWith({
    String? id,
    String? walletType,
    double? amount,
    double? fees,
    double? totalAmount,
    String? currency,
    String? description,
    String? userId,
    String? referenceId,
    PaymentType? type,
    PaymentStatus? status,
    Map<String, dynamic>? metadata,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PaymentRequest(
      id: id ?? this.id,
      walletType: walletType ?? this.walletType,
      amount: amount ?? this.amount,
      fees: fees ?? this.fees,
      totalAmount: totalAmount ?? this.totalAmount,
      currency: currency ?? this.currency,
      description: description ?? this.description,
      userId: userId ?? this.userId,
      referenceId: referenceId ?? this.referenceId,
      type: type ?? this.type,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// تنسيق المبلغ
  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} ريال يمني';
  }

  /// تنسيق الرسوم
  String get formattedFees {
    return '${fees.toStringAsFixed(0)} ريال يمني';
  }

  /// تنسيق المبلغ الإجمالي
  String get formattedTotalAmount {
    return '${totalAmount.toStringAsFixed(0)} ريال يمني';
  }

  /// اسم نوع الدفع بالعربية
  String get typeNameAr {
    switch (type) {
      case PaymentType.courseEnrollment:
        return 'تسجيل في دورة';
      case PaymentType.appointment:
        return 'حجز موعد';
      case PaymentType.service:
        return 'خدمة';
      case PaymentType.subscription:
        return 'اشتراك';
      case PaymentType.other:
        return 'أخرى';
      case PaymentType.course:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  /// اسم حالة الدفع بالعربية
  String get statusNameAr {
    switch (status) {
      case PaymentStatus.pending:
        return 'في الانتظار';
      case PaymentStatus.processing:
        return 'قيد المعالجة';
      case PaymentStatus.completed:
        return 'مكتمل';
      case PaymentStatus.failed:
        return 'فشل';
      case PaymentStatus.cancelled:
        return 'ملغي';
      case PaymentStatus.refunded:
        return 'مسترد';
    }
  }

  static PaymentType _parsePaymentType(String? type) {
    switch (type) {
      case 'courseEnrollment':
        return PaymentType.courseEnrollment;
      case 'appointment':
        return PaymentType.appointment;
      case 'service':
        return PaymentType.service;
      case 'subscription':
        return PaymentType.subscription;
      default:
        return PaymentType.other;
    }
  }

  static PaymentStatus _parsePaymentStatus(String? status) {
    switch (status) {
      case 'pending':
        return PaymentStatus.pending;
      case 'processing':
        return PaymentStatus.processing;
      case 'completed':
        return PaymentStatus.completed;
      case 'failed':
        return PaymentStatus.failed;
      case 'cancelled':
        return PaymentStatus.cancelled;
      case 'refunded':
        return PaymentStatus.refunded;
      default:
        return PaymentStatus.pending;
    }
  }
}

/// استجابة الدفع
class PaymentResponse {
  final bool success;
  final String? transactionId;
  final String? paymentUrl;
  final String message;
  final String? error;
  final Map<String, dynamic>? data;

  PaymentResponse({
    required this.success,
    this.transactionId,
    this.paymentUrl,
    required this.message,
    this.error,
    this.data,
  });

  /// تحويل إلى Map
  Map<String, dynamic> toMap() {
    return {
      'success': success,
      'transactionId': transactionId,
      'paymentUrl': paymentUrl,
      'message': message,
      'error': error,
      'data': data,
    };
  }

  /// إنشاء من Map
  factory PaymentResponse.fromMap(Map<String, dynamic> map) {
    return PaymentResponse(
      success: map['success'] ?? false,
      transactionId: map['transactionId'],
      paymentUrl: map['paymentUrl'],
      message: map['message'] ?? '',
      error: map['error'],
      data: map['data'],
    );
  }
}

/// معلومات المحفظة
class WalletInfo {
  final String id;
  final String name;
  final String nameEn;
  final String icon;
  final String color;
  final double fees;
  final bool isActive;
  final String description;
  final List<String> features;

  WalletInfo({
    required this.id,
    required this.name,
    required this.nameEn,
    required this.icon,
    required this.color,
    required this.fees,
    required this.isActive,
    required this.description,
    required this.features,
  });

  /// تنسيق الرسوم كنسبة مئوية
  String get formattedFees {
    return '${(fees * 100).toStringAsFixed(1)}%';
  }

  /// تحويل إلى Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'nameEn': nameEn,
      'icon': icon,
      'color': color,
      'fees': fees,
      'isActive': isActive,
      'description': description,
      'features': features,
    };
  }

  /// إنشاء من Map
  factory WalletInfo.fromMap(Map<String, dynamic> map) {
    return WalletInfo(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      nameEn: map['nameEn'] ?? '',
      icon: map['icon'] ?? '',
      color: map['color'] ?? '#000000',
      fees: (map['fees'] ?? 0).toDouble(),
      isActive: map['isActive'] ?? false,
      description: map['description'] ?? '',
      features: List<String>.from(map['features'] ?? []),
    );
  }
}

/// سجل الدفع
class PaymentRecord {
  final String id;
  final String userId;
  final PaymentType type;
  final String referenceId;
  final double amount;
  final String currency;
  final String method;
  final PaymentStatus status;
  final String? transactionId;
  final String? walletNumber;
  final DateTime createdAt;
  final DateTime? completedAt;
  final Map<String, dynamic> metadata;

  PaymentRecord({
    required this.id,
    required this.userId,
    required this.type,
    required this.referenceId,
    required this.amount,
    required this.currency,
    required this.method,
    required this.status,
    this.transactionId,
    this.walletNumber,
    required this.createdAt,
    this.completedAt,
    required this.metadata,
  });

  /// تحويل إلى Map للحفظ في Firebase
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'type': type.toString().split('.').last,
      'referenceId': referenceId,
      'amount': amount,
      'currency': currency,
      'method': method,
      'status': status.toString().split('.').last,
      'transactionId': transactionId,
      'walletNumber': walletNumber,
      'createdAt': Timestamp.fromDate(createdAt),
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'metadata': metadata,
    };
  }

  /// إنشاء من Map
  factory PaymentRecord.fromMap(Map<String, dynamic> map) {
    return PaymentRecord(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      type: PaymentRequest._parsePaymentType(map['type']),
      referenceId: map['referenceId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      currency: map['currency'] ?? 'YER',
      method: map['method'] ?? '',
      status: PaymentRequest._parsePaymentStatus(map['status']),
      transactionId: map['transactionId'],
      walletNumber: map['walletNumber'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      completedAt: map['completedAt'] != null
          ? (map['completedAt'] as Timestamp).toDate()
          : null,
      metadata: Map<String, dynamic>.from(map['metadata'] ?? {}),
    );
  }

  /// تنسيق المبلغ
  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} ريال يمني';
  }

  /// اسم نوع الدفع بالعربية
  String get typeNameAr {
    switch (type) {
      case PaymentType.courseEnrollment:
        return 'تسجيل في دورة';
      case PaymentType.appointment:
        return 'حجز موعد';
      case PaymentType.service:
        return 'خدمة';
      case PaymentType.subscription:
        return 'اشتراك';
      case PaymentType.other:
        return 'أخرى';
      case PaymentType.course:
        // TODO: Handle this case.
        throw UnimplementedError();
    }
  }

  /// اسم حالة الدفع بالعربية
  String get statusNameAr {
    switch (status) {
      case PaymentStatus.pending:
        return 'في الانتظار';
      case PaymentStatus.processing:
        return 'قيد المعالجة';
      case PaymentStatus.completed:
        return 'مكتمل';
      case PaymentStatus.failed:
        return 'فشل';
      case PaymentStatus.cancelled:
        return 'ملغي';
      case PaymentStatus.refunded:
        return 'مسترد';
    }
  }

  /// تنسيق التاريخ
  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  /// تنسيق الوقت
  String get formattedTime {
    return '${createdAt.hour.toString().padLeft(2, '0')}:${createdAt.minute.toString().padLeft(2, '0')}';
  }
}

/// إعدادات الدفع
class PaymentSettings {
  final String currency;
  final double minAmount;
  final double maxAmount;
  final List<WalletInfo> supportedWallets;
  final bool isEnabled;

  PaymentSettings({
    required this.currency,
    required this.minAmount,
    required this.maxAmount,
    required this.supportedWallets,
    required this.isEnabled,
  });

  /// تحويل إلى Map
  Map<String, dynamic> toMap() {
    return {
      'currency': currency,
      'minAmount': minAmount,
      'maxAmount': maxAmount,
      'supportedWallets': supportedWallets.map((w) => w.toMap()).toList(),
      'isEnabled': isEnabled,
    };
  }

  /// إنشاء من Map
  factory PaymentSettings.fromMap(Map<String, dynamic> map) {
    return PaymentSettings(
      currency: map['currency'] ?? 'YER',
      minAmount: (map['minAmount'] ?? 0).toDouble(),
      maxAmount: (map['maxAmount'] ?? 0).toDouble(),
      supportedWallets:
          (map['supportedWallets'] as List<dynamic>?)
              ?.map((w) => WalletInfo.fromMap(w))
              .toList() ??
          [],
      isEnabled: map['isEnabled'] ?? false,
    );
  }

  /// الحصول على محفظة بالمعرف
  WalletInfo? getWalletById(String id) {
    try {
      return supportedWallets.firstWhere((w) => w.id == id);
    } catch (e) {
      return null;
    }
  }

  /// الحصول على المحافظ النشطة
  List<WalletInfo> get activeWallets {
    return supportedWallets.where((w) => w.isActive).toList();
  }
}
