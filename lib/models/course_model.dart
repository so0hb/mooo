/*
 * نموذج الدورة التدريبية - Course Model
 * 
 * يحتوي على:
 * - معلومات الدورة الأساسية
 * - تفاصيل المحتوى والدروس
 * - نظام التقييم والمتابعة
 * - إحصائيات المشاهدة والتقدم
 * - نظام الشهادات
 */

import 'package:cloud_firestore/cloud_firestore.dart';

/// نموذج الدورة التدريبية
class Course {
  final String id;
  final String title;
  final String description;
  final String detailedDescription;
  final String instructorId;
  final String instructorName;
  final String instructorImage;
  final String category;
  final String level; // مبتدئ، متوسط، متقدم
  final String language;
  final String imageUrl;
  final String previewVideoUrl;
  final double price;
  final String currency;
  final Duration duration;
  final int lessonsCount;
  final int studentsCount;
  final double rating;
  final int reviewsCount;
  final List<String> tags;
  final List<String> requirements;
  final List<String> whatYouWillLearn;
  final List<CourseLesson> lessons;
  final List<CourseReview> reviews;
  final CourseStatistics statistics;
  final CourseCertificate? certificate;
  final bool isPublished;
  final bool isFeatured;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? publishedAt;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.detailedDescription,
    required this.instructorId,
    required this.instructorName,
    required this.instructorImage,
    required this.category,
    required this.level,
    required this.language,
    required this.imageUrl,
    required this.previewVideoUrl,
    required this.price,
    required this.currency,
    required this.duration,
    required this.lessonsCount,
    required this.studentsCount,
    required this.rating,
    required this.reviewsCount,
    required this.tags,
    required this.requirements,
    required this.whatYouWillLearn,
    required this.lessons,
    required this.reviews,
    required this.statistics,
    this.certificate,
    required this.isPublished,
    required this.isFeatured,
    required this.createdAt,
    required this.updatedAt,
    this.publishedAt,
  });

  /// تحويل من Firebase Document
  factory Course.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Course(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      detailedDescription: data['detailedDescription'] ?? '',
      instructorId: data['instructorId'] ?? '',
      instructorName: data['instructorName'] ?? '',
      instructorImage: data['instructorImage'] ?? '',
      category: data['category'] ?? '',
      level: data['level'] ?? '',
      language: data['language'] ?? 'العربية',
      imageUrl: data['imageUrl'] ?? '',
      previewVideoUrl: data['previewVideoUrl'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      currency: data['currency'] ?? 'YER',
      duration: Duration(minutes: data['durationMinutes'] ?? 0),
      lessonsCount: data['lessonsCount'] ?? 0,
      studentsCount: data['studentsCount'] ?? 0,
      rating: (data['rating'] ?? 0).toDouble(),
      reviewsCount: data['reviewsCount'] ?? 0,
      tags: List<String>.from(data['tags'] ?? []),
      requirements: List<String>.from(data['requirements'] ?? []),
      whatYouWillLearn: List<String>.from(data['whatYouWillLearn'] ?? []),
      lessons: (data['lessons'] as List<dynamic>?)
          ?.map((lesson) => CourseLesson.fromMap(lesson))
          .toList() ?? [],
      reviews: (data['reviews'] as List<dynamic>?)
          ?.map((review) => CourseReview.fromMap(review))
          .toList() ?? [],
      statistics: CourseStatistics.fromMap(data['statistics'] ?? {}),
      certificate: data['certificate'] != null 
          ? CourseCertificate.fromMap(data['certificate'])
          : null,
      isPublished: data['isPublished'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      publishedAt: data['publishedAt'] != null 
          ? (data['publishedAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// تحويل إلى Map للحفظ في Firebase
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'detailedDescription': detailedDescription,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'instructorImage': instructorImage,
      'category': category,
      'level': level,
      'language': language,
      'imageUrl': imageUrl,
      'previewVideoUrl': previewVideoUrl,
      'price': price,
      'currency': currency,
      'durationMinutes': duration.inMinutes,
      'lessonsCount': lessonsCount,
      'studentsCount': studentsCount,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'tags': tags,
      'requirements': requirements,
      'whatYouWillLearn': whatYouWillLearn,
      'lessons': lessons.map((lesson) => lesson.toMap()).toList(),
      'reviews': reviews.map((review) => review.toMap()).toList(),
      'statistics': statistics.toMap(),
      'certificate': certificate?.toMap(),
      'isPublished': isPublished,
      'isFeatured': isFeatured,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'publishedAt': publishedAt != null ? Timestamp.fromDate(publishedAt!) : null,
    };
  }

  /// نسخ الكائن مع تعديل بعض الخصائص
  Course copyWith({
    String? title,
    String? description,
    String? detailedDescription,
    String? instructorId,
    String? instructorName,
    String? instructorImage,
    String? category,
    String? level,
    String? language,
    String? imageUrl,
    String? previewVideoUrl,
    double? price,
    String? currency,
    Duration? duration,
    int? lessonsCount,
    int? studentsCount,
    double? rating,
    int? reviewsCount,
    List<String>? tags,
    List<String>? requirements,
    List<String>? whatYouWillLearn,
    List<CourseLesson>? lessons,
    List<CourseReview>? reviews,
    CourseStatistics? statistics,
    CourseCertificate? certificate,
    bool? isPublished,
    bool? isFeatured,
    DateTime? updatedAt,
    DateTime? publishedAt,
  }) {
    return Course(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      detailedDescription: detailedDescription ?? this.detailedDescription,
      instructorId: instructorId ?? this.instructorId,
      instructorName: instructorName ?? this.instructorName,
      instructorImage: instructorImage ?? this.instructorImage,
      category: category ?? this.category,
      level: level ?? this.level,
      language: language ?? this.language,
      imageUrl: imageUrl ?? this.imageUrl,
      previewVideoUrl: previewVideoUrl ?? this.previewVideoUrl,
      price: price ?? this.price,
      currency: currency ?? this.currency,
      duration: duration ?? this.duration,
      lessonsCount: lessonsCount ?? this.lessonsCount,
      studentsCount: studentsCount ?? this.studentsCount,
      rating: rating ?? this.rating,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      tags: tags ?? this.tags,
      requirements: requirements ?? this.requirements,
      whatYouWillLearn: whatYouWillLearn ?? this.whatYouWillLearn,
      lessons: lessons ?? this.lessons,
      reviews: reviews ?? this.reviews,
      statistics: statistics ?? this.statistics,
      certificate: certificate ?? this.certificate,
      isPublished: isPublished ?? this.isPublished,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      publishedAt: publishedAt ?? this.publishedAt,
    );
  }

  /// الحصول على مدة الدورة بصيغة نصية
  String get formattedDuration {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    
    if (hours > 0) {
      return minutes > 0 ? '$hours ساعة و $minutes دقيقة' : '$hours ساعة';
    } else {
      return '$minutes دقيقة';
    }
  }

  /// الحصول على السعر بصيغة نصية
  String get formattedPrice {
    if (price == 0) return 'مجاني';
    return '${price.toStringAsFixed(0)} $currency';
  }

  /// الحصول على التقييم بصيغة نصية
  String get formattedRating {
    return '${rating.toStringAsFixed(1)} ($reviewsCount تقييم)';
  }

  /// التحقق من إمكانية الوصول للدورة
  bool get isAccessible => isPublished;

  /// الحصول على نسبة الإكمال للطالب
  double getCompletionPercentage(String studentId) {
    if (lessons.isEmpty) return 0.0;
    
    final completedLessons = lessons.where((lesson) => 
        lesson.completedBy.contains(studentId)).length;
    
    return (completedLessons / lessons.length) * 100;
  }
}

/// نموذج درس الدورة
class CourseLesson {
  final String id;
  final String title;
  final String description;
  final String videoUrl;
  final Duration duration;
  final int order;
  final bool isPreview;
  final List<String> resources;
  final List<String> completedBy;
  final DateTime createdAt;

  CourseLesson({
    required this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    required this.duration,
    required this.order,
    required this.isPreview,
    required this.resources,
    required this.completedBy,
    required this.createdAt,
  });

  factory CourseLesson.fromMap(Map<String, dynamic> map) {
    return CourseLesson(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      videoUrl: map['videoUrl'] ?? '',
      duration: Duration(seconds: map['durationSeconds'] ?? 0),
      order: map['order'] ?? 0,
      isPreview: map['isPreview'] ?? false,
      resources: List<String>.from(map['resources'] ?? []),
      completedBy: List<String>.from(map['completedBy'] ?? []),
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'durationSeconds': duration.inSeconds,
      'order': order,
      'isPreview': isPreview,
      'resources': resources,
      'completedBy': completedBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// الحصول على مدة الدرس بصيغة نصية
  String get formattedDuration {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  /// التحقق من إكمال الطالب للدرس
  bool isCompletedBy(String studentId) {
    return completedBy.contains(studentId);
  }
}

/// نموذج تقييم الدورة
class CourseReview {
  final String id;
  final String studentId;
  final String studentName;
  final String studentImage;
  final double rating;
  final String comment;
  final DateTime createdAt;

  CourseReview({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.studentImage,
    required this.rating,
    required this.comment,
    required this.createdAt,
  });

  factory CourseReview.fromMap(Map<String, dynamic> map) {
    return CourseReview(
      id: map['id'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      studentImage: map['studentImage'] ?? '',
      rating: (map['rating'] ?? 0).toDouble(),
      comment: map['comment'] ?? '',
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'studentImage': studentImage,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// نموذج إحصائيات الدورة
class CourseStatistics {
  final int totalViews;
  final int totalWatchTime; // بالدقائق
  final int completionRate; // نسبة الإكمال
  final Map<String, int> viewsByCountry;
  final Map<String, int> viewsByAge;
  final List<DailyStats> dailyStats;

  CourseStatistics({
    required this.totalViews,
    required this.totalWatchTime,
    required this.completionRate,
    required this.viewsByCountry,
    required this.viewsByAge,
    required this.dailyStats,
  });

  factory CourseStatistics.fromMap(Map<String, dynamic> map) {
    return CourseStatistics(
      totalViews: map['totalViews'] ?? 0,
      totalWatchTime: map['totalWatchTime'] ?? 0,
      completionRate: map['completionRate'] ?? 0,
      viewsByCountry: Map<String, int>.from(map['viewsByCountry'] ?? {}),
      viewsByAge: Map<String, int>.from(map['viewsByAge'] ?? {}),
      dailyStats: (map['dailyStats'] as List<dynamic>?)
          ?.map((stat) => DailyStats.fromMap(stat))
          .toList() ?? [],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'totalViews': totalViews,
      'totalWatchTime': totalWatchTime,
      'completionRate': completionRate,
      'viewsByCountry': viewsByCountry,
      'viewsByAge': viewsByAge,
      'dailyStats': dailyStats.map((stat) => stat.toMap()).toList(),
    };
  }
}

/// نموذج الإحصائيات اليومية
class DailyStats {
  final DateTime date;
  final int views;
  final int watchTime;
  final int newStudents;

  DailyStats({
    required this.date,
    required this.views,
    required this.watchTime,
    required this.newStudents,
  });

  factory DailyStats.fromMap(Map<String, dynamic> map) {
    return DailyStats(
      date: (map['date'] as Timestamp).toDate(),
      views: map['views'] ?? 0,
      watchTime: map['watchTime'] ?? 0,
      newStudents: map['newStudents'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'views': views,
      'watchTime': watchTime,
      'newStudents': newStudents,
    };
  }
}

/// نموذج شهادة الدورة
class CourseCertificate {
  final String id;
  final String templateUrl;
  final String title;
  final String description;
  final bool isEnabled;
  final int minimumScore;
  final DateTime createdAt;

  CourseCertificate({
    required this.id,
    required this.templateUrl,
    required this.title,
    required this.description,
    required this.isEnabled,
    required this.minimumScore,
    required this.createdAt,
  });

  factory CourseCertificate.fromMap(Map<String, dynamic> map) {
    return CourseCertificate(
      id: map['id'] ?? '',
      templateUrl: map['templateUrl'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      isEnabled: map['isEnabled'] ?? false,
      minimumScore: map['minimumScore'] ?? 80,
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'templateUrl': templateUrl,
      'title': title,
      'description': description,
      'isEnabled': isEnabled,
      'minimumScore': minimumScore,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

/// نموذج تسجيل الطالب في الدورة
class CourseEnrollment {
  final String id;
  final String courseId;
  final String studentId;
  final DateTime enrolledAt;
  final DateTime? completedAt;
  final double progress;
  final int currentLessonIndex;
  final Map<String, DateTime> lessonProgress;
  final bool isCompleted;
  final double? finalScore;
  final String? certificateId;

  CourseEnrollment({
    required this.id,
    required this.courseId,
    required this.studentId,
    required this.enrolledAt,
    this.completedAt,
    required this.progress,
    required this.currentLessonIndex,
    required this.lessonProgress,
    required this.isCompleted,
    this.finalScore,
    this.certificateId,
  });

  factory CourseEnrollment.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    
    return CourseEnrollment(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      studentId: data['studentId'] ?? '',
      enrolledAt: (data['enrolledAt'] as Timestamp).toDate(),
      completedAt: data['completedAt'] != null 
          ? (data['completedAt'] as Timestamp).toDate()
          : null,
      progress: (data['progress'] ?? 0).toDouble(),
      currentLessonIndex: data['currentLessonIndex'] ?? 0,
      lessonProgress: Map<String, DateTime>.from(
        (data['lessonProgress'] as Map<String, dynamic>?)?.map(
          (key, value) => MapEntry(key, (value as Timestamp).toDate()),
        ) ?? {},
      ),
      isCompleted: data['isCompleted'] ?? false,
      finalScore: data['finalScore']?.toDouble(),
      certificateId: data['certificateId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'courseId': courseId,
      'studentId': studentId,
      'enrolledAt': Timestamp.fromDate(enrolledAt),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'progress': progress,
      'currentLessonIndex': currentLessonIndex,
      'lessonProgress': lessonProgress.map(
        (key, value) => MapEntry(key, Timestamp.fromDate(value)),
      ),
      'isCompleted': isCompleted,
      'finalScore': finalScore,
      'certificateId': certificateId,
    };
  }

  /// تحديث التقدم في الدورة
  CourseEnrollment updateProgress({
    required int totalLessons,
    int? newCurrentLessonIndex,
    String? completedLessonId,
  }) {
    final updatedLessonProgress = Map<String, DateTime>.from(lessonProgress);
    
    if (completedLessonId != null) {
      updatedLessonProgress[completedLessonId] = DateTime.now();
    }
    
    final completedLessons = updatedLessonProgress.length;
    final newProgress = (completedLessons / totalLessons) * 100;
    final isNowCompleted = newProgress >= 100;
    
    return CourseEnrollment(
      id: id,
      courseId: courseId,
      studentId: studentId,
      enrolledAt: enrolledAt,
      completedAt: isNowCompleted && !isCompleted ? DateTime.now() : completedAt,
      progress: newProgress,
      currentLessonIndex: newCurrentLessonIndex ?? currentLessonIndex,
      lessonProgress: updatedLessonProgress,
      isCompleted: isNowCompleted,
      finalScore: finalScore,
      certificateId: certificateId,
    );
  }
}

