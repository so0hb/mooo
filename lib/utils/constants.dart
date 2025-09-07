/*
 * ملف constants.dart - يحتوي على جميع الثوابت المستخدمة في التطبيق
 * 
 * هذا الملف يحتوي على:
 * 1. ثوابت التطبيق العامة
 * 2. أحجام الخطوط والمسافات
 * 3. مدة الرسوم المتحركة
 * 4. روابط API والخدمات
 * 5. رسائل الخطأ والنجاح
 */

/*
 * كلاس AppConstants - يحتوي على جميع الثوابت العامة للتطبيق
 */
class AppConstants {
  /// الحد الأقصى لعدد الدورات التي يمكن تحميلها دفعة واحدة
  static const int maxCoursesLoad = 50;

  /// الحد الأقصى لعدد مقدمي الخدمات الذين يمكن تحميلهم دفعة واحدة
  static const int maxProvidersLoad = 50;
  // منع إنشاء كائن من هذا الكلاس
  AppConstants._();

  // ===== معلومات التطبيق =====

  /// اسم التطبيق
  static const String appName = 'التطبيق المتكامل';

  /// إصدار التطبيق
  static const String appVersion = '1.0.0';

  /// وصف التطبيق
  static const String appDescription =
      'تطبيق شامل للتعليم وحجز المواعيد وإدارة المهام';

  // ===== أحجام الخطوط =====

  /// حجم الخط الصغير جداً
  static const double fontSizeXSmall = 10.0;

  /// حجم الخط الصغير
  static const double fontSizeSmall = 12.0;

  /// حجم الخط المتوسط
  static const double fontSizeMedium = 14.0;

  /// حجم الخط الكبير
  static const double fontSizeLarge = 16.0;

  /// حجم الخط الكبير جداً
  static const double fontSizeXLarge = 18.0;

  /// حجم خط العناوين الصغيرة
  static const double fontSizeHeadingSmall = 20.0;

  /// حجم خط العناوين المتوسطة
  static const double fontSizeHeadingMedium = 24.0;

  /// حجم خط العناوين الكبيرة
  static const double fontSizeHeadingLarge = 28.0;

  /// حجم خط العناوين الكبيرة جداً
  static const double fontSizeHeadingXLarge = 32.0;

  // ===== المسافات والهوامش =====

  /// مسافة صغيرة جداً
  static const double spacingXSmall = 4.0;

  /// مسافة صغيرة
  static const double spacingSmall = 8.0;

  /// مسافة متوسطة
  static const double spacingMedium = 16.0;

  /// مسافة كبيرة
  static const double spacingLarge = 24.0;

  /// مسافة كبيرة جداً
  static const double spacingXLarge = 32.0;

  /// مسافة كبيرة جداً جداً
  static const double spacingXXLarge = 48.0;

  // ===== أحجام الأيقونات =====

  /// حجم الأيقونة الصغيرة
  static const double iconSizeSmall = 16.0;

  /// حجم الأيقونة المتوسطة
  static const double iconSizeMedium = 24.0;

  /// حجم الأيقونة الكبيرة
  static const double iconSizeLarge = 32.0;

  /// حجم الأيقونة الكبيرة جداً
  static const double iconSizeXLarge = 48.0;

  // ===== نصف أقطار الحواف =====

  /// نصف قطر صغير
  static const double radiusSmall = 4.0;

  /// نصف قطر متوسط
  static const double radiusMedium = 8.0;

  /// نصف قطر كبير
  static const double radiusLarge = 12.0;

  /// نصف قطر كبير جداً
  static const double radiusXLarge = 16.0;

  /// نصف قطر دائري كامل
  static const double radiusCircular = 50.0;

  // ===== الارتفاعات والظلال =====

  /// ارتفاع منخفض
  static const double elevationLow = 2.0;

  /// ارتفاع متوسط
  static const double elevationMedium = 4.0;

  /// ارتفاع عالي
  static const double elevationHigh = 8.0;

  /// ارتفاع عالي جداً
  static const double elevationXHigh = 16.0;

  // ===== مدة الرسوم المتحركة =====

  /// مدة قصيرة جداً
  static const Duration animationDurationXShort = Duration(milliseconds: 100);

  /// مدة قصيرة
  static const Duration animationDurationShort = Duration(milliseconds: 200);

  /// مدة متوسطة
  static const Duration animationDurationMedium = Duration(milliseconds: 300);

  /// مدة طويلة
  static const Duration animationDurationLong = Duration(milliseconds: 500);

