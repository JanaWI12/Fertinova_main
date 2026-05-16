import 'dart:async';
import 'package:fertinova/AI_SYS/front_ai/ReportsArchiveScreen.dart';
import 'package:fertinova/AI_SYS/front_ai/WorkerTerminalScreen.dart';
import 'package:fertinova/Jason/Worker/Pages/Training.dart/Training_page.dart';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:fertinova/Jason/log-in.dart';


import 'package:flutter_tts/flutter_tts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:audioplayers/audioplayers.dart';

class Home_Page extends StatefulWidget {
  final Map<String, dynamic>? worker;

  const Home_Page({super.key, this.worker});

  @override
  State<Home_Page> createState() => _Home_PageState();
}

class _Home_PageState extends State<Home_Page> {
  final supabase = Supabase.instance.client;
  RealtimeChannel? _processChannel;
  Map<String, dynamic>? worker;
  bool isLoading = true;
  double? riskScore;
  String? riskStatus;
  String? riskColor;
  Color? _cachedRiskColor; // Cache parsed color
  Timer? _refreshTimer;
  final FlutterTts _flutterTts = FlutterTts();
  final AudioPlayer _audioPlayer = AudioPlayer();
  double _lastAnnouncedScore = 0.0;
  StreamSubscription? _riskSubscription;

  @override
  void initState() {
    super.initState();
    _initTts();
    _subscribeToRiskAlerts();
  }

  Future<void> _initTts() async {
    debugPrint("Initializing TTS...");
    try {
      bool isLanguageAvailable = await _flutterTts.isLanguageAvailable("ar");
      debugPrint("Arabic Language Available: $isLanguageAvailable");
      
      if (!isLanguageAvailable) {
         debugPrint("WARNING: Arabic language not found on this device. TTS may not work.");
      }

      await _flutterTts.setLanguage("ar");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.4); // Slower for better clarity
      await _flutterTts.setVolume(1.0);
      
      // Attempt to set a more natural Arabic voice if available
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _flutterTts.setEngine("com.google.android.tts");
        // Optional: Check available voices
        List<dynamic> voices = await _flutterTts.getVoices;
        debugPrint("Available voices count: ${voices.length}");
      }
      
