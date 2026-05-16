/* import 'package:flutter/material.dart';
import '../colors.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF4CAF50),
              Color(0xFFC8E6C9),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),

        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Icon(Icons.eco, size: 100, color: Colors.white),

              SizedBox(height: 20),

              Text(
                "FertiNova",
                style: TextStyle(
                  fontSize: 30,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
*/

/*import 'dart:async';
//import 'package:fertinova/Others/OnboardingScreen.dart';
//import 'package:fertinova/main.dart';
import 'package:fertinova/Jason/Others/OnboardingScreen.dart';
//import 'package:fertinova/sign_up_page.dart';
import 'package:flutter/material.dart';

class MySplashScreen extends StatefulWidget {
  @override
  _MySplashScreenState createState() => _MySplashScreenState();
}

class _MySplashScreenState extends State<MySplashScreen> {
  double _opacity = 0;
  double _scale = 0.5;

  @override
  void initState() {
    super.initState();

    Timer(Duration(milliseconds: 200), () {
      setState(() {
        _opacity = 1;
        _scale = 1.1;
      });
    });

    Timer(Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => OnboardingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: const Color.fromARGB(255, 218, 234, 227),
      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),
          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFC8E6C9), Color(0xFFC8E6C9)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),

            child: Center(
              child: AnimatedOpacity(
                duration: const Duration(seconds: 2),
                opacity: _opacity,
                child: AnimatedScale(
                  scale: _scale,
                  duration: const Duration(seconds: 2),
                  curve: Curves.easeInOut,
                  child: Image.asset("images/fertinova4.png", width: 220),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}*/

import 'package:fertinova/Jason/Others/OnboardingScreen.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class MySplashScreen extends StatefulWidget {
  const MySplashScreen({super.key});

  @override
  State<MySplashScreen> createState() => _MySplashScreenState();
}

class _MySplashScreenState extends State<MySplashScreen> {
  @override
  void initState() {
    super.initState();
    // ننتظر 3 ثواني وبعدين نفتح الـ Home
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const OnboardingScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //backgroundColor: Colors.white, // خليه نفس لون خلفية اللوجو
      body: Stack(
        children: [
          Container(color: Theme.of(context).scaffoldBackgroundColor),
          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // عرض الأنيميشن بتاع FertiNova
                Lottie.asset(
                  'images/jason-file-for-flutter.json',
                  width: 250,
                  height: 250,
                  fit: BoxFit.contain,
                  repeat: true, // لو عاوزه يكرر الحركة
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