  /// مدة طويلة جداً
  static const Duration animationDurationXLong = Duration(milliseconds: 800);

  // ===== أحجام الشاشات =====

  /// عرض الشاشة الصغيرة (موبايل)
  static const double screenWidthSmall = 600.0;

  /// عرض الشاشة المتوسطة (تابلت)
  static const double screenWidthMedium = 900.0;

  /// عرض الشاشة الكبيرة (سطح المكتب)
  static const double screenWidthLarge = 1200.0;

  // ===== أحجام العناصر =====

  /// ارتفاع الزر الافتراضي
  static const double buttonHeight = 48.0;

  /// ارتفاع حقل الإدخال
  static const double inputHeight = 56.0;

  /// ارتفاع شريط التطبيق
  static const double appBarHeight = 56.0;

  /// ارتفاع شريط التنقل السفلي
  static const double bottomNavHeight = 60.0;

  /// ارتفاع البطاقة الافتراضية
  static const double cardHeight = 120.0;

  // ===== حدود القيم =====

  /// الحد الأقصى لطول كلمة المرور
  static const int maxPasswordLength = 50;

  /// الحد الأدنى لطول كلمة المرور
  static const int minPasswordLength = 6;

  /// الحد الأقصى لطول اسم المستخدم
  static const int maxUsernameLength = 30;

  /// الحد الأدنى لطول اسم المستخدم
  static const int minUsernameLength = 3;

  /// الحد الأقصى لحجم الملف (بالميجابايت)
  static const int maxFileSize = 10;

  // ===== مفاتيح التخزين المحلي =====

  /// مفتاح حفظ بيانات المستخدم
  static const String userDataKey = 'user_data';

  /// مفتاح حفظ حالة تسجيل الدخول
  static const String isLoggedInKey = 'is_logged_in';

  /// مفتاح حفظ اللغة المختارة
  static const String languageKey = 'selected_language';

  /// مفتاح حفظ الثيم المختار
  static const String themeKey = 'selected_theme';

  /// مفتاح حفظ الإشعارات
  static const String notificationsKey = 'notifications_enabled';

  // ===== أنواع الملفات المدعومة =====

  /// أنواع الصور المدعومة
  static const List<String> supportedImageTypes = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'bmp',
    'webp',
  ];

  /// أنواع الفيديو المدعومة
  static const List<String> supportedVideoTypes = [
    'mp4',
    'avi',
    'mov',
    'wmv',
    'flv',
    'webm',
  ];

  /// أنواع المستندات المدعومة
  static const List<String> supportedDocumentTypes = [
    'pdf',
    'doc',
    'docx',
    'txt',
    'rtf',
  ];

  // ===== رسائل النظام =====

  /// رسالة عدم وجود اتصال بالإنترنت
  static const String noInternetMessage = 'لا يوجد اتصال بالإنترنت';

  /// رسالة خطأ عام
  static const String generalErrorMessage = 'حدث خطأ غير متوقع';

  /// رسالة تحميل البيانات
  static const String loadingMessage = 'جاري التحميل...';

  /// رسالة نجح الحفظ
  static const String saveSuccessMessage = 'تم الحفظ بنجاح';

  /// رسالة نجح الحذف
  static const String deleteSuccessMessage = 'تم الحذف بنجاح';

  /// رسالة تأكيد الحذف
  static const String deleteConfirmMessage = 'هل أنت متأكد من الحذف؟';

  // ===== أنماط التنسيق =====

  /// تنسيق التاريخ
  static const String dateFormat = 'dd/MM/yyyy';

  /// تنسيق الوقت
  static const String timeFormat = 'HH:mm';

  /// تنسيق التاريخ والوقت
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';

  // ===== حدود الصفحات =====

  /// عدد العناصر في الصفحة الواحدة
  static const int itemsPerPage = 20;

  /// عدد العناصر في الشبكة
  static const int gridItemsPerRow = 2;
}

/*
 * كلاس AppStrings - يحتوي على جميع النصوص المستخدمة في التطبيق
 */
class AppStrings {
  AppStrings._();

