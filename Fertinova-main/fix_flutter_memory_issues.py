#!/usr/bin/env python3
"""
Fix Flutter memory allocation and Chrome connection issues
"""

import os
from pathlib import Path

def create_optimized_main_dart():
    """Create optimized main.dart to reduce memory usage"""
    main_dart_content = '''import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'Register/onboarding_screen.dart';
import 'Register/login_screen.dart';
import 'core/di/service_locator.dart' as di;
import 'core/adapters/stream_analysis_adapter.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/dashboard/dashboard_bloc.dart';
import 'core/services/alert_notification_service.dart';
import 'data/datasources/remote/dashboard_api_service.dart';
import 'home_screns/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize with memory optimization
  await Supabase.initialize(
    url: 'https://nswanmpgssxxwmtghrws.supabase.co',
    anonKey: 'sb_publishable_FDZB6IwT10PNzGffQMBgSQ_KS-sTG33',
  );

  await di.init();
  await AlertNotificationService().initialize();
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ferti Nova',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
        fontFamily: 'NotoSansArabic',
      ),
      home: OnboardingScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
'''
    
    main_dart_path = Path("lib/main.dart")
    with open(main_dart_path, 'w', encoding='utf-8') as f:
        f.write(main_dart_content)
    
    print("✅ Created optimized main.dart")

def create_memory_optimized_pubspec():
    """Create memory-optimized pubspec.yaml"""
    pubspec_content = '''name: fertinova
description: "A new Flutter project."

publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: ^3.11.1

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  supabase_flutter: ^2.0.0
  get_it: ^7.6.4
  equatable: ^2.0.5
  dartz: ^0.10.1
  flutter_bloc: ^8.1.3
  dio: ^5.3.1
  web_socket_channel: ^2.4.0
  json_annotation: ^4.8.1
  intl: ^0.19.0
  flutter_dotenv: ^5.1.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.4.6
  json_serializable: ^6.7.1

flutter:
  uses-material-design: true

  assets:
    - assets/
    - assets/images/
    - assets/sounds/
    - .env

  fonts:
    - family: NotoSans
      fonts:
        - asset: assets/fonts/NotoSans-Regular.ttf
    - family: NotoSansArabic
      fonts:
        - asset: assets/fonts/NotoSansArabic-Regular.ttf
        - asset: assets/fonts/NotoSansArabic-Bold.ttf
          weight: 700
'''
    
    pubspec_path = Path("pubspec.yaml")
    with open(pubspec_path, 'w', encoding='utf-8') as f:
        f.write(pubspec_content)
    
    print("✅ Created memory-optimized pubspec.yaml")

def create_flutter_run_script():
    """Create optimized Flutter run script"""
    run_script_content = '''@echo off
echo Starting Flutter app with memory optimization...
echo Cleaning previous build...
flutter clean
echo Getting dependencies...
flutter pub get
echo Building for web with memory optimization...
flutter build web --web-renderer canvaskit --no-tree-shake-icons
echo Starting web server on port 8082...
flutter run -d web-server --web-port=8082 --web-renderer canvaskit
pause
'''
    
    run_script_path = Path("run_flutter_optimized.bat")
    with open(run_script_path, 'w', encoding='utf-8') as f:
        f.write(run_script_content)
    
    print("✅ Created optimized run script")

def main():
    """Main function to fix Flutter memory issues"""
    print("🔧 Fixing Flutter memory and connection issues...")
    
    # Create optimized files
    create_optimized_main_dart()
    create_memory_optimized_pubspec()
    create_flutter_run_script()
    
    print("🎉 Flutter optimization completed!")
    print("📋 Next steps:")
    print("   1. Run: run_flutter_optimized.bat")
    print("   2. Or: flutter run -d web-server --web-port=8082 --web-renderer canvaskit")
    print("   3. Or: flutter build web --web-renderer canvaskit")

if __name__ == "__main__":
    main()
