/// main.dart
/// Entry point for MindDesk AI — an AI-powered SaaS productivity app
/// built with Flutter + Firebase for a final-year university project.
///
/// Architecture Overview:
/// ─────────────────────
/// This app uses a feature-based, clean architecture:
///
///   lib/
///   ├── core/          — App-wide theme, constants, utilities
///   ├── models/        — Data models (User, Task, Note, Flashcard, Chat)
///   ├── services/      — Firebase & AI API abstraction layer
///   ├── providers/     — State management using Provider
///   └── features/      — UI screens organized by feature
///
/// State Management: Provider (ChangeNotifier)
/// Backend:          Firebase (Auth + Firestore + Storage)
/// AI:               Groq API (Llama 3.1)

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:provider/provider.dart';
import 'package:flutter/foundation.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';
import 'providers/note_provider.dart';
import 'providers/flashcard_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/library_provider.dart';
import 'providers/learning_tracker_provider.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/main_screen.dart';
import 'features/onboarding/onboarding_screen.dart';
import 'features/library/pdf_viewer_screen.dart';
import 'features/dashboard/learning_tracker_screen.dart';

// ─── App Entry Point ─────────────────────────────────────────────────────
void main() async {
  // Ensure Flutter binding is initialized before any async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase — must be called before using any Firebase service.
  await Firebase.initializeApp();

  // Initialize App Check after Firebase is initialized
  await FirebaseAppCheck.instance.activate(
    androidProvider: kDebugMode ? AndroidProvider.debug : AndroidProvider.playIntegrity,
    appleProvider: AppleProvider.deviceCheck,
  );

  runApp(const MindDeskApp());
}

// ─── Root Application Widget ──────────────────────────────────────────────
class MindDeskApp extends StatelessWidget {
  const MindDeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => TaskProvider()),
        ChangeNotifierProvider(create: (_) => NoteProvider()),
        ChangeNotifierProvider(create: (_) => FlashcardProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => LibraryProvider()),
        ChangeNotifierProvider(create: (_) => LearningTrackerProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        initialRoute: AppConstants.routeSplash,
        routes: {
          AppConstants.routeSplash: (_) => const SplashScreen(),
          AppConstants.routeOnboarding: (_) => const OnboardingScreen(),
          AppConstants.routeLogin: (_) => const LoginScreen(),
          AppConstants.routeForgotPassword: (_) => const ForgotPasswordScreen(),
          AppConstants.routeMain: (_) => const MainScreen(),
          AppConstants.routePdfViewer: (_) => const PdfViewerScreen(),
          AppConstants.routeLearningTracker: (_) => const LearningTrackerScreen(),
        },
      ),
    );
  }
}