  // ===== نصوص عامة =====
  static const String ok = 'موافق';
  static const String cancel = 'إلغاء';
  static const String save = 'حفظ';
  static const String delete = 'حذف';
  static const String edit = 'تعديل';
  static const String add = 'إضافة';
  static const String search = 'بحث';
  static const String filter = 'تصفية';
  static const String sort = 'ترتيب';
  static const String refresh = 'تحديث';
  static const String loading = 'جاري التحميل...';
  static const String noData = 'لا توجد بيانات';
  static const String retry = 'إعادة المحاولة';
  static const String back = 'رجوع';
  static const String next = 'التالي';
  static const String previous = 'السابق';
  static const String finish = 'إنهاء';
  static const String skip = 'تخطي';
  static const String done = 'تم';
  static const String close = 'إغلاق';
  static const String open = 'فتح';
  static const String view = 'عرض';
  static const String download = 'تحميل';
  static const String upload = 'رفع';
  static const String share = 'مشاركة';
  static const String copy = 'نسخ';
  static const String paste = 'لصق';
  static const String cut = 'قص';
  static const String select = 'اختيار';
  static const String selectAll = 'اختيار الكل';
  static const String clear = 'مسح';
  static const String reset = 'إعادة تعيين';
  static const String apply = 'تطبيق';
  static const String confirm = 'تأكيد';
  static const String yes = 'نعم';
  static const String no = 'لا';

  // ===== نصوص المصادقة =====
  static const String login = 'تسجيل الدخول';
  static const String register = 'إنشاء حساب';
  static const String logout = 'تسجيل الخروج';
  static const String forgotPassword = 'نسيت كلمة المرور؟';
  static const String resetPassword = 'إعادة تعيين كلمة المرور';
  static const String changePassword = 'تغيير كلمة المرور';
  static const String email = 'البريد الإلكتروني';
  static const String password = 'كلمة المرور';
  static const String confirmPassword = 'تأكيد كلمة المرور';
  static const String fullName = 'الاسم الكامل';
  static const String phoneNumber = 'رقم الهاتف';
  static const String rememberMe = 'تذكرني';
  static const String loginWithGoogle = 'تسجيل الدخول بـ Google';
  static const String loginWithFacebook = 'تسجيل الدخول بـ Facebook';

  // ===== نصوص التنقل =====
  static const String home = 'الرئيسية';
  static const String profile = 'الملف الشخصي';
  static const String settings = 'الإعدادات';
  static const String notifications = 'الإشعارات';
  static const String help = 'المساعدة';
  static const String about = 'حول التطبيق';
  static const String contactUs = 'اتصل بنا';
  static const String privacyPolicy = 'سياسة الخصوصية';
  static const String termsOfService = 'شروط الخدمة';

  // ===== نصوص التعليم =====
  static const String education = 'التعليم';
  static const String courses = 'الدورات';
  static const String myCourses = 'دوراتي';
  static const String categories = 'الفئات';
  static const String lessons = 'الدروس';
  static const String progress = 'التقدم';
  static const String certificates = 'الشهادات';
  static const String instructor = 'المدرب';
  static const String duration = 'المدة';
  static const String level = 'المستوى';
  static const String price = 'السعر';
  static const String free = 'مجاني';
  static const String paid = 'مدفوع';
  static const String enroll = 'التسجيل';
  static const String enrolled = 'مسجل';
  static const String completed = 'مكتمل';
  static const String inProgress = 'قيد التقدم';

  // ===== نصوص المواعيد =====
  static const String appointments = 'المواعيد';
  static const String myAppointments = 'مواعيدي';
  static const String bookAppointment = 'حجز موعد';
  static const String serviceProvider = 'مقدم الخدمة';
  static const String service = 'الخدمة';
  static const String date = 'التاريخ';
  static const String time = 'الوقت';
  static const String status = 'الحالة';
  static const String pending = 'في الانتظار';
  static const String confirmed = 'مؤكد';
  static const String cancelled = 'ملغي';
  static const String reschedule = 'إعادة جدولة';
  static const String cancelAppointment = 'إلغاء الموعد';

  // ===== نصوص المهام =====
  static const String tasks = 'المهام';
  static const String myTasks = 'مهامي';
  static const String addTask = 'إضافة مهمة';
  static const String taskTitle = 'عنوان المهمة';
  static const String taskDescription = 'وصف المهمة';
  static const String dueDate = 'تاريخ الاستحقاق';
  static const String priority = 'الأولوية';
  static const String high = 'عالية';
  static const String medium = 'متوسطة';
  static const String low = 'منخفضة';
  static const String urgent = 'عاجل';
  static const String normal = 'عادي';
  static const String completedTasks = 'المهام المكتملة';
  static const String pendingTasks = 'المهام المعلقة';
  static const String overdueTasks = 'المهام المتأخرة';
}