      debugPrint("TTS Initialization complete");
    } catch (e) {
      debugPrint("TTS Init Error: $e");
    }
  }

  void _subscribeToRiskAlerts() {
    _riskSubscription = supabase
        .from('risk_analysis')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(1)
        .listen((data) {
      if (data.isNotEmpty) {
        final record = data.first;
        final score = (record['progress_percentage'] as num?)?.toDouble() ?? 
                      (record['risk_score'] as num?)?.toDouble() ?? 0.0;
        
        // Trigger alert if it's a new or updated record
        if (record['id'] != _lastAlertId) {
          _triggerEmergencyAlert(record);
          _lastAlertId = record['id'];
          debugPrint("🔔 New risk record detected: ID ${record['id']}, Score: $score");
        }
      }
    });
  }

  dynamic _lastAlertId;

  Future<void> _triggerEmergencyAlert(Map<String, dynamic> record) async {
    debugPrint("🚨 [WORKER ALERT] Processing update for record: ${record['id']}");
    try {
      final score = (record['progress_percentage'] as num?)?.toDouble() ?? 
                    (record['risk_score'] as num?)?.toDouble() ?? 0.0;
      final location = record['location_ar'] ?? record['location'] ?? "منطقة العمل";
      
      List<String> problems = [];
      if (record['problems_ar'] is List) {
        problems = List<String>.from(record['problems_ar']);
      } else if (record['problems_ar'] is String && record['problems_ar'].isNotEmpty) {
        problems = [record['problems_ar']];
      }

      List<String> solutions = [];
      if (record['recommendations_ar'] is List) {
        solutions = List<String>.from(record['recommendations_ar']);
      } else if (record['recommendations_ar'] is String && record['recommendations_ar'].isNotEmpty) {
        solutions = [record['recommendations_ar']];
      }

      String warningText = "";

      if (score < 30 && problems.isEmpty) {
        // Safe case
        warningText = "تنبيه للعاملين! تم الانتهاء من التحليل. حالة $location آمنة تماماً. جميع الأنظمة مؤمنة.";
        debugPrint("🗣️ Worker Voice (Safe): $warningText");
        await _flutterTts.speak(warningText);
      } else {
        // Danger case
        debugPrint("📢 Playing siren: sounds/dangerous.mp3");
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource('sounds/dangerous.mp3'));
        
        warningText = "انتباه! تحذير من مستوى خطر مرتفع في $location. ";
        
        if (problems.isNotEmpty) {
          warningText += "المخاطر المكتشفة والإجراءات المطلوبة هي كالتالي: ";
          for (int i = 0; i < problems.length; i++) {
            String p = problems[i];
            String s = i < solutions.length ? solutions[i] : "اتباع بروتوكولات السلامة العامة";
            warningText += "المشكلة رقم ${i + 1} هي $p ، والحل هو $s. ";
          }
        } else {
          warningText += "يرجى إخلاء المنطقة أو اتباع بروتوكولات السلامة فوراً. ";
        }

        await Future.delayed(const Duration(seconds: 2));
        debugPrint("🗣️ Worker Voice (Danger Interleaved): $warningText");
        await _flutterTts.speak(warningText);
      }
    } catch (e) {
      debugPrint("❌ [WORKER ALERT ERROR] $e");
    }
  }

  @override
  void dispose() {
    _riskSubscription?.cancel();
    _audioPlayer.dispose();
    _flutterTts.stop();
    super.dispose();
  }



  Color _parseColor(String? hexColor) {
    if (hexColor == null) return const Color(0xFF00FF88);
    try {
      final colorString = hexColor.startsWith('#') ? hexColor.substring(1) : hexColor;
      return Color(int.parse('0xFF$colorString'));
    } catch (e) {
      return const Color(0xFF00FF88);
    }
  }

  Widget _buildNeonRiskCircle() {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    return StreamBuilder(
      stream: supabase
          .from('risk_analysis')
          .stream(primaryKey: ['id'])
          .order('created_at', ascending: false)
          .limit(1),
      builder: (context, snapshot) {
        double progressPercentage = 0.0;
        String status = 'SAFE';
        Color color = const Color(0xFF00E5C0); // Green default
        Map<String, dynamic>? currentRecord;

        if (snapshot.hasData && snapshot.data != null) {
          final data = snapshot.data as List;
          if (data.isNotEmpty) {
            currentRecord = data.first as Map<String, dynamic>;
            progressPercentage = (currentRecord['progress_percentage'] as num?)?.toDouble() ?? 
                                 (currentRecord['risk_score'] as num?)?.toDouble() ?? 0.0;
            
            if (progressPercentage >= 70) {
              status = 'DANGEROUS';
              color = const Color(0xFFFF3D55); // Red
            } else if (progressPercentage >= 40) {
              status = 'MODERATE';
              color = const Color(0xFFFF7040); // Orange
            } else if (progressPercentage >= 20) {
              status = 'WARNING';
              color = const Color(0xFFFFCC00); // Yellow
            } else {
              status = 'SAFE';
              color = const Color(0xFF00E5C0); // Green
            }
          }
        }

        return Container(
          width: 180,
          height: 180,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withOpacity(0.3),
                color.withOpacity(0.1),
                Colors.transparent,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 30,
              ),
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 60,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Progress Circle
              SizedBox(
                width: 180,
                height: 180,
                child: CircularProgressIndicator(
                  value: progressPercentage / 100,
                  strokeWidth: 8,
                  backgroundColor: (isDark ? Colors.black : Colors.white).withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ),
              // Inner Circle with Content
              GestureDetector(
                onLongPress: () {
                  if (currentRecord != null) {
                    _triggerEmergencyAlert(currentRecord);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Status Report: $status | تقرير الحالة: ${_getStatusAr(status)}'),
                        backgroundColor: color.withOpacity(0.9),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Waiting for system data... | جاري انتظار بيانات النظام')),
                    );
                  }
                },
                child: Container(
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isDark ? Colors.black.withOpacity(0.3) : Colors.white.withOpacity(0.9),
                    border: Border.all(
                      color: color,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${progressPercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: color,
                          shadows: [
                            Shadow(
                              color: color.withOpacity(0.8),
                              blurRadius: 15,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        status,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : const Color(0xFF35424A),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(top: 4),
                        child: Text(
                          'LONG PRESS FOR VOICE', 
                          style: TextStyle(fontSize: 8, color: Colors.white54, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> logout() async {
    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => Sign_in()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // تعريف حالة المود لضبط الشفافية
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      // جعل الخلفية تقرأ من الثيم مباشرة
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    
      body: Stack(
        children: [
          // خلفية الحاوية الأساسية تتبع الثيم
          Container(color: Theme.of(context).scaffoldBackgroundColor),

          Positioned(
            top: -40,
            right: -50,
            child: Opacity(
              opacity: isDark
                  ? 0.15
                  : 0.25, // تقليل الشفافية في الدارك مود لراحة العين
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

          Positioned(
            bottom: -100,
            left: -20,
            child: Opacity(
              opacity: isDark ? 0.1 : 0.2,
              child: Image.asset("images/plant.png", width: 200),
            ),
          ),

         
          SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
               
                  // حط الكود ده جوه الـ Column الأساسي بتاع صفحك
                  const SizedBox(height: 30),
                  
                  // Neon Risk Circle
                  _buildNeonRiskCircle(),
                  
                  const SizedBox(height: 30),

                  GridView.count(
                    shrinkWrap:
                        true, // عشان ياخد مساحة على قد العناصر بس وميعملش Error جوه الـ Column
                    physics:
                        const NeverScrollableScrollPhysics(), // بنوقف السكرول بتاعه عشان نستخدم سكرول الصفحة الأساسية
                    crossAxisCount:
                        2, // عدد الأزرار في الصف الواحد (2 زي الصورة)
                    crossAxisSpacing: 12, // المسافة الأفقية بين الأزرار
                    mainAxisSpacing: 12, // المسافة الرأسية بين الصفوف
                    childAspectRatio:
                        0.9, // زيادة النسبة قليلاً لتوفير مساحة رأسية أكبر ومنع الـ Overflow
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // مساحة من جوانب الشاشة
                    children: [
                      // 1
                      buildDashboardCard(
                        context: context,
                        title: "Training",
                        subtitle: "",
                        icon: Icons.school,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => TrainingPage()),
                        ),
                      ),
                      // 2
                      buildDashboardCard(
                        context: context,
                        title: "Terminal",
                        subtitle: "",
                        icon: Icons.settings_input_component,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => WorkerTerminalScreen(),
                          ),
                        ),
                      ),
                      // 3
                      buildDashboardCard(
                        context: context,
                        title: "Photo Analysis",
                        subtitle: "",
                        icon: Icons.photo_camera_back,
                        onTap: () {
                          /* صفحة المهام */
                        },
                      ),
                   
                      buildDashboardCard(
                        context: context,
                        title: "Report",
                        subtitle: "",
                        icon: Icons.assignment,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ReportsArchiveScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),

                  
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ميثود بتصمم الكارت الموحد عشان متكررش الكود
  Widget buildDashboardCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon, // استخدمت IconData أسهل من الصور حالياً
    required VoidCallback onTap,
  }) {
    // تحديد حالة الدارك مود داخل الميثود
    final bool isDark = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          // الكارت يقلب رمادي غامق في الدارك وأبيض في اللايت
          color: isDark ? Theme.of(context).cardColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: isDark ? Colors.black26 : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            // لون الأيقونة يتغير حسب المود[cite: 3]
            Icon(
              icon,
              size: 45,
              color: isDark
                  ? Theme.of(context).primaryColor
                  : const Color(0xFF35424A),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                // لون الخط يتغير تلقائياً
                color: isDark ? Colors.white : const Color(0xFF35424A),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white60 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getStatusAr(String status) {
    switch (status) {
      case 'DANGEROUS': return 'خطر شديد';
      case 'MODERATE': return 'خطر متوسط';
      case 'WARNING': return 'تحذير';
      case 'SAFE': return 'آمن';
      default: return 'مستقر';
    }
  }
}

