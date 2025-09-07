import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'providers/course_provider.dart';
import 'providers/appointment_provider.dart';
import 'providers/task_provider.dart';
import 'screens/common/splash_screen.dart';
import 'screens/shared/notifications_screen/notifications_settings_screen.dart';
import 'screens/common/settings_screen.dart';
import 'screens/auth/login_screen.dart';
import 'utils/colors.dart';
import 'utils/text_styles.dart';

// Import screens for routes
import 'screens/shared/profile_screen/profile_screen.dart';
import 'screens/task_management/task_home_screen.dart';
import 'screens/task_management/add_task_screen/add_task_screen.dart';
import 'screens/appointment_booking/appointment_list_screen/appointment_list_screen.dart';
import 'screens/appointment_booking/book_appointment_screen/book_appointment_screen.dart';
import 'screens/educational_platform/course_categories_screen/course_categories_screen.dart';
import 'screens/educational_platform/course_details_screen/course_details_screen.dart';
import 'screens/appointment_booking/service_providers_screen/service_providers_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  print('Initializing Firebase...');
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  print('Firebase initialized successfully!');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CourseProvider()),
        ChangeNotifierProvider(create: (_) => AppointmentProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: MaterialApp(
        title: 'التطبيق المتكامل',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.indigo,
          primaryColor: AppColors.primary,
          scaffoldBackgroundColor: AppColors.background,
          fontFamily: 'Cairo',
          textTheme: AppTextStyles.textTheme,
          appBarTheme: AppBarTheme(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            titleTextStyle: AppTextStyles.appBarTitle,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 4,
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.grey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),
          ),
        ),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('ar', 'SA'), Locale('en', 'US')],
        locale: const Locale('ar', 'SA'),
        home: const SplashScreen(),
        routes: {
          // Profile routes
          '/profile': (context) => const ProfileScreen(),

          // Task routes
          '/tasks': (context) => const TaskHomeScreen(),
          '/add-task': (context) => const AddTaskScreen(),

          // Appointment routes
          '/appointments': (context) => const AppointmentListScreen(),
          '/book-appointment': (context) => const BookAppointmentScreen(),
          '/reschedule-appointment': (context) => const BookAppointmentScreen(),

          // Course routes
          '/courses': (context) => const CourseCategoriesScreen(),
          // Note: CourseDetailsScreen requires a courseId parameter, so it's handled in onGenerateRoute

          // Settings routes
          '/settings': (context) => const SettingsScreen(),
          '/notifications-settings': (context) =>
              const NotificationSettingsScreen(),

          // Authentication routes
          '/login': (context) => const LoginScreen(),

          // Other routes
          '/provider-details': (context) => const ServiceProvidersScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/course-details') {
            final args = settings.arguments as Map<String, dynamic>?;
            final courseId = args?['courseId'] as String? ?? '';
            return MaterialPageRoute(
              builder: (context) => CourseDetailsScreen(courseId: courseId),
            );
          }
          return null;
        },
      ),
    );
  }
}
