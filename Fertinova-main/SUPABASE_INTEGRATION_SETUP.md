# Supabase Integration Setup Guide

## Step 1: Install Supabase Flutter Package

Add Supabase to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  supabase_flutter: ^1.10.0
  # ... other dependencies
```

Then run:
```bash
flutter pub get
```

---

## Step 2: Set Up Supabase Project

1. Go to [supabase.com](https://supabase.com)
2. Create a new project or select existing one
3. Get your credentials:
   - **Project URL**: `https://[PROJECT-ID].supabase.co`
   - **Anon Key**: Found in Settings > API

---

## Step 3: Create Tables in Supabase

1. Go to your Supabase dashboard
2. Open **SQL Editor**
3. Create a new query
4. Copy and paste the entire content from `supabase_schema_setup.sql`
5. Click **Run**

---

## Step 4: Initialize Supabase in main.dart

Update your `main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://YOUR_PROJECT_ID.supabase.co',
    anonKey: 'YOUR_ANON_KEY',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Safety Monitor',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}
```

---

## Step 5: Update API_service.dart to Use Supabase

Modify your existing `API_service.dart` to save data to Supabase:

```dart
import 'supabase_service.dart';

class ApiService {
  static const String baseUrl = "http://127.0.0.1:8050";

  static Future<AnalysisResult> analyze({
    required double hfConcentration,
    required double so2Level,
    required double temperature,
    required double pressure,
    required double workerCompliance,
    required double incidentsCount,
    required double corrosionIndex,
    required double dustLevel,
    required double humidity,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/analyze"),
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "sensor_data": {
            "hf_concentration": hfConcentration,
            "so2_level": so2Level,
            "temperature": temperature,
            "pressure": pressure,
            "worker_compliance": workerCompliance,
            "incidents_count": incidentsCount.toInt(),
            "corrosion_index": corrosionIndex,
            "dust_level": dustLevel,
            "humidity": humidity,
          }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final result = AnalysisResult.fromJson(data);

        // ✅ NEW: Save to Supabase
        try {
          await SupabaseService.saveAnalysisRecord(
            hfConcentration: hfConcentration,
            so2Level: so2Level,
            temperature: temperature,
            pressure: pressure,
            workerCompliance: workerCompliance,
            incidentsCount: incidentsCount.toInt(),
            corrosionIndex: corrosionIndex,
            dustLevel: dustLevel,
            humidity: humidity,
            riskScore: result.riskScore,
            prediction: result.prediction,
            trend: result.trend,
            trendIcon: result.trendIcon,
            anomaly: result.anomaly,
            anomalyStatus: result.anomalyStatus,
            projectedRisk: result.projectedRisk,
            forecastWindow: result.forecastWindow,
            explanations: result.explanations,
            priority: result.priority,
            recommendations: result.recommendations,
          );
        } catch (e) {
          print('Warning: Failed to save to Supabase: $e');
          // Continue anyway - local operation succeeded
        }

        return result;
      } else {
        throw Exception('Failed to analyze: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  // Similarly update getHistory(), getAlerts(), etc.
  static Future<List<HistoryItem>> getHistory({int limit = 50}) async {
    try {
      // First try to get from Supabase
      final records = await SupabaseService.getAnalysisRecords(limit: limit);
      
      if (records.isNotEmpty) {
        return records
            .map((r) => HistoryItem(
              timestamp: r['created_at'] ?? '',
              hfConcentration: (r['hf_concentration'] ?? 0).toDouble(),
              so2Level: (r['so2_level'] ?? 0).toDouble(),
              temperature: (r['temperature'] ?? 0).toDouble(),
              pressure: (r['pressure'] ?? 0).toDouble(),
              workerCompliance: (r['worker_compliance'] ?? 0).toDouble(),
              incidentsCount: (r['incidents_count'] ?? 0).toDouble(),
              corrosionIndex: (r['corrosion_index'] ?? 0).toDouble(),
              dustLevel: (r['dust_level'] ?? 0).toDouble(),
              humidity: (r['humidity'] ?? 0).toDouble(),
              riskScore: (r['risk_score'] ?? 0).toDouble(),
              priority: r['priority'] ?? 'UNKNOWN',
              recommendations: List<String>.from(r['recommendations'] ?? []),
            ))
            .toList();
      }

      // Fallback to API
      final response = await http.get(
        Uri.parse("$baseUrl/history?limit=$limit"),
        headers: {"Accept": "application/json"},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final recordsList = data['records'] as List;
        return recordsList.map((r) => HistoryItem.fromJson(r)).toList();
      } else {
        throw Exception('Failed to fetch history: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }
}
```

---

## Step 6: Usage Examples

### Example 1: Handle Alerts with Supabase

```dart
// Create alert when risk is high
if (result.riskScore > 0.7) {
  await SupabaseService.createAlert(
    alertType: 'HIGH_RISK_DETECTED',
    message: 'Risk score is ${result.riskScore}. ${result.explanations}',
    arabicMessage: 'تنذير عالي - اتخذ احتياطات السلامة',
    priority: result.priority,
    isCritical: result.priority == 'CRITICAL',
  );
  
  // Play alert sound
  await AlertAudioService.speakAlert(
    'تنذير عالي - اتخذ احتياطات السلامة',
    result.priority,
  );
}
```

### Example 2: Subscribe to Real-Time Alerts

```dart
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardScreen extends StatefulWidget {
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late RealtimeChannel _channel;

  @override
  void initState() {
    super.initState();
    _subscribeToAlerts();
  }

  void _subscribeToAlerts() {
    _channel = SupabaseService.subscribeToAlerts(
      facilityId: 'YOUR_FACILITY_ID', // Get from user context
      onAlert: (alert) {
        print('New alert: ${alert['message']}');
        
        // Update UI
        setState(() {
          // Add alert to your list
        });

        // Play sound
        AlertAudioService.speakAlert(
          alert['arabic_message'] ?? '',
          alert['priority'],
        );
      },
    );
  }

  @override
  void dispose() {
    _channel.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Center(
        child: Text('Real-time monitoring active'),
      ),
    );
  }
}
```

### Example 3: Get Statistics

```dart
Future<void> loadStatistics() async {
  try {
    final stats = await SupabaseService.getStatistics(
      facilityId: 'YOUR_FACILITY_ID',
      periodType: 'DAILY',
    );

    if (stats != null) {
      print('Total Analyses: ${stats['total_analyses']}');
      print('Average Risk: ${stats['average_risk']}');
      print('Critical Alerts: ${stats['critical_count']}');
    }
  } catch (e) {
    print('Error loading statistics: $e');
  }
}
```

### Example 4: Get Critical Alerts

```dart
Future<void> loadCriticalAlerts() async {
  try {
    final alerts = await SupabaseService.getCriticalAlerts(
      facilityId: 'YOUR_FACILITY_ID',
    );

    print('Found ${alerts.length} critical alerts');
    
    for (var alert in alerts) {
      print('Alert: ${alert['message']}');
      print('Priority: ${alert['priority']}');
      print('Created: ${alert['created_at']}');
    }
  } catch (e) {
    print('Error loading alerts: $e');
  }
}
```

---

## Step 7: Environment Configuration (Recommended)

Create a `.env` file in your project root:

```
SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co
SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

Add to `pubspec.yaml`:

```yaml
dev_dependencies:
  flutter_dotenv: ^5.0.2
```

Update `main.dart`:

```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  await dotenv.load();
  
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  runApp(const MyApp());
}
```

---

## Step 8: Enable Row-Level Security (RLS)

For multi-user safety, enable RLS policies in Supabase:

1. Go to **Authentication** > **Policies**
2. Enable RLS on tables you want to protect
3. Create policies for your use case

Example policy: Users can only see data from their facility

```sql
CREATE POLICY "users_facility_isolation" ON analysis_records
  FOR SELECT USING (
    facility_id IN (
      SELECT facility_id FROM users WHERE id = auth.uid()
    )
  );
```

---

## Step 9: Testing

Test your setup:

```dart
Future<void> testSupabaseConnection() async {
  try {
    // Test write
    await SupabaseService.saveAnalysisRecord(
      hfConcentration: 10.5,
      so2Level: 15.2,
      temperature: 25.0,
      pressure: 1013.25,
      workerCompliance: 0.95,
      incidentsCount: 0,
      corrosionIndex: 0.5,
      dustLevel: 2.1,
      humidity: 60.0,
      riskScore: 0.3,
      prediction: 'SAFE',
      trend: 'STABLE',
      trendIcon: '→',
      anomaly: false,
      anomalyStatus: 'NORMAL',
      projectedRisk: 0.3,
      forecastWindow: 15,
      explanations: 'Test record - all parameters nominal',
      priority: 'LOW',
      recommendations: ['Continue normal monitoring'],
    );

    print('✅ Test record saved successfully!');

    // Test read
    final records = await SupabaseService.getAnalysisRecords(limit: 5);
    print('✅ Retrieved ${records.length} records');

  } catch (e) {
    print('❌ Error: $e');
  }
}
```

---

## Troubleshooting

### Issue: "PostgreSQL error: new row violates row-level security policy"
**Solution**: Make sure RLS policies allow the operation, or temporarily disable RLS for testing.

### Issue: "Failed to initialize Supabase"
**Solution**: Check your URL and Anon Key are correct.

### Issue: "No user found"
**Solution**: Either sign in a user first, or use Supabase's Anonymous sign-in.

---

## Security Best Practices

1. **Never commit secrets** - Use `.env` file and add to `.gitignore`
2. **Enable RLS** - Restrict database access by user/facility
3. **Use HTTPS only** - Supabase uses HTTPS by default
4. **Rotate keys regularly** - Check Supabase Settings > API
5. **Audit logs** - Review `audit_logs` table regularly

---

## Next Steps

1. ✅ Run the SQL schema setup
2. ✅ Initialize Supabase in main.dart
3. ✅ Update API_service.dart to save to Supabase
4. ✅ Implement real-time subscriptions for alerts
5. ✅ Test with sample data
6. ✅ Deploy to production with proper RLS policies

---

## Support Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Guide](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Flutter Best Practices](https://flutter.dev/docs/testing/best-practices)
