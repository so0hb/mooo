/*
 * ملف lesson.dart - نموذج الدرس
 * 
 * ماذا يفعل هذا النموذج:
 * 1. يمثل بنية بيانات الدرس داخل الدورة التعليمية
 * 2. يحتوي على معلومات الفيديو والمحتوى والمرفقات
 * 3. يدعم التحويل من وإلى JSON و Map
 * 4. يحتوي على دوال مساعدة للحسابات والتحقق
 * 5. يدعم أنواع مختلفة من المحتوى (فيديو، نص، اختبار)
 */

/*
 * كلاس Lesson - نموذج الدرس
 */
class Lesson {
  /// معرف الدرس الفريد
  final String id;
  
  /// عنوان الدرس
  final String title;
  
  /// وصف الدرس
  final String description;
  
  /// نوع المحتوى (video, text, quiz, assignment)
  final String contentType;
  
  /// رابط الفيديو (للدروس المرئية)
  final String? videoUrl;
  
  /// مدة الفيديو بالثواني
  final int? videoDuration;
  
  /// جودة الفيديو المتاحة
  final List<String> videoQualities;
  
  /// المحتوى النصي (للدروس النصية)
  final String? textContent;
  
  /// رابط ملف PDF (إن وجد)
  final String? pdfUrl;
  
  /// المرفقات الإضافية
  final List<LessonAttachment> attachments;
  
  /// الأسئلة (للاختبارات)
  final List<QuizQuestion> quizQuestions;
  
  /// ترتيب الدرس في الدورة
  final int order;
  
  /// هل الدرس مجاني (معاينة)
  final bool isFree;
  
  /// هل الدرس مكتمل من قبل المستخدم
  final bool isCompleted;
  
  /// تاريخ الإنشاء
  final DateTime createdAt;
  
  /// تاريخ آخر تحديث
  final DateTime updatedAt;
  
  /// ملاحظات الدرس
  final String? notes;
  
  /// الكلمات المفتاحية
  final List<String> keywords;

  /*
   * منشئ الكلاس الرئيسي
   */
  const Lesson({
    required this.id,
    required this.title,
    required this.description,
    required this.contentType,
    this.videoUrl,
    this.videoDuration,
    this.videoQualities = const [],
    this.textContent,
    this.pdfUrl,
    this.attachments = const [],
    this.quizQuestions = const [],
    required this.order,
    this.isFree = false,
    this.isCompleted = false,
    required this.createdAt,
    required this.updatedAt,
    this.notes,
    this.keywords = const [],
  });

  /*
   * منشئ فارغ للاستخدام في الحالات الاستثنائية
   */
  factory Lesson.empty() {
    return Lesson(
      id: '',
      title: '',
      description: '',
      contentType: 'video',
      order: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }

  /*
   * منشئ من Map
   */
  factory Lesson.fromMap(Map<String, dynamic> map) {
    return Lesson(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      contentType: map['contentType'] ?? 'video',
      videoUrl: map['videoUrl'],
      videoDuration: map['videoDuration'],
      videoQualities: List<String>.from(map['videoQualities'] ?? []),
      textContent: map['textContent'],
      pdfUrl: map['pdfUrl'],
      attachments: (map['attachments'] as List<dynamic>?)
          ?.map((attachmentData) => LessonAttachment.fromMap(attachmentData))
          .toList() ?? [],
      quizQuestions: (map['quizQuestions'] as List<dynamic>?)
          ?.map((questionData) => QuizQuestion.fromMap(questionData))
          .toList() ?? [],
      order: map['order'] ?? 0,
      isFree: map['isFree'] ?? false,
      isCompleted: map['isCompleted'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
      notes: map['notes'],
      keywords: List<String>.from(map['keywords'] ?? []),
    );
  }

  /*
   * تحويل إلى Map
   */
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'contentType': contentType,
      'videoUrl': videoUrl,
      'videoDuration': videoDuration,
      'videoQualities': videoQualities,
      'textContent': textContent,
      'pdfUrl': pdfUrl,
      'attachments': attachments.map((attachment) => attachment.toMap()).toList(),
      'quizQuestions': quizQuestions.map((question) => question.toMap()).toList(),
      'order': order,
      'isFree': isFree,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'notes': notes,
      'keywords': keywords,
    };
  }

  /*
   * نسخ الكائن مع تعديلات
   */
  Lesson copyWith({
    String? id,
    String? title,
    String? description,
    String? contentType,
    String? videoUrl,
    int? videoDuration,
    List<String>? videoQualities,
    String? textContent,
    String? pdfUrl,
    List<LessonAttachment>? attachments,
    List<QuizQuestion>? quizQuestions,
    int? order,
    bool? isFree,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    List<String>? keywords,
  }) {
    return Lesson(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      contentType: contentType ?? this.contentType,
      videoUrl: videoUrl ?? this.videoUrl,
      videoDuration: videoDuration ?? this.videoDuration,
      videoQualities: videoQualities ?? this.videoQualities,
      textContent: textContent ?? this.textContent,
      pdfUrl: pdfUrl ?? this.pdfUrl,
      attachments: attachments ?? this.attachments,
      quizQuestions: quizQuestions ?? this.quizQuestions,
      order: order ?? this.order,
      isFree: isFree ?? this.isFree,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      keywords: keywords ?? this.keywords,
    );
  }

