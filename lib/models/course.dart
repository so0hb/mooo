/*
 * ملف course.dart - نموذج الدورة التعليمية
 * 
 * ماذا يفعل هذا النموذج:
 * 1. يمثل بنية بيانات الدورة التعليمية
 * 2. يحتوي على جميع المعلومات المطلوبة للدورة
 * 3. يدعم التحويل من وإلى JSON و Firestore
 * 4. يحتوي على دوال مساعدة للحسابات والتحقق
 * 5. يدعم التحديث والنسخ مع تعديلات
 */

import 'package:cloud_firestore/cloud_firestore.dart';
import 'lesson.dart';

/*
 * كلاس Course - نموذج الدورة التعليمية
 */
class Course {
  /// معرف الدورة الفريد
  final String id;

  /// عنوان الدورة
  final String title;

  /// وصف الدورة
  final String description;

  /// وصف مختصر للدورة
  final String shortDescription;

  /// اسم المدرب
  final String instructor;

  /// صورة المدرب
  final String instructorImage;

  /// نبذة عن المدرب
  final String instructorBio;

  /// صورة الدورة الرئيسية
  final String imageUrl;

  /// فيديو المعاينة
  final String? previewVideoUrl;

  /// تصنيف الدورة
  final String category;

  /// مستوى الصعوبة (مبتدئ، متوسط، متقدم، خبير)
  final String level;

  /// مدة الدورة بالدقائق
  final int duration;

  /// عدد الدروس
  final int lessonsCount;

  /// قائمة الدروس
  final List<Lesson> lessons;

  /// السعر (0 للدورات المجانية)
  final double price;

  /// السعر بعد الخصم
  final double? discountPrice;

  /// نسبة الخصم
  final double? discountPercentage;

  /// تاريخ انتهاء الخصم
  final DateTime? discountEndDate;

  /// التقييم (من 0 إلى 5)
  final double rating;

  /// عدد التقييمات
  final int ratingsCount;

  /// عدد الطلاب المسجلين
  final int enrolledStudents;

  /// اللغة
  final String language;

  /// الكلمات المفتاحية
  final List<String> tags;

  /// المتطلبات المسبقة
  final List<String> prerequisites;

  /// ما ستتعلمه في هذه الدورة
  final List<String> learningOutcomes;

  /// الشهادة متاحة
  final bool hasCertificate;

  /// دعم الأسئلة والأجوبة
  final bool hasQA;

  /// الوصول مدى الحياة
  final bool lifetimeAccess;

  /// متاح للهاتف المحمول
  final bool mobileAccess;

  /// حالة النشر
  final bool isPublished;

  /// مميز
  final bool isFeatured;

  /// تاريخ الإنشاء
  final DateTime createdAt;

  /// تاريخ آخر تحديث
  final DateTime updatedAt;

  /// معرف المدرب
  final String instructorId;

  /*
   * منشئ الكلاس الرئيسي
   */
  const Course({
    required this.id,
    required this.title,
    required this.description,
    required this.shortDescription,
    required this.instructor,
    required this.instructorImage,
    required this.instructorBio,
    required this.imageUrl,
    this.previewVideoUrl,
    required this.category,
    required this.level,
    required this.duration,
    required this.lessonsCount,
    required this.lessons,
    required this.price,
    this.discountPrice,
    this.discountPercentage,
    this.discountEndDate,
    required this.rating,
    required this.ratingsCount,
    required this.enrolledStudents,
    required this.language,
    required this.tags,
    required this.prerequisites,
    required this.learningOutcomes,
    required this.hasCertificate,
    required this.hasQA,
    required this.lifetimeAccess,
    required this.mobileAccess,
    required this.isPublished,
    required this.isFeatured,
    required this.createdAt,
    required this.updatedAt,
    required this.instructorId,
  });

