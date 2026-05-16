// import 'package:fertinova/AI/widgets/analysis_store.dart'; // File deleted
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart'; // سطر مهم جداً للـ Theme
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
//import 'Register/onboarding_screen.dart';
//import 'Register/login_screen.dart';
import 'package:fertinova/Jason/log-in.dart';
import 'package:fertinova/Jason/engineer/Pages/navigation_bar_E.dart';
import 'core/di/service_locator.dart' as di;
import 'core/services/alert_notification_service.dart';
import 'core/services/firebase_messaging_service.dart';
import 'home_screns/dashboard_screen.dart';
import 'package:fertinova/Jason/Others/theme_provider.dart';
import 'package:fertinova/Jason/Others/SplashScreen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  //await di.init();
  try {
    // Load environment variables first
    await dotenv.load(fileName: ".env");
    print('✅ Environment variables loaded');
    print('📡 Python API URL: ${dotenv.env['PYTHON_API_URL']}');

    // Initialize Supabase
    await Supabase.initialize(
      url:
          dotenv.env['SUPABASE_URL'] ??
          'https://nswanmpgssxxwmtghrws.supabase.co',
      anonKey:
          dotenv.env['SUPABASE_ANON_KEY'] ??
          'sb_publishable_FDZB6IwT10PNzGffQMBgSQ_KS-sTG33',
    );
    print('✅ Supabase initialized');

    // Initialize Firebase
    try {
      await Firebase.initializeApp();
      print('✅ Firebase initialized');

      // Get FCM Token directly
      String? token = await FirebaseMessaging.instance.getToken();
      print('<<<< YOUR_FCM_TOKEN: $token >>>>');
    } catch (e) {
      print('⚠️ Firebase initialization failed: $e');
      print('⚠️ Firebase may not be supported on this platform');
    }

    // Initialize dependency injection
    await di.init();
    print('✅ Dependency injection initialized');

    // Initialize alert service
    await AlertNotificationService().initialize();
    print('✅ Alert notification service initialized');

    // Initialize Firebase Messaging Service
    try {
      await FirebaseMessagingService().initialize();
      print('✅ Firebase Messaging Service initialized');
    } catch (e) {
      print('⚠️ Firebase Messaging Service failed: $e');
    }

    // Load analysis store
    // await AnalysisStore.instance.load(); // File deleted
    print('⚠️ Analysis store skipped (file deleted)');

    print('🚀 All services initialized successfully');
  } catch (e, stackTrace) {
    print('❌ Initialization failed: $e');
    print('📍 Stack trace: $stackTrace');

    // Show error in debug mode
    if (isDebugMode) {
      runApp(ErrorApp(error: e.toString()));
      return;
    }
  }

  // تغليف التطبيق بالـ Provider لدعم تغيير الثيم
  runApp(
    ChangeNotifierProvider(
      create: (_) => ThemeProvider(),
      child: const MyApp(),
    ),
  );
}

bool isDebugMode = true; // In production, use kDebugMode

class ErrorApp extends StatelessWidget {
  final String error;
  const ErrorApp({super.key, required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: Colors.red[50],
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 64),
                const SizedBox(height: 20),
                const Text(
                  'Initialization Error',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Failed to initialize app services:',
                  style: TextStyle(fontSize: 16, color: Colors.red[700]),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.red[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    error,
                    style: const TextStyle(
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Please check:\n• FastAPI server is running\n• Network connection\n• Environment variables',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Color(0xFFE53E3E)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // تم وضع كود الـ Provider هنا في مكانه الصحيح
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Ferti Nova',
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,

      // كود الـ Theme الخاص بك
      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: const Color(0xFFDAEAE3),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFDAEAE3),
          elevation: 0,
          iconTheme: IconThemeData(color: Color(0xFF35424A)),
          centerTitle: true,
        ),
        primaryColor: const Color(0xFF85B085),
        hintColor: const Color(0xFF35424A),
        fontFamily: 'NotoSans',
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121816),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF121816),
          elevation: 0,
          iconTheme: IconThemeData(color: Colors.white),
          centerTitle: true,
        ),
        cardColor: const Color(0xFF1E2623),
        primaryColor: const Color(0xFF4A6D61),
        fontFamily: 'NotoSans',
      ),

      // TODO: Bypass login for testing - comment out to restore normal flow
      // Restore normal flow by: home: MySplashScreen(),
      home: const MySplashScreen(),
      // routes: {
      //   '/login': (context) => Sign_in(),
      //   '/dashboard': (context) => const DashboardScreen(),
      //   '/engineer_portal': (context) => const Navigation_Bar_E(),
      // },
    );
  }
}
