import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'zone_data.dart';
import 'shared_data_service.dart' as shared_service;
import 'supabase_sync_service.dart';
import 'widgets/analysis_store.dart';
import 'widgets/analysis_record.dart';

void main() {
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const SafetyApp());
}

// ─── Theme ────────────────────────────────────────────────────────────────────
class T {
  static const bg = Color(0xFF060A14);
  static const surface = Color(0xFF0D1321);
  static const card = Color(0xFF111C2E);
  static const border = Color(0xFF1E2D47);
  static const teal = Color(0xFF00E5C0);
  static const tealDim = Color(0xFF00B89A);
  static const red = Color(0xFFFF3D55);
  static const orange = Color(0xFFFF7040);
  static const yellow = Color(0xFFFFCC00);
  static const blue = Color(0xFF2196F3);
  static const txt = Color(0xFFDDE6F5);
  static const txtSub = Color(0xFF5F7A9E);
  static const txtMuted = Color(0xFF2C3E58);
}

// ─── Models ───────────────────────────────────────────────────────────────────
class SensorData {
  double hf;
  double so2;
  double temp;
  double pressure;
  double compliance;
  int incidents;
  double corrosion;
  double dustLevel;
  double humidity;

  SensorData({
    this.hf = 2.5,
    this.so2 = 5.0,
    this.temp = 25.0,
    this.pressure = 8.10,
    this.compliance = 83.0,
    this.incidents = 6,
    this.corrosion = 0.90,
    this.dustLevel = 25.0,
    this.humidity = 45.0,
  });

  double get riskScore {
    double s = 0;
    s += (hf / 20.0) * 25;
    s += (so2 / 30.0) * 20;
    s += (temp / 350.0) * 25;
    s += (pressure / 11.0) * 5;
    s += ((100.0 - compliance) / 100.0) * 10;
    s += (incidents / 10.0) * 10;
    s += (corrosion * 5);
    return s.clamp(0.0, 100.0);
  }

  String get priority {
    final s = riskScore;
    if (s >= 70) return 'CRITICAL';
    if (s >= 40) return 'HIGH';
    if (s >= 20) return 'MEDIUM';
    return 'LOW';
  }

  Color get priorityColor => {
    'CRITICAL': T.red,
    'HIGH': T.orange,
    'MEDIUM': T.yellow,
    'LOW': T.teal,
  }[priority]!;
}

class Problem {
  final String titleEn, titleAr;
  final List<ActionItem> actions;
  final bool isCritical;
  const Problem({
    required this.titleEn,
    required this.titleAr,
    required this.actions,
    this.isCritical = false,
  });
}

class ActionItem {
  final String en, ar;
  bool done;
  ActionItem({required this.en, required this.ar, this.done = false});
}

class SafetyAlert {
  final String problem, problemAr;
  final String solution, solutionAr;
  final bool isActive;
  final double currentValue;
  final double threshold;
  final String unit;

  SafetyAlert({
    required this.problem,
    required this.problemAr,
    required this.solution,
    required this.solutionAr,
    required this.isActive,
    required this.currentValue,
    required this.threshold,
    required this.unit,
  });
}

// ─── App ──────────────────────────────────────────────────────────────────────
class SafetyApp extends StatelessWidget {
  const SafetyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Safety Monitor',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      scaffoldBackgroundColor: T.bg,
      colorScheme: const ColorScheme.dark(primary: T.teal),
    ),
    home: const HomeScreen(),
  );
}

