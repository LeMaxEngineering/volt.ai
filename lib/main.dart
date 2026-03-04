import 'dart:developer' as dev;
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/app_theme.dart';
import 'providers/settings_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/project_provider.dart';
import 'screens/splash_screen.dart';
import 'utils/nec_calculator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  bool firebaseInitialized = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseInitialized = true;

    // Set Firebase Auth persistence to LOCAL for mobile
    if (!kIsWeb) {
      await FirebaseAuth.instance.setPersistence(Persistence.LOCAL);
    }
  } catch (e, stack) {
    debugPrint('Firebase initialization error: $e');
    debugPrint('$stack');
    // We continue so the app still launches and can show error UI
  }

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0D1B2A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Load NEC tables with error handling
  try {
    await NECCalculator.loadTables();
  } catch (e, stack) {
    dev.log(
      'ERROR loading NEC tables',
      error: e,
      stackTrace: stack,
      name: 'NECCalculator',
    );
    // Continue anyway - app will use fallback embedded data
  }

  // Catch any Flutter errors and send to Crashlytics
  FlutterError.onError = (FlutterErrorDetails details) {
    if (firebaseInitialized) {
      FirebaseCrashlytics.instance.recordFlutterFatalError(details);
    }
    if (kDebugMode) {
      FlutterError.presentError(details);
      dev.log(
        'FLUTTER ERROR',
        error: details.exception,
        stackTrace: details.stack,
        name: 'FlutterError',
      );
    }
  };

  // Catch async errors
  PlatformDispatcher.instance.onError = (error, stack) {
    if (firebaseInitialized) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
    }
    if (kDebugMode) {
      dev.log(
        'ASYNC ERROR',
        error: error,
        stackTrace: stack,
        name: 'AsyncError',
      );
    }
    return true;
  };

  runApp(const VoltAIApp());
}

class VoltAIApp extends StatelessWidget {
  const VoltAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProxyProvider<AuthProvider, ProjectProvider>(
          create: (_) => ProjectProvider(),
          update: (_, auth, projectProvider) {
            projectProvider ??= ProjectProvider();
            projectProvider.updateUser(auth.user);
            return projectProvider;
          },
        ),
      ],
      child: MaterialApp(
        title: 'VOLT.AI',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