  // ===== الدوال المساعدة =====

  /*
   * التحقق من كون الدرس فيديو
   */
  bool get isVideo => contentType == 'video';

  /*
   * التحقق من كون الدرس نص
   */
  bool get isText => contentType == 'text';

  /*
   * التحقق من كون الدرس اختبار
   */
  bool get isQuiz => contentType == 'quiz';

  /*
   * التحقق من كون الدرس مهمة
   */
  bool get isAssignment => contentType == 'assignment';

  /*
   * الحصول على مدة الدرس المنسقة
   */
  String get formattedDuration {
    if (videoDuration == null) return '';
    
    final duration = videoDuration!;
    final hours = duration ~/ 3600;
    final minutes = (duration % 3600) ~/ 60;
    final seconds = duration % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
  }

  /*
   * الحصول على أيقونة نوع المحتوى
   */
  String get contentTypeIcon {
    switch (contentType) {
      case 'video':
        return '🎥';
      case 'text':
        return '📄';
      case 'quiz':
        return '❓';
      case 'assignment':
        return '📝';
      default:
        return '📚';
    }
  }

  /*
   * التحقق من المساواة
   */
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Lesson && other.id == id;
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
    return 'Lesson(id: $id, title: $title, contentType: $contentType, order: $order)';
  }
}

/*
 * كلاس LessonAttachment - مرفق الدرس
 */
class LessonAttachment {
  /// معرف المرفق
  final String id;
  
  /// اسم الملف
  final String fileName;
  
  /// رابط الملف
  final String fileUrl;
  
  /// نوع الملف
  final String fileType;
  
  /// حجم الملف بالبايت
  final int fileSize;
  
  /// وصف المرفق
  final String? description;

  const LessonAttachment({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    this.description,
  });

  factory LessonAttachment.fromMap(Map<String, dynamic> map) {
    return LessonAttachment(
      id: map['id'] ?? '',
      fileName: map['fileName'] ?? '',
      fileUrl: map['fileUrl'] ?? '',
      fileType: map['fileType'] ?? '',
      fileSize: map['fileSize'] ?? 0,
      description: map['description'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fileName': fileName,
      'fileUrl': fileUrl,
      'fileType': fileType,
      'fileSize': fileSize,
      'description': description,
    };
  }

  /*
   * الحصول على حجم الملف المنسق
   */
  String get formattedFileSize {
    if (fileSize < 1024) {
      return '$fileSize بايت';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} كيلوبايت';
    } else if (fileSize < 1024 * 1024 * 1024) {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} ميجابايت';
    } else {
      return '${(fileSize / (1024 * 1024 * 1024)).toStringAsFixed(1)} جيجابايت';
    }
  }
}

/*
 * كلاس QuizQuestion - سؤال الاختبار
 */
class QuizQuestion {
  /// معرف السؤال
  final String id;
  
  /// نص السؤال
  final String question;
  
  /// نوع السؤال (multiple_choice, true_false, text)
  final String type;
  
  /// الخيارات (للأسئلة متعددة الخيارات)
  final List<String> options;
  
  /// الإجابة الصحيحة
  final String correctAnswer;
  
  /// شرح الإجابة
  final String? explanation;
  
  /// النقاط المخصصة للسؤال
  final int points;

  const QuizQuestion({
    required this.id,
    required this.question,
    required this.type,
    this.options = const [],
    required this.correctAnswer,
    this.explanation,
    this.points = 1,
  });

  factory QuizQuestion.fromMap(Map<String, dynamic> map) {
    return QuizQuestion(
      id: map['id'] ?? '',
      question: map['question'] ?? '',
      type: map['type'] ?? 'multiple_choice',
      options: List<String>.from(map['options'] ?? []),
      correctAnswer: map['correctAnswer'] ?? '',
      explanation: map['explanation'],
      points: map['points'] ?? 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'type': type,
      'options': options,
      'correctAnswer': correctAnswer,
      'explanation': explanation,
      'points': points,
    };
  }

  /*
   * التحقق من كون السؤال متعدد الخيارات
   */
  bool get isMultipleChoice => type == 'multiple_choice';

  /*
   * التحقق من كون السؤال صح أم خطأ
   */
  bool get isTrueFalse => type == 'true_false';

  /*
   * التحقق من كون السؤال نصي
   */
  bool get isText => type == 'text';
}