  /*
   * منشئ فارغ للاستخدام في الحالات الاستثنائية
   */
  factory Course.empty() {
    return Course(
      id: '',
      title: '',
      description: '',
      shortDescription: '',
      instructor: '',
      instructorImage: '',
      instructorBio: '',
      imageUrl: '',
      category: '',
      level: '',
      duration: 0,
      lessonsCount: 0,
      lessons: [],
      price: 0.0,
      rating: 0.0,
      ratingsCount: 0,
      enrolledStudents: 0,
      language: 'العربية',
      tags: [],
      prerequisites: [],
      learningOutcomes: [],
      hasCertificate: false,
      hasQA: false,
      lifetimeAccess: false,
      mobileAccess: false,
      isPublished: false,
      isFeatured: false,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      instructorId: '',
    );
  }

  /*
   * منشئ من Firestore Document
   */
  factory Course.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    return Course(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      shortDescription: data['shortDescription'] ?? '',
      instructor: data['instructor'] ?? '',
      instructorImage: data['instructorImage'] ?? '',
      instructorBio: data['instructorBio'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      previewVideoUrl: data['previewVideoUrl'],
      category: data['category'] ?? '',
      level: data['level'] ?? 'مبتدئ',
      duration: data['duration'] ?? 0,
      lessonsCount: data['lessonsCount'] ?? 0,
      lessons:
          (data['lessons'] as List<dynamic>?)
              ?.map((lessonData) => Lesson.fromMap(lessonData))
              .toList() ??
          [],
      price: (data['price'] ?? 0.0).toDouble(),
      discountPrice: data['discountPrice']?.toDouble(),
      discountPercentage: data['discountPercentage']?.toDouble(),
      discountEndDate: data['discountEndDate'] != null
          ? (data['discountEndDate'] as Timestamp).toDate()
          : null,
      rating: (data['rating'] ?? 0.0).toDouble(),
      ratingsCount: data['ratingsCount'] ?? 0,
      enrolledStudents: data['enrolledStudents'] ?? 0,
      language: data['language'] ?? 'العربية',
      tags: List<String>.from(data['tags'] ?? []),
      prerequisites: List<String>.from(data['prerequisites'] ?? []),
      learningOutcomes: List<String>.from(data['learningOutcomes'] ?? []),
      hasCertificate: data['hasCertificate'] ?? false,
      hasQA: data['hasQA'] ?? false,
      lifetimeAccess: data['lifetimeAccess'] ?? false,
      mobileAccess: data['mobileAccess'] ?? false,
      isPublished: data['isPublished'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      updatedAt: data['updatedAt'] != null
          ? (data['updatedAt'] as Timestamp).toDate()
          : DateTime.now(),
      instructorId: data['instructorId'] ?? '',
    );
  }

  /*
   * منشئ من JSON Map
   */
  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      shortDescription: json['shortDescription'] ?? '',
      instructor: json['instructor'] ?? '',
      instructorImage: json['instructorImage'] ?? '',
      instructorBio: json['instructorBio'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      previewVideoUrl: json['previewVideoUrl'],
      category: json['category'] ?? '',
      level: json['level'] ?? 'مبتدئ',
      duration: json['duration'] ?? 0,
      lessonsCount: json['lessonsCount'] ?? 0,
      lessons:
          (json['lessons'] as List<dynamic>?)
              ?.map((lessonData) => Lesson.fromMap(lessonData))
              .toList() ??
          [],
      price: (json['price'] ?? 0.0).toDouble(),
      discountPrice: json['discountPrice']?.toDouble(),
      discountPercentage: json['discountPercentage']?.toDouble(),
      discountEndDate: json['discountEndDate'] != null
          ? DateTime.parse(json['discountEndDate'])
          : null,
      rating: (json['rating'] ?? 0.0).toDouble(),
      ratingsCount: json['ratingsCount'] ?? 0,
      enrolledStudents: json['enrolledStudents'] ?? 0,
      language: json['language'] ?? 'العربية',
      tags: List<String>.from(json['tags'] ?? []),
      prerequisites: List<String>.from(json['prerequisites'] ?? []),
      learningOutcomes: List<String>.from(json['learningOutcomes'] ?? []),
      hasCertificate: json['hasCertificate'] ?? false,
      hasQA: json['hasQA'] ?? false,
      lifetimeAccess: json['lifetimeAccess'] ?? false,
      mobileAccess: json['mobileAccess'] ?? false,
      isPublished: json['isPublished'] ?? false,
      isFeatured: json['isFeatured'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
      instructorId: json['instructorId'] ?? '',
    );
  }

  /*
   * تحويل إلى JSON Map
   */
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'shortDescription': shortDescription,
      'instructor': instructor,
      'instructorImage': instructorImage,
      'instructorBio': instructorBio,
      'imageUrl': imageUrl,
      'previewVideoUrl': previewVideoUrl,
      'category': category,
      'level': level,
      'duration': duration,
      'lessonsCount': lessonsCount,
      'lessons': lessons.map((lesson) => lesson.toMap()).toList(),
      'price': price,
      'discountPrice': discountPrice,
      'discountPercentage': discountPercentage,
      'discountEndDate': discountEndDate?.toIso8601String(),
      'rating': rating,
      'ratingsCount': ratingsCount,
      'enrolledStudents': enrolledStudents,
      'language': language,
      'tags': tags,
      'prerequisites': prerequisites,
      'learningOutcomes': learningOutcomes,
      'hasCertificate': hasCertificate,
      'hasQA': hasQA,
      'lifetimeAccess': lifetimeAccess,
      'mobileAccess': mobileAccess,
      'isPublished': isPublished,
      'isFeatured': isFeatured,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'instructorId': instructorId,
    };
  }

  /*
   * تحويل إلى Firestore Map
   */
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'shortDescription': shortDescription,
      'instructor': instructor,
      'instructorImage': instructorImage,
      'instructorBio': instructorBio,
      'imageUrl': imageUrl,
      'previewVideoUrl': previewVideoUrl,
      'category': category,
      'level': level,
      'duration': duration,
      'lessonsCount': lessonsCount,
      'lessons': lessons.map((lesson) => lesson.toMap()).toList(),
      'price': price,
      'discountPrice': discountPrice,
      'discountPercentage': discountPercentage,
      'discountEndDate': discountEndDate != null
          ? Timestamp.fromDate(discountEndDate!)
          : null,
      'rating': rating,
      'ratingsCount': ratingsCount,
      'enrolledStudents': enrolledStudents,
      'language': language,
      'tags': tags,
      'prerequisites': prerequisites,
      'learningOutcomes': learningOutcomes,
      'hasCertificate': hasCertificate,
      'hasQA': hasQA,
      'lifetimeAccess': lifetimeAccess,
      'mobileAccess': mobileAccess,
      'isPublished': isPublished,
      'isFeatured': isFeatured,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'instructorId': instructorId,
    };
  }

  /*
   * نسخ الكائن مع تعديلات
   */
  Course copyWith({
    String? id,
    String? title,
    String? description,
    String? shortDescription,
    String? instructor,
    String? instructorImage,
    String? instructorBio,
    String? imageUrl,
    String? previewVideoUrl,
    String? category,
    String? level,
    int? duration,
    int? lessonsCount,
    List<Lesson>? lessons,
    double? price,
    double? discountPrice,
    double? discountPercentage,
    DateTime? discountEndDate,
    double? rating,
    int? ratingsCount,
    int? enrolledStudents,
    String? language,
    List<String>? tags,
    List<String>? prerequisites,
    List<String>? learningOutcomes,
    bool? hasCertificate,
    bool? hasQA,
    bool? lifetimeAccess,
    bool? mobileAccess,
    bool? isPublished,
    bool? isFeatured,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? instructorId,
  }) {
    return Course(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      instructor: instructor ?? this.instructor,
      instructorImage: instructorImage ?? this.instructorImage,
      instructorBio: instructorBio ?? this.instructorBio,
      imageUrl: imageUrl ?? this.imageUrl,
      previewVideoUrl: previewVideoUrl ?? this.previewVideoUrl,
      category: category ?? this.category,
      level: level ?? this.level,
      duration: duration ?? this.duration,
      lessonsCount: lessonsCount ?? this.lessonsCount,
      lessons: lessons ?? this.lessons,
      price: price ?? this.price,
      discountPrice: discountPrice ?? this.discountPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      discountEndDate: discountEndDate ?? this.discountEndDate,
      rating: rating ?? this.rating,
      ratingsCount: ratingsCount ?? this.ratingsCount,
      enrolledStudents: enrolledStudents ?? this.enrolledStudents,
      language: language ?? this.language,
      tags: tags ?? this.tags,
      prerequisites: prerequisites ?? this.prerequisites,
      learningOutcomes: learningOutcomes ?? this.learningOutcomes,
      hasCertificate: hasCertificate ?? this.hasCertificate,
      hasQA: hasQA ?? this.hasQA,
      lifetimeAccess: lifetimeAccess ?? this.lifetimeAccess,
      mobileAccess: mobileAccess ?? this.mobileAccess,
      isPublished: isPublished ?? this.isPublished,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      instructorId: instructorId ?? this.instructorId,
    );
  }

  // ===== الدوال المساعدة =====

  /*
   * التحقق من كون الدورة مجانية
   */
  bool get isFree => price == 0.0;

  /*
   * الحصول على اسم المدرب (alias for instructor)
   */
  String get instructorName => instructor;

  /*
   * الحصول على عدد التقييمات (alias for ratingsCount)
   */
  int get reviewsCount => ratingsCount;

  /*
   * العملة (assuming YER for Yemeni Rial)
   */
  String get currency => 'YER';

  /*
   * الحصول على السعر الفعلي (مع الخصم إن وجد)
   */
  double get effectivePrice {
    if (discountPrice != null && isDiscountValid) {
      return discountPrice!;
    }
    return price;
  }

  /*
   * التحقق من صحة الخصم
   */
  bool get isDiscountValid {
    if (discountEndDate == null) return discountPrice != null;
    return discountPrice != null && DateTime.now().isBefore(discountEndDate!);
  }

  /*
   * الحصول على نص المدة المنسق
   */
  String get formattedDuration {
    if (duration < 60) {
      return '$duration دقيقة';
    } else if (duration < 1440) {
      // أقل من 24 ساعة
      final hours = duration ~/ 60;
      final minutes = duration % 60;
      if (minutes == 0) {
        return '$hours ساعة';
      } else {
        return '$hours ساعة و $minutes دقيقة';
      }
    } else {
      final days = duration ~/ 1440;
      final remainingHours = (duration % 1440) ~/ 60;
      if (remainingHours == 0) {
        return '$days يوم';
      } else {
        return '$days يوم و $remainingHours ساعة';
      }
    }
  }

  /*
   * الحصول على نص التقييم المنسق
   */
  String get formattedRating {
    return rating.toStringAsFixed(1);
  }

  /*
   * الحصول على نص عدد الطلاب المنسق
   */
  String get formattedEnrolledStudents {
    if (enrolledStudents < 1000) {
      return '$enrolledStudents طالب';
    } else if (enrolledStudents < 1000000) {
      final thousands = (enrolledStudents / 1000).toStringAsFixed(1);
      return '${thousands}ألف طالب';
    } else {
      final millions = (enrolledStudents / 1000000).toStringAsFixed(1);
      return '${millions}مليون طالب';
    }
  }

  /*
   * الحصول على لون المستوى
   */
  String get levelColor {
    switch (level) {
      case 'مبتدئ':
        return '#4CAF50'; // أخضر
      case 'متوسط':
        return '#FF9800'; // برتقالي
      case 'متقدم':
        return '#F44336'; // أحمر
      case 'خبير':
        return '#9C27B0'; // بنفسجي
      default:
        return '#757575'; // رمادي
    }
  }

  /*
   * التحقق من المساواة
   */
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Course && other.id == id;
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
    return 'Course(id: $id, title: $title, instructor: $instructor, price: $price)';
  }
}