// ─── Home Screen ──────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final sensor = SensorData();
  ZoneData? selectedZone;
  bool isAnalyzing = false;
  List<Problem> problems = [];
  bool hasResults = false;
  List<SafetyAlert> safetyAlerts = [];
  String aiInsight = '';
  
  String _trend = 'Stable';
  bool _hasAnomaly = false;
  String _anomalyStatus = 'Safe';
  String _aiInsightAr = '';
  
  static final FlutterTts _flutterTts = FlutterTts();
  static final AudioPlayer _audioPlayer = AudioPlayer();
  StreamSubscription? _riskSubscription;
  final supabase = Supabase.instance.client;
  dynamic _lastAlertId;
  bool _isTtsReady = false;

  late AnimationController _pulseCtrl;
  late Animation<double> _pulse;

  // Cache computed values to avoid recalculating in build
  late String _tempDisplay;
  late String _so2Display;
  late String _hfDisplay;
  late String _pressureDisplay;
  late String _complianceDisplay;
  late String _incidentsDisplay;
  late Color _hfColor;

  // Use shared zone data for consistency
  final List<ZoneData> zones = sharedZones;

  @override
  void initState() {
    super.initState();
    // Initialize with first zone
    selectedZone = zones.isNotEmpty ? zones.first : null;

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _pulse = Tween(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _updateCachedValues(); // Initialize cached values
    _initTts();
    _subscribeToRiskAlerts();
  }
  Future<void> _initTts() async {
    debugPrint("Initializing TTS for Engineer Portal...");
    try {
      await _flutterTts.setLanguage("ar");
      await _flutterTts.setPitch(1.0);
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
      
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _flutterTts.setEngine("com.google.android.tts");
      }
      _isTtsReady = true;
      debugPrint("✅ TTS Initialization complete (Arabic) - Ready: $_isTtsReady");
    } catch (e) {
      _isTtsReady = false;
      debugPrint("❌ TTS Init Error: $e");
    }
  }

  Future<void> _speak(String text) async {
    if (!_isTtsReady) {
      debugPrint("⚠️ TTS not ready, re-initializing...");
      await _initTts();
    }
    debugPrint("🔊 Speaking: $text");
    try {
      await _flutterTts.stop();
      var result = await _flutterTts.speak(text);
      if (result != 1) {
        debugPrint("❌ TTS Speech failed to start (result: $result)");
      }
    } catch (e) {
      debugPrint("❌ TTS Speak Error: $e");
    }
  }

  Future<void> _testVoice() async {
    debugPrint("🧪 Manual Voice Test Initiated");
    await _audioPlayer.play(AssetSource('sounds/dangerous.mp3'));
    await Future.delayed(const Duration(seconds: 1));
    await _speak("نظام فِرتينوفا يعمل بنجاح. التحذير الصوتي مفعّل.");
  }

  void _subscribeToRiskAlerts() {
    _riskSubscription = supabase
        .from('risk_analysis')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .limit(1)
        .listen((data) {
      debugPrint("📡 [STREAM] Received risk_analysis update: ${data.length} records");
      if (data.isNotEmpty) {
        final record = data.first;
        final score = (record['progress_percentage'] as num?)?.toDouble() ?? 
                      (record['risk_score'] as num?)?.toDouble() ?? 0.0;
        
        debugPrint("📊 [STREAM] Latest Risk: $score%, ID: ${record['id']}");
        
        if (score >= 40 && record['id'] != _lastAlertId) {
          _triggerEmergencyAlert(record);
          _lastAlertId = record['id'];
        } else if (score < 40) {
          _lastAlertId = null;
        }
      }
    });
  }

  Future<void> _triggerEmergencyAlert(Map<String, dynamic> record) async {
    debugPrint("🚨 [ALERT] Triggering Engineer Voice Alert...");
    try {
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
      if (problems.isEmpty) {
        // Safe case
        warningText = "تم الانتهاء من التحليل. حالة $location آمنة تماماً. جميع الأنظمة مؤمنة.";
        debugPrint("🗣️ Final Speech Text (Safe): $warningText");
        await _speak(warningText);
      } else {
        // Danger case - play siren first
        debugPrint("📢 Playing siren: sounds/dangerous.mp3");
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource('sounds/dangerous.mp3'));
        
        warningText = "تحذير للمهندس المناوب! تم اكتشاف مخاطر في $location. ";
        warningText += "المخاطر والإجراءات المطلوبة هي كالتالي: ";
        for (int i = 0; i < problems.length; i++) {
          String p = problems[i];
          String s = i < solutions.length ? solutions[i] : "اتباع بروتوكولات السلامة العامة";
          warningText += "المشكلة رقم ${i + 1} هي $p ، والإجراء المطلوب هو $s. ";
        }

        await Future.delayed(const Duration(seconds: 2));
        debugPrint("🗣️ Final Speech Text (Danger): $warningText");
        await _speak(warningText);
      }
    } catch (e) {
      debugPrint("❌ [ALERT ERROR] $e");
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _riskSubscription?.cancel();
    _audioPlayer.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  void _updateCachedValues() {
    _tempDisplay = '${sensor.temp.toStringAsFixed(0)}°C';
    _so2Display = '${sensor.so2.toStringAsFixed(1)} ppm';
    _hfDisplay = '${sensor.hf.toStringAsFixed(1)} ppm';
    _pressureDisplay = '${sensor.pressure.toStringAsFixed(2)} bar';
    _complianceDisplay = '${sensor.compliance.toStringAsFixed(0)}%';
    _incidentsDisplay = '${sensor.incidents}';
    _hfColor = sensor.hf > 2 ? T.red : T.teal;
    _updateSafetyAlerts();
  }

  void _updateSafetyAlerts() {
    safetyAlerts = [
      SafetyAlert(
        problem: 'HF Gas Leak Detected',
        problemAr: 'تسريب غاز فلوريد الهيدروجين',
        solution: 'Activate emergency scrubbers and evacuate area',
        solutionAr: 'تفعيل وحدات الغسيل الطارئة وإخلاء المكان فوراً',
        isActive: sensor.hf > 3.0,
        currentValue: sensor.hf,
        threshold: 3.0,
        unit: 'ppm',
      ),
      SafetyAlert(
        problem: 'SO2 Gas Leak Detected',
        problemAr: 'تسريب غاز ثاني أكسيد الكبريت',
        solution: 'Start gas filtration system and verify seals',
        solutionAr: 'تشغيل نظام فلترة الغازات والتحقق من سلامة السدادات',
        isActive: sensor.so2 > 5.0,
        currentValue: sensor.so2,
        threshold: 5.0,
        unit: 'ppm',
      ),
      SafetyAlert(
        problem: 'Critical Temperature',
        problemAr: 'درجة حرارة حرجة جداً',
        solution: 'Engage secondary cooling system and reduce load',
        solutionAr: 'تشغيل نظام التبريد الثانوي وتقليل حمل الماكينات',
        isActive: sensor.temp > 50.0,
        currentValue: sensor.temp,
        threshold: 50.0,
        unit: '°C',
      ),
      SafetyAlert(
        problem: 'High Pressure Detected',
        problemAr: 'ضغط مرتفع وخطير',
        solution: 'Open relief valves and reduce feed flow',
        solutionAr: 'فتح صمامات التنفيس وتقليل معدل التدفق فوراً',
        isActive: sensor.pressure > 8.0,
        currentValue: sensor.pressure,
        threshold: 8.0,
        unit: 'bar',
      ),
      SafetyAlert(
        problem: 'High Corrosion Rate',
        problemAr: 'معدل تآكل مرتفع في الأنابيب',
        solution: 'Apply anti-corrosion coating and schedule testing',
        solutionAr: 'تطبيق طلاء مقاوم للتآكل وجدولة فحص شامل',
        isActive: sensor.corrosion > 0.5,
        currentValue: sensor.corrosion,
        threshold: 0.5,
        unit: 'index',
      ),
      SafetyAlert(
        problem: 'Low Worker Compliance',
        problemAr: 'انخفاض التزام العمال بقواعد السلامة',
        solution: 'Conduct emergency safety briefing and supervision',
        solutionAr: 'إجراء إحاطة سلامة طارئة وتشديد الرقابة الميدانية',
        isActive: sensor.compliance < 70.0,
        currentValue: sensor.compliance,
        threshold: 70.0,
        unit: '%',
      ),
      SafetyAlert(
        problem: 'Recurring Incidents',
        problemAr: 'تكرار حوادث العمل في الموقع',
        solution: 'Conduct thorough incident investigation and corrective actions',
        solutionAr: 'إجراء تحقيق شامل في الحوادث واتخاذ إجراءات تصحيحية فورية',
        isActive: sensor.incidents > 5,
        currentValue: sensor.incidents.toDouble(),
        threshold: 5.0,
        unit: 'count',
      ),
    ];
  }

  void _openSensorsPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SensorsPanel(
        sensor: sensor,
        onChanged: () => setState(() {
          _updateCachedValues();
        }),
      ),
    );
  }

  Future<void> _runAnalysis() async {
    print('🟢 Run button pressed - Starting analysis...');

    setState(() {
      isAnalyzing = true;
      hasResults = false;
      problems = [];
      safetyAlerts = [];
      aiInsight = '';
    });

    await Future.delayed(const Duration(milliseconds: 10));

    try {
      print('📊 Preparing sensor data for API call...');

      final sensorPayload = {
        'hf_concentration': sensor.hf,
        'so2_level': sensor.so2,
        'temperature': sensor.temp,
        'pressure': sensor.pressure,
        'worker_compliance': sensor.compliance,
        'incidents_count': sensor.incidents,
        'corrosion_index': sensor.corrosion,
        'dust_level': sensor.dustLevel,
        'humidity': sensor.humidity,
      };
      print('📤 Sensor payload prepared: $sensorPayload');

      final pythonApiUrl =
          dotenv.env['PYTHON_API_URL'] ?? 'http://127.0.0.1:8080';
      final analysisUrl = Uri.parse('$pythonApiUrl/analyze');
      print('🔗 Calling Python API: $analysisUrl');

      bool pythonApiSuccess = false;
      String? errorMessage;
      try {
        final response = await http
            .post(
              analysisUrl,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'sensor_data': sensorPayload}),
            )
            .timeout(
              const Duration(seconds: 10),
              onTimeout: () {
                print('⏱️ Python API request timed out');
                return http.Response(
                  jsonEncode({'error': 'Request timeout'}),
                  408,
                );
              },
            );

        print('📬 Python API response status: ${response.statusCode}');

        if (response.statusCode == 200) {
          try {
            final result = jsonDecode(response.body);
            print('✅ Python API analysis received');
            pythonApiSuccess = true;
            
            // Extract dynamic fields from Python response
            if (mounted) {
              setState(() {
                _trend = result['trend'] ?? 'Stable';
                _hasAnomaly = result['anomaly'] ?? false;
                _anomalyStatus = result['anomaly_status'] ?? (sensor.riskScore > 40 ? 'Risk Detected' : 'Safe');
                aiInsight = result['explanations'] ?? '';
              });
            }
          } catch (parseError) {
            errorMessage = 'Failed to parse server response';
            print('⚠️ $errorMessage: $parseError');
          }
        } else {
          final body = jsonDecode(response.body);
          errorMessage =
              body['detail'] ?? 'Server error (${response.statusCode})';
          print(
            '⚠️ Python API returned status ${response.statusCode}: $errorMessage',
          );
        }
      } catch (apiError) {
        errorMessage = 'Connection failed. Ensure Python API is running.';
        print('❌ Python API call failed: $apiError');
      }

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  pythonApiSuccess ? Icons.check_circle : Icons.error_outline,
                  color: pythonApiSuccess ? T.teal : T.red,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    pythonApiSuccess
                        ? 'Analysis complete! Data synced.'
                        : 'Error: $errorMessage',
                    style: TextStyle(
                      color: pythonApiSuccess ? T.teal : T.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: T.surface,
            duration: const Duration(seconds: 4),
            action: !pythonApiSuccess
                ? SnackBarAction(
                    label: 'RETRY',
                    textColor: T.blue,
                    onPressed: _runAnalysis,
                  )
                : null,
          ),
        );
      }

      if (!pythonApiSuccess) {
        setState(() => isAnalyzing = false);
        return;
      }

      // ─── SYNC TO SUPABASE ─────────────────────────────────────────────
      final supabaseSensorData = SupabaseSyncService.buildFromEngineerPortal(
        hf: sensor.hf,
        so2: sensor.so2,
        temp: sensor.temp,
        pressure: sensor.pressure,
        compliance: sensor.compliance,
        incidents: sensor.incidents,
        corrosion: sensor.corrosion,
        dustLevel: sensor.dustLevel,
        humidity: sensor.humidity,
      );

      String insightResult = '';
      try {
        final res = await http
            .post(
              Uri.parse('https://api.anthropic.com/v1/messages'),
              headers: {
                'Content-Type': 'application/json',
                'anthropic-version': '2023-06-01',
              },
              body: jsonEncode({
                'model': 'claude-sonnet-4-20250514',
                'max_tokens': 300,
                'messages': [
                  {
                    'role': 'user',
                    'content':
                        'You are an industrial safety AI. Analyze these readings and give a concise 2-sentence insight.\n'
                        'HF: ${sensor.hf.toStringAsFixed(1)} ppm | SO2: ${sensor.so2.toStringAsFixed(1)} ppm | '
                        'Temp: ${sensor.temp.toStringAsFixed(0)}°C | Pressure: ${sensor.pressure.toStringAsFixed(2)} bar | '
                        'Worker Compliance: ${sensor.compliance.toStringAsFixed(0)}% | Risk Score: ${sensor.riskScore.toStringAsFixed(1)}\n'
                        'Unit: ${selectedZone?.nameEn ?? ''}\n'
                        'Format strictly: [EN insight] | [AR insight]',
                  },
                ],
              }),
            )
            .timeout(
              const Duration(seconds: 5),
              onTimeout: () => http.Response('Timeout', 408),
            );
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          insightResult = data['content'][0]['text'] ?? '';
        }
      } catch (_) {
        insightResult =
            'Risk score ${sensor.riskScore.toStringAsFixed(1)} — immediate attention required for detected anomalies. '
            '| درجة الخطر ${sensor.riskScore.toStringAsFixed(1)} — يلزم التدخل الفوري للتعامل مع الشذوذات المرصودة.';
      }

      final generatedProblems = <Problem>[];
      final List<String> problemsArList = [];
      final List<String> recommendationsArList = [];

      // 1. HF Gas
      if (sensor.hf > 3.0) {
        generatedProblems.add(Problem(
          titleEn: 'HF Gas Leak Detected',
          titleAr: 'اكتشاف تسرب غاز HF',
          actions: [
            ActionItem(en: 'Close supply valves', ar: 'إغلاق صمامات التوريد'),
            ActionItem(en: 'Evacuate affected zone', ar: 'إخلاء المنطقة المتأثرة'),
          ],
          isCritical: true,
        ));
        problemsArList.add('تسرب غاز فلوريد الهيدروجين');
        recommendationsArList.add('إغلاق صمامات التوريد وإخلاء المكان فوراً');
      }

      // 2. SO2 Gas
      if (sensor.so2 > 5.0) {
        generatedProblems.add(Problem(
          titleEn: 'SO2 Concentration High',
          titleAr: 'تركيز SO2 مرتفع',
          actions: [
            ActionItem(en: 'Activate carbon filters', ar: 'تفعيل فلاتر الكربون'),
            ActionItem(en: 'Check scrubber system', ar: 'فحص نظام الغسيل'),
          ],
          isCritical: sensor.so2 > 10,
        ));
        problemsArList.add('ارتفاع تركيز غاز ثاني أكسيد الكبريت');
        recommendationsArList.add('تشغيل نظام فلترة الغازات والتحقق من سلامة السدادات');
      }

      // 3. Temperature
      if (sensor.temp > 50.0) {
        generatedProblems.add(Problem(
          titleEn: 'Temperature Exceeded',
          titleAr: 'درجة الحرارة مرتفعة',
          actions: [
            ActionItem(en: 'Check cooling system', ar: 'فحص نظام التبريد'),
            ActionItem(en: 'Reduce process load', ar: 'تقليل حمل العملية'),
          ],
          isCritical: sensor.temp > 80,
        ));
        problemsArList.add('درجة حرارة الماكينات حرجة جداً');
        recommendationsArList.add('تشغيل نظام التبريد الثانوي وتقليل حمل الماكينات');
      }

      // 4. Pressure
      if (sensor.pressure > 8.0) {
        generatedProblems.add(Problem(
          titleEn: 'Pressure Abnormal',
          titleAr: 'ضغط غير طبيعي',
          actions: [
            ActionItem(en: 'Open relief valves', ar: 'فتح صمامات التخفيف'),
            ActionItem(en: 'Check pressure sensors', ar: 'فحص مستشعرات الضغط'),
          ],
          isCritical: sensor.pressure > 15,
        ));
        problemsArList.add('ضغط مرتفع وخطير في الأنابيب');
        recommendationsArList.add('فتح صمامات التنفيس وتقليل معدل التدفق فوراً');
      }

      // 5. Corrosion
      if (sensor.corrosion > 0.5) {
        generatedProblems.add(Problem(
          titleEn: 'High Corrosion Rate',
          titleAr: 'معدل تآكل مرتفع',
          actions: [
            ActionItem(en: 'Apply coating', ar: 'تطبيق طلاء مقاوم'),
            ActionItem(en: 'Schedule testing', ar: 'جدولة فحص شامل'),
          ],
          isCritical: sensor.corrosion > 1.5,
        ));
        problemsArList.add('معدل تآكل مرتفع في الأنابيب');
        recommendationsArList.add('تطبيق طلاء مقاوم للتآكل وجدولة فحص شامل');
      }

      // 6. Compliance
      if (sensor.compliance < 70.0) {
        generatedProblems.add(Problem(
          titleEn: 'PPE Compliance Low',
          titleAr: 'امتثال السلامة منخفض',
          actions: [
            ActionItem(en: 'Alert safety supervisor', ar: 'تنبيه مشرف السلامة'),
            ActionItem(en: 'Conduct training', ar: 'إجراء جلسة تدريبية'),
          ],
          isCritical: sensor.compliance < 50.0,
        ));
        problemsArList.add('انخفاض التزام العمال بقواعد السلامة');
        recommendationsArList.add('إجراء إحاطة سلامة طارئة وتشديد الرقابة الميدانية');
      }

      // 7. Incidents
      if (sensor.incidents > 5) {
        generatedProblems.add(Problem(
          titleEn: 'Recurring Incidents',
          titleAr: 'تكرار حوادث العمل',
          actions: [
            ActionItem(en: 'Incident investigation', ar: 'تحقيق شامل في الحوادث'),
            ActionItem(en: 'Corrective actions', ar: 'اتخاذ إجراءات تصحيحية'),
          ],
          isCritical: sensor.incidents > 10,
        ));
        problemsArList.add('تكرار حوادث العمل في الموقع');
        recommendationsArList.add('إجراء تحقيق شامل في الحوادث واتخاذ إجراءات تصحيحية فورية');
      }

      final currentAnalysisResults = <String, dynamic>{
        'recommendations': recommendationsArList,
        'recommendations_ar': recommendationsArList,
        'problems_en': generatedProblems.map((p) => p.titleEn).toList(),
        'problems_ar': problemsArList,
        'insight': insightResult,
        'insight_ar': insightResult,
      };

      final currentSensorData = shared_service.SensorData()
        ..hf = sensor.hf
        ..so2 = sensor.so2
        ..temp = sensor.temp
        ..pressure = sensor.pressure
        ..compliance = sensor.compliance
        ..incidents = sensor.incidents
        ..corrosion = sensor.corrosion
        ..dustLevel = sensor.dustLevel
        ..humidity = sensor.humidity;

      shared_service.SharedDataService().updateSelectedZoneData(currentSensorData);

      unawaited(
        shared_service.SharedDataService().processEngineerPortalData(
          selectedZone: selectedZone?.nameEn ?? '',
          sensorData: currentSensorData,
          analysisResults: currentAnalysisResults,
        ),
      );

      final syncSuccessResult = await SupabaseSyncService().syncAnalysisResults(
        sensorData: supabaseSensorData,
        analysisResults: currentAnalysisResults,
        location: selectedZone?.nameEn ?? 'Factory Unit',
        locationAr: selectedZone?.nameAr ?? 'وحدة المصنع',
      );

      if (syncSuccessResult) {
        debugPrint('✅ Successfully synced to Supabase risk_analysis table');
        final localRecord = {
          'location_ar': selectedZone?.nameAr,
          'location': selectedZone?.nameEn,
          'problems_ar': problemsArList,
          'recommendations_ar': recommendationsArList,
          'risk_score': sensor.riskScore,
        };
        _triggerEmergencyAlert(localRecord);
        _lastAlertId = "local_${DateTime.now().millisecondsSinceEpoch}";
      }

      // ── Add to local AnalysisStore for Reports Archive ─────────────────────
      final recordPriority = sensor.riskScore >= 70 ? 'CRITICAL' : 
                       sensor.riskScore >= 40 ? 'HIGH' :
                       sensor.riskScore >= 20 ? 'MEDIUM' : 'LOW';

      // Calculate trend based on previous run
      String calculatedTrend = 'Stable';
      if (AnalysisStore.instance.records.isNotEmpty) {
        final lastRisk = AnalysisStore.instance.records.first.riskScore;
        if (sensor.riskScore > lastRisk + 1.5) {
          calculatedTrend = 'Rising';
        } else if (sensor.riskScore < lastRisk - 1.5) {
          calculatedTrend = 'Falling';
        }
      }
      
      AnalysisStore.instance.addRecord(AnalysisRecord(
        priority: recordPriority,
        timestamp: DateTime.now().toIso8601String(),
        riskScore: sensor.riskScore,
        workerCompliance: sensor.compliance,
        hfConcentration: sensor.hf,
        so2Level: sensor.so2,
        temperature: sensor.temp,
        pressure: sensor.pressure,
        incidentsCount: sensor.incidents.toDouble(),
        corrosionIndex: sensor.corrosion,
        dustLevel: sensor.dustLevel,
        humidity: sensor.humidity,
        projectedRisk: (sensor.riskScore * 1.05).clamp(0, 100),
        anomaly: sensor.riskScore > 85,
        trend: calculatedTrend,
      ));

      if (mounted) {
        setState(() {
          problems = generatedProblems;
          isAnalyzing = false;
          hasResults = true;
          aiInsight = insightResult;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: T.teal, size: 20),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Dashboard updated successfully! | تم تحديث لوحة التحكم بنجاح',
                    style: TextStyle(color: T.teal, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            backgroundColor: T.surface,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('❌ Analysis error: $e');
      if (mounted) {
        setState(() {
          isAnalyzing = false;
          hasResults = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error, color: T.red, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Analysis failed: $e',
                    style: TextStyle(color: T.red, fontWeight: FontWeight.w600),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            backgroundColor: T.surface,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: T.bg,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            _AppBar(
              onSensors: _openSensorsPanel,
              onTestVoice: _testVoice,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _UnitSelector(
                      zones: zones,
                      selected: selectedZone,
                      onChanged: (v) {
                        setState(() => selectedZone = v);
                        if (v != null) {
                          shared_service.SharedDataService().setSelectedZone(v);
                        }
                      },
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _RiskCard(
                            score: sensor.riskScore,
                            pulse: _pulse,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: _PriorityCard(sensor: sensor)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const _SectionHeader(
                      icon: '📡',
                      en: 'Sensor Readings',
                      ar: 'قراءات المستشعرات',
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _SensorChip(
                            emoji: '🌡️',
                            label: 'Temp',
                            value: _tempDisplay,
                            color: T.teal,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SensorChip(
                            emoji: '☁️',
                            label: 'SO2',
                            value: _so2Display,
                            color: T.yellow,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SensorChip(
                            emoji: '☣️',
                            label: 'HF',
                            value: _hfDisplay,
                            color: _hfColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    const _SectionHeader(
                      icon: '📊',
                      en: 'Advanced Analytics',
                      ar: 'التحليلات المتقدمة',
                    ),
                    const SizedBox(height: 12),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 600) {
                          return Column(
                            children: [
                              _AIAnalysisCard(sensor: sensor, hasAnomaly: _hasAnomaly),
                              const SizedBox(height: 12),
                              _TrendForecastCard(trend: _trend),
                              const SizedBox(height: 12),
                              _DataIntegrityCard(sensor: sensor, hasAnomaly: _hasAnomaly, status: _anomalyStatus),
                            ],
                          );
                        } else {
                          return Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _AIAnalysisCard(sensor: sensor, hasAnomaly: _hasAnomaly),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: _TrendForecastCard(trend: _trend)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _DataIntegrityCard(sensor: sensor, hasAnomaly: _hasAnomaly, status: _anomalyStatus),
                            ],
                          );
                        }
                      },
                    ),

                    const SizedBox(height: 24),
                    const _SectionHeader(
                      icon: '🤖',
                      en: 'AI Insight Engine',
                      ar: 'محرك الرؤى الذكية',
                    ),
                    const SizedBox(height: 10),
                    _InsightCard(
                      insight: aiInsight, 
                      isSafe: problems.isEmpty && sensor.riskScore < 40,
                    ),
                      const SizedBox(height: 14),
                      if (problems.isNotEmpty) ...[
                        ...problems.map(
                          (p) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _ProblemCard(
                              problem: p,
                              onToggle: (i) => setState(
                                () => p.actions[i].done = !p.actions[i].done,
                              ),
                            ),
                          ),
                        ),
                      ] else ...[
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: T.card,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: T.border),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: T.teal, size: 24),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'All Systems Normal',
                                      style: TextStyle(
                                        color: T.txt,
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'No issues detected | لم يتم اكتشاف أي مشاكل',
                                      style: TextStyle(
                                        color: T.txtSub,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

            SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: T.bg,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isAnalyzing ? null : _runAnalysis,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: hasResults ? T.orange : T.teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child: isAnalyzing
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            hasResults
                                ? 'Run Again | إعادة التحليل'
                                : 'Run Analysis | إجراء التحليل',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── App Bar ──────────────────────────────────────────────────────────────────
class _AppBar extends StatelessWidget {
  final VoidCallback onSensors;
  final VoidCallback onTestVoice;
  const _AppBar({required this.onSensors, required this.onTestVoice});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: T.surface,
        border: Border(bottom: BorderSide(color: T.border)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: T.teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: T.teal.withOpacity(0.4)),
            ),
            child: const Center(
              child: Text('⚡', style: TextStyle(fontSize: 17)),
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Engineer Portal',
                style: TextStyle(
                  color: T.txt,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                'بوابة المهندس',
                style: TextStyle(color: T.txtSub, fontSize: 10),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            onPressed: onTestVoice,
            icon: const Icon(Icons.volume_up_rounded, color: T.txtSub, size: 20),
            tooltip: 'Test Audio',
          ),
          const _LiveDot(),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onSensors,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: T.teal.withOpacity(0.1),
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: T.teal.withOpacity(0.35)),
              ),
              child: Row(
                children: const [
                  Icon(Icons.tune_rounded, color: T.teal, size: 15),
                  SizedBox(width: 5),
                  Text(
                    'Sensors',
                    style: TextStyle(
                      color: T.teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Live Dot ─────────────────────────────────────────────────────────────────
class _LiveDot extends StatefulWidget {
  const _LiveDot();
  @override
  State<_LiveDot> createState() => _LiveDotState();
}

class _LiveDotState extends State<_LiveDot>
    with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _a;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _a = Tween(begin: 0.3, end: 1.0).animate(_c);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AnimatedBuilder(
        animation: _a,
        builder: (_, __) => Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: T.red.withOpacity(_a.value),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: T.red.withOpacity(_a.value * 0.7),
                blurRadius: 6,
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: 5),
      const Text(
        'LIVE',
        style: TextStyle(
          color: T.red,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.5,
        ),
      ),
    ],
  );
}

// ─── Unit Selector ────────────────────────────────────────────────────────────
class _UnitSelector extends StatelessWidget {
  final List<ZoneData> zones;
  final ZoneData? selected;
  final ValueChanged<ZoneData?> onChanged;
  const _UnitSelector({
    required this.zones,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 400;
          return Row(
            children: [
              Text('🏭', style: TextStyle(fontSize: isMobile ? 11 : 13)),
              SizedBox(width: isMobile ? 4 : 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Select Unit',
                    style: TextStyle(
                      color: T.txt,
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 11 : 13,
                    ),
                  ),
                ),
              ),
              SizedBox(width: isMobile ? 4 : 6),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '| اختر الوحدة',
                    style: TextStyle(
                      color: T.txtSub,
                      fontSize: isMobile ? 9 : 11,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
      const SizedBox(height: 8),
      Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: T.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: T.border),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<ZoneData>(
            value: selected,
            isExpanded: true,
            dropdownColor: T.card,
            icon: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: T.teal,
              size: 20,
            ),
            style: const TextStyle(color: T.txt, fontSize: 13),
            items: zones
                .map(
                  (z) => DropdownMenuItem<ZoneData>(
                    value: z,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text('${z.nameEn} | ${z.nameAr}'),
                    ),
                  ),
                )
                .toList(),
            onChanged: onChanged,
          ),
        ),
      ),
    ],
  );
}

// ─── AI Analysis Card ──────────────────────────────────────────────────────────
class _AIAnalysisCard extends StatelessWidget {
  final SensorData sensor;
  final bool hasAnomaly;
  const _AIAnalysisCard({super.key, required this.sensor, required this.hasAnomaly});

  @override
  Widget build(BuildContext context) {
    final metrics = [
      {'label': 'HF Level', 'value': sensor.hf, 'max': 10.0, 'unit': 'ppm'},
      {'label': 'SO2 Level', 'value': sensor.so2, 'max': 20.0, 'unit': 'ppm'},
      {
        'label': 'Temperature',
        'value': sensor.temp,
        'max': 100.0,
        'unit': '°C',
      },
    ];

    final hasAnomalyLocal = metrics.any(
      (m) =>
          (m['value'] as num).toDouble() > ((m['max'] as num).toDouble() * 0.7),
    );
    final anomaly = hasAnomaly || hasAnomalyLocal;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: T.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasAnomaly ? T.red.withOpacity(0.5) : T.teal.withOpacity(0.5),
          width: hasAnomaly ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: anomaly
                      ? T.red.withOpacity(0.2)
                      : T.teal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  anomaly
                      ? Icons.warning_amber_rounded
                      : Icons.check_circle_rounded,
                  color: anomaly ? T.red : T.teal,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Analysis',
                      style: TextStyle(
                        color: T.txt,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      anomaly
                          ? 'Anomaly Detected: System identified potential safety risks.'
                          : 'System scan complete: All parameters normal.',
                      style: TextStyle(color: T.txtSub, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...metrics.map((m) {
            final value = m['value'] as double;
            final max = m['max'] as double;
            final isAnomaly = value > (max * 0.7);
            final percentage = ((value / max) * 100).toStringAsFixed(1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildAnomalyMetric(
                m['label'] as String,
                '$percentage%',
                isAnomaly,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildAnomalyMetric(String label, String percentage, bool isAnomaly) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 350;
        return Container(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 8 : 12,
            vertical: isMobile ? 6 : 8,
          ),
          decoration: BoxDecoration(
            color: isAnomaly
                ? T.red.withOpacity(0.1)
                : T.teal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isAnomaly
                  ? T.red.withOpacity(0.3)
                  : T.teal.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Icon(
                isAnomaly ? Icons.warning : Icons.check_circle,
                color: isAnomaly ? T.red : T.teal,
                size: isMobile ? 14 : 16,
              ),
              SizedBox(width: isMobile ? 8 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: isAnomaly ? T.red : T.teal,
                        fontSize: isMobile ? 10 : 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      isAnomaly ? 'Above Safety Limit' : 'Within Normal Range',
                      style: TextStyle(
                        color: isAnomaly ? T.red : T.teal,
                        fontSize: isMobile ? 9 : 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                percentage,
                style: TextStyle(
                  color: isAnomaly ? T.red : T.txt,
                  fontSize: isMobile ? 12 : 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─── Trend Forecast Card ───────────────────────────────────────────────────────
class _TrendForecastCard extends StatelessWidget {
  final String trend;
  const _TrendForecastCard({super.key, required this.trend});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: T.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: T.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 6 : 8),
                decoration: BoxDecoration(
                  color: T.blue.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.trending_up,
                  color: T.blue,
                  size: isMobile ? 18 : 20,
                ),
              ),
              SizedBox(width: isMobile ? 8 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Trend Forecast',
                      style: TextStyle(
                        color: T.txt,
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: isMobile ? 2 : 4),
                    Text(
                      'System stability prediction based on historical data',
                      style: TextStyle(
                        color: T.txtSub,
                        fontSize: isMobile ? 11 : 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 8 : 12),
          Container(
            padding: EdgeInsets.all(isMobile ? 10 : 12),
            decoration: BoxDecoration(
              color: T.teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.trending_flat,
                  color: T.teal,
                  size: isMobile ? 20 : 24,
                ),
                SizedBox(width: isMobile ? 8 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Trend: $trend',
                        style: TextStyle(
                          color: trend == 'Increasing' ? T.red : T.teal,
                          fontSize: isMobile ? 12 : 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        trend == 'Increasing' 
                            ? 'Warning: Risk levels are trending upwards' 
                            : 'Values stable/decreasing over observation period',
                        style: TextStyle(
                          color: T.txtSub,
                          fontSize: isMobile ? 10 : 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Data Integrity Card ───────────────────────────────────────────────────────
class _DataIntegrityCard extends StatelessWidget {
  final SensorData sensor;
  final bool hasAnomaly;
  final String status;
  const _DataIntegrityCard({super.key, required this.sensor, required this.hasAnomaly, required this.status});

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    final hasAnomalyLocal =
        sensor.hf > 3.0 || sensor.so2 > 5.0 || sensor.temp > 50.0;
    final anomaly = hasAnomaly || hasAnomalyLocal;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: T.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: hasAnomaly ? T.red.withOpacity(0.5) : T.teal.withOpacity(0.5),
          width: hasAnomaly ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isMobile ? 6 : 8),
                decoration: BoxDecoration(
                  color: hasAnomaly
                      ? T.red.withOpacity(0.2)
                      : T.teal.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  hasAnomaly ? Icons.error_outline : Icons.check_circle_outline,
                  color: hasAnomaly ? T.red : T.teal,
                  size: isMobile ? 18 : 20,
                ),
              ),
              SizedBox(width: isMobile ? 8 : 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Data Integrity',
                      style: TextStyle(
                        color: T.txt,
                        fontSize: isMobile ? 14 : 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: isMobile ? 2 : 4),
                    Text(
                      'Real-time validation of sensor data streams',
                      style: TextStyle(
                        color: T.txtSub,
                        fontSize: isMobile ? 11 : 12,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: isMobile ? 8 : 12),
          Container(
            padding: EdgeInsets.all(isMobile ? 10 : 12),
            decoration: BoxDecoration(
              color: hasAnomaly
                  ? T.red.withOpacity(0.1)
                  : T.teal.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: hasAnomaly
                    ? T.red.withOpacity(0.3)
                    : T.teal.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  hasAnomaly ? Icons.priority_high : Icons.verified,
                  color: hasAnomaly ? T.red : T.teal,
                  size: isMobile ? 20 : 24,
                ),
                SizedBox(width: isMobile ? 8 : 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        anomaly
                            ? 'Status: $status'
                            : 'Status: System Verified',
                        style: TextStyle(
                          color: anomaly ? T.red : T.teal,
                          fontSize: isMobile ? 12 : 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: anomaly ? T.red : T.teal,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: isMobile ? 6 : 8),
                          Text(
                            anomaly
                                ? 'Anomaly: YES | اكتشاف خلل'
                                : 'Anomaly: NO | لا يوجد خلل',
                            style: TextStyle(
                              color: anomaly ? T.red : T.teal,
                              fontSize: isMobile ? 10 : 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Risk Card ────────────────────────────────────────────────────────────────
class _RiskCard extends StatelessWidget {
  final double score;
  final Animation<double> pulse;
  const _RiskCard({required this.score, required this.pulse});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: T.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: T.border),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '🎯  Risk Score | درجة الخطر',
          style: TextStyle(color: T.txtSub, fontSize: 11),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: pulse,
          builder: (_, __) => Text(
            score.toStringAsFixed(1),
            style: TextStyle(
              color: Color.lerp(T.orange, T.red, pulse.value),
              fontSize: 42,
              fontWeight: FontWeight.bold,
              height: 1,
            ),
          ),
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: score / 100,
            backgroundColor: T.border,
            valueColor: AlwaysStoppedAnimation(score > 40 ? T.red : T.orange),
            minHeight: 4,
          ),
        ),
      ],
    ),
  );
}

// ─── Priority Card ────────────────────────────────────────────────────────────
class _PriorityCard extends StatelessWidget {
  final SensorData sensor;
  const _PriorityCard({required this.sensor});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: T.card,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: sensor.priorityColor.withOpacity(0.35)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: sensor.priorityColor,
              size: 13,
            ),
            const SizedBox(width: 5),
            Text(
              'Priority | الأولوية',
              style: const TextStyle(color: T.txtSub, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          sensor.priority,
          style: TextStyle(
            color: sensor.priorityColor,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: sensor.priorityColor.withOpacity(0.12),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: sensor.priorityColor.withOpacity(0.35)),
          ),
          child: Text(
            sensor.priority == 'CRITICAL'
                ? 'Act immediately'
                : 'Monitor closely',
            style: TextStyle(
              color: sensor.priorityColor,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

// ─── Section Header ───────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String icon, en, ar;
  const _SectionHeader({
    required this.icon,
    required this.en,
    required this.ar,
  });
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(icon, style: const TextStyle(fontSize: 14)),
      const SizedBox(width: 6),
      Expanded(
        child: Text(
          en,
          style: const TextStyle(
            color: T.txt,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
      const SizedBox(width: 6),
      Text('| $ar', style: const TextStyle(color: T.txtSub, fontSize: 11)),
    ],
  );
}

// ─── Sensor Chip ──────────────────────────────────────────────────────────────
class _SensorChip extends StatelessWidget {
  final String emoji, label, value;
  final Color color;
  const _SensorChip({
    required this.emoji,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(
      color: color.withOpacity(0.07),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.25)),
    ),
    child: Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        FittedBox(
          child: Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}

// ─── Insight Card ─────────────────────────────────────────────────────────────
class _InsightCard extends StatelessWidget {
  final String insight;
  final bool isSafe;
  const _InsightCard({required this.insight, required this.isSafe});

  @override
  Widget build(BuildContext context) {
    final bool isAllClear = isSafe;
    final parts = insight.split('|');
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAllClear ? T.teal.withOpacity(0.07) : T.red.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: (isAllClear ? T.teal : T.red).withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(isAllClear ? '✅' : '🤖', style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 6),
              Text(
                isAllClear ? 'Systems Secured | الأنظمة مؤمنة' : 'AI Insight',
                style: TextStyle(
                  color: isAllClear ? T.teal : T.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (isAllClear)
            const Text(
              'All safety parameters are within normal range. No immediate action required. | جميع معايير السلامة ضمن النطاق الطبيعي. لا توجد إجراءات فورية مطلوبة.',
              style: TextStyle(color: T.txt, fontSize: 13, height: 1.6),
            )
          else if (parts.length >= 2) ...[
            Text(
              parts[0].trim(),
              style: const TextStyle(color: T.txt, fontSize: 13, height: 1.6),
            ),
            const SizedBox(height: 6),
            Container(height: 1, color: T.border),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                parts[1].trim(),
                style: const TextStyle(
                  color: T.txtSub,
                  fontSize: 12,
                  height: 1.6,
                  fontStyle: FontStyle.italic,
                ),
                textDirection: TextDirection.rtl,
              ),
            ),
          ] else
            Text(
              insight,
              style: const TextStyle(color: T.txt, fontSize: 13, height: 1.6),
            ),
        ],
      ),
    );
  }
}

// ─── Problem Card ─────────────────────────────────────────────────────────────
class _ProblemCard extends StatelessWidget {
  final Problem problem;
  final void Function(int) onToggle;
  const _ProblemCard({required this.problem, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final hc = problem.isCritical ? T.red : T.orange;
    return Container(
      decoration: BoxDecoration(
        color: T.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: hc.withOpacity(0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: hc.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  problem.isCritical
                      ? Icons.dangerous_rounded
                      : Icons.warning_rounded,
                  color: hc,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        problem.titleEn,
                        style: TextStyle(
                          color: hc,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        problem.titleAr,
                        style: TextStyle(
                          color: hc.withOpacity(0.7),
                          fontSize: 11,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
                if (problem.isCritical)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: T.red.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: T.red.withOpacity(0.5)),
                    ),
                    child: const Text(
                      '⚠ CRITICAL',
                      style: TextStyle(
                        color: T.red,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: T.teal,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: const Icon(Icons.check, size: 11, color: Colors.black),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Action | الإجراء',
                  style: TextStyle(
                    color: T.teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          ...problem.actions.asMap().entries.map((e) {
            final i = e.key;
            final a = e.value;
            return GestureDetector(
              onTap: () => onToggle(i),
              child: Container(
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: a.done ? T.teal.withOpacity(0.1) : T.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: a.done ? T.teal.withOpacity(0.4) : T.border,
                  ),
                ),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: a.done ? T.teal : T.border,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: a.done
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.black,
                            )
                          : Center(
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  color: T.txtSub,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.en,
                            style: TextStyle(
                              color: a.done ? T.teal : T.txt,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              decoration: a.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          Text(
                            a.ar,
                            style: TextStyle(
                              color: a.done
                                  ? T.teal.withOpacity(0.6)
                                  : T.txtSub,
                              fontSize: 11,
                            ),
                            textDirection: TextDirection.rtl,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

// ─── Sensors Panel (Bottom Sheet) ─────────────────────────────────────────────
class _SensorsPanel extends StatefulWidget {
  final SensorData sensor;
  final VoidCallback onChanged;
  const _SensorsPanel({required this.sensor, required this.onChanged});
  @override
  State<_SensorsPanel> createState() => _SensorsPanelState();
}

class _SensorsPanelState extends State<_SensorsPanel> {
  void _up(void Function() fn) {
    setState(fn);
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, ctrl) => Container(
        decoration: const BoxDecoration(
          color: T.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(top: BorderSide(color: T.border)),
        ),
        child: ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: T.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Row(
              children: const [
                Text('⚙️', style: TextStyle(fontSize: 17)),
                SizedBox(width: 8),
                Text(
                  'Sensor Controls',
                  style: TextStyle(
                    color: T.txt,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  '| ضبط المستشعرات',
                  style: TextStyle(color: T.txtSub, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Drag sliders to adjust readings',
              style: TextStyle(color: T.txtMuted, fontSize: 11),
            ),
            const SizedBox(height: 20),
            _SensorSlider(
              label: 'HF Concentration',
              labelAr: 'تركيز HF',
              value: widget.sensor.hf,
              min: 0,
              max: 10,
              unit: 'ppm',
              color: T.red,
              onChanged: (v) => _up(() => widget.sensor.hf = v),
            ),
            _SensorSlider(
              label: 'SO2 Level',
              labelAr: 'مستوى SO2',
              value: widget.sensor.so2,
              min: 0,
              max: 20,
              unit: 'ppm',
              color: T.yellow,
              onChanged: (v) => _up(() => widget.sensor.so2 = v),
            ),
            _SensorSlider(
              label: 'Temperature',
              labelAr: 'درجة الحرارة',
              value: widget.sensor.temp,
              min: 0,
              max: 100,
              unit: '°C',
              color: T.teal,
              onChanged: (v) => _up(() => widget.sensor.temp = v),
            ),
            _SensorSlider(
              label: 'Dust Level',
              labelAr: 'مستوى الغبار',
              value: widget.sensor.dustLevel,
              min: 0,
              max: 100,
              unit: 'mg/m³',
              color: T.txt,
              onChanged: (v) => _up(() => widget.sensor.dustLevel = v),
            ),
            _SensorSlider(
              label: 'Humidity',
              labelAr: 'الرطوبة',
              value: widget.sensor.humidity,
              min: 0,
              max: 100,
              unit: '%',
              color: T.blue,
              onChanged: (v) => _up(() => widget.sensor.humidity = v),
            ),
            _SensorSlider(
              label: 'Pressure',
              labelAr: 'الضغط',
              value: widget.sensor.pressure,
              min: 0,
              max: 20,
              unit: ' bar',
              color: T.orange,
              onChanged: (v) => _up(() => widget.sensor.pressure = v),
            ),
            _SensorSlider(
              label: 'Worker Compliance',
              labelAr: 'امتثال العمال',
              value: widget.sensor.compliance,
              min: 0,
              max: 100,
              unit: '%',
              color: T.teal,
              onChanged: (v) => _up(() => widget.sensor.compliance = v),
            ),
            _SensorSlider(
              label: 'Incidents Count',
              labelAr: 'عدد الحوادث',
              value: widget.sensor.incidents.toDouble(),
              min: 0,
              max: 20,
              unit: '',
              color: T.red,
              onChanged: (v) => _up(() => widget.sensor.incidents = v.round()),
            ),
            _SensorSlider(
              label: 'Corrosion Index',
              labelAr: 'مؤشر التآكل',
              value: widget.sensor.corrosion,
              min: 0,
              max: 2,
              unit: '',
              color: T.orange,
              onChanged: (v) => _up(() => widget.sensor.corrosion = v),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 50,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  backgroundColor: T.teal.withOpacity(0.1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: T.teal),
                  ),
                ),
                child: const Text(
                  'Done | تم',
                  style: TextStyle(
                    color: T.teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Sensor Slider Row ────────────────────────────────────────────────────────
class _SensorSlider extends StatelessWidget {
  final String label, labelAr, unit;
  final double value, min, max;
  final Color color;
  final ValueChanged<double> onChanged;
  const _SensorSlider({
    required this.label,
    required this.labelAr,
    required this.unit,
    required this.value,
    required this.min,
    required this.max,
    required this.color,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Text(
              '${value.toStringAsFixed(value >= 10 ? 0 : 1)}$unit',
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(labelAr, style: const TextStyle(color: T.txtMuted, fontSize: 10)),
        const SizedBox(height: 4),
        SliderTheme(
          data: SliderThemeData(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            activeTrackColor: color,
            inactiveTrackColor: T.border,
            thumbColor: color,
            overlayColor: color.withOpacity(0.15),
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}