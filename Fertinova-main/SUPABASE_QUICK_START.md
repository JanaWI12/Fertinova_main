# Supabase Integration - Quick Start Checklist

## 📋 Phase 1: Preparation (15 min)

- [ ] Read `SUPABASE_SCHEMA_ANALYSIS.md` for overview
- [ ] Review `SUPABASE_SCHEMA_VISUAL_GUIDE.md` to understand data structure
- [ ] Create Supabase account at [supabase.com](https://supabase.com)
- [ ] Create new Supabase project

## 🗄️ Phase 2: Database Setup (10 min)

- [ ] Get your Supabase credentials:
  - [ ] Project URL: `https://[PROJECT-ID].supabase.co`
  - [ ] Anon Key: (from Settings > API)
- [ ] Copy SQL from `supabase_schema_setup.sql`
- [ ] Go to Supabase Dashboard > SQL Editor
- [ ] Create new query and paste SQL
- [ ] Click **Run**
- [ ] Verify 10 tables are created:
  - [ ] facilities
  - [ ] users
  - [ ] analysis_records
  - [ ] alerts
  - [ ] safety_protocols
  - [ ] statistics
  - [ ] system_health
  - [ ] audit_logs
  - [ ] shifts
  - [ ] shift_assignments

## 📦 Phase 3: Flutter Setup (20 min)

### Add Dependencies
- [ ] Open `pubspec.yaml`
- [ ] Add package:
  ```yaml
  supabase_flutter: ^1.10.0
  flutter_dotenv: ^5.0.2  # For environment variables
  ```
- [ ] Run `flutter pub get`

### Configuration
- [ ] Create `.env` file in project root:
  ```
  SUPABASE_URL=https://YOUR_PROJECT_ID.supabase.co
  SUPABASE_ANON_KEY=YOUR_ANON_KEY
  ```
- [ ] Add to `.gitignore`:
  ```
  .env
  ```

### Initialize Supabase
- [ ] Update `lib/main.dart`:
  ```dart
  import 'package:flutter_dotenv/flutter_dotenv.dart';
  import 'package:supabase_flutter/supabase_flutter.dart';

  void main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await dotenv.load();
    
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );

    runApp(const MyApp());
  }
  ```

## 🔧 Phase 4: Integration (30 min)

### Copy Service File
- [ ] `supabase_service.dart` is already created in `lib/AI/`
- [ ] No changes needed (ready to use)

### Update API Service
- [ ] Open `lib/AI/API_service.dart`
- [ ] Add import:
  ```dart
  import 'supabase_service.dart';
  ```
- [ ] After getting analysis result from API, save to Supabase:
  ```dart
  // Save to Supabase
  await SupabaseService.saveAnalysisRecord(
    hfConcentration: hfConcentration,
    so2Level: so2Level,
    // ... rest of parameters
  );
  ```

### Update Screens
- [ ] For DashboardScreen: Subscribe to real-time alerts
- [ ] For ReportsScreen: Use `SupabaseService.getAnalysisRecords()`
- [ ] For AlertsScreen: Use `SupabaseService.getUnacknowledgedAlerts()`

## 🧪 Phase 5: Testing (15 min)

### Test Database Connection
```dart
Future<void> testSupabaseConnection() async {
  try {
    // Test write
    final id = await SupabaseService.saveAnalysisRecord(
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
      explanations: 'Test record',
      priority: 'LOW',
      recommendations: [],
    );
    print('✅ Record saved: $id');

    // Test read
    final records = await SupabaseService.getAnalysisRecords(limit: 5);
    print('✅ Retrieved ${records.length} records');

    // Test alert creation
    final alertId = await SupabaseService.createAlert(
      alertType: 'TEST',
      message: 'This is a test alert',
      arabicMessage: 'هذا تنبيه اختباري',
      priority: 'LOW',
      isCritical: false,
    );
    print('✅ Alert created: $alertId');

  } catch (e) {
    print('❌ Error: $e');
  }
}
```

- [ ] Create test button in app
- [ ] Run test and verify console output
- [ ] Check Supabase dashboard - see new records in tables

### Test Real-Time Subscriptions
- [ ] Open 2 instances of your app
- [ ] Create alert in one instance
- [ ] Verify other instance receives notification in real-time

## 🔐 Phase 6: Security (20 min)

### Enable Row-Level Security (RLS)
- [ ] Go to Supabase Dashboard > Authentication > Policies
- [ ] Enable RLS on tables:
  - [ ] analysis_records
  - [ ] alerts
  - [ ] users
  - [ ] statistics
- [ ] Create policies (basic template provided in schema)

### User Authentication
- [ ] Set up user signup/login (or use Supabase auth)
- [ ] Each user should have `user_id` in their requests

## 📱 Phase 7: Dashboard Updates (45 min)

### Update Dashboard Screen
- [ ] [ ] Display real-time analysis records
- [ ] Replace local storage with Supabase queries
- [ ] Implement real-time subscriptions for alerts

```dart
// Example: Subscribe to alerts
void _setupAlertSubscription() {
  final channel = SupabaseService.subscribeToAlerts(
    facilityId: userFacilityId,
    onAlert: (alert) {
      // Show notification
      // Play sound
      // Update UI
    },
  );
}
```

### Update Reports Screen
- [ ] Display historical data from `analysis_records` table
- [ ] Add filters: date range, priority, facility
- [ ] Implement statistics dashboard

```dart
// Example: Get historical data
Future<void> loadReports() async {
  final records = await SupabaseService.getAnalysisRecords(
    facilityId: selectedFacility,
    limit: 100,
    orderBy: 'created_at',
    ascending: false,
  );
  
  // Display on dashboard
}
```

### Add Statistics Widget
- [ ] Fetch from `statistics` table
- [ ] Show: total analyses, avg risk, critical count
- [ ] Update hourly/daily

```dart
// Example: Get statistics
Future<void> loadStatistics() async {
  final stats = await SupabaseService.getStatistics(
    facilityId: selectedFacility,
    periodType: 'DAILY',
  );
  
  // Build chart
}
```

## 📊 Phase 8: Features Implementation (varies)

### Feature: Real-Time Alerts
- [ ] Subscribe to alerts on dashboard
- [ ] Play audio alerts
- [ ] Show toasts/notifications
- [ ] Mark alerts as acknowledged

### Feature: Historical Analysis
- [ ] Query `analysis_records` by date range
- [ ] Group by priority/trend
- [ ] Generate charts

### Feature: Statistics & Reporting
- [ ] Query `statistics` table
- [ ] Calculate trends
- [ ] Export to PDF (optional)

### Feature: Audit Trail
- [ ] Log all important actions
- [ ] Track alert acknowledgments
- [ ] Track protocol updates

```dart
// Example: Log action
await SupabaseService.logAuditAction(
  action: 'ALERT_ACKNOWLEDGED',
  entityType: 'ALERT',
  entityId: alertId,
  newValues: {'is_acknowledged': true},
);
```

## 🚀 Phase 9: Deployment (30 min)

### Pre-Deployment
- [ ] Remove test code
- [ ] Verify all error handling
- [ ] Test on physical device
- [ ] Check network connectivity handling

### Production Setup
- [ ] Update environment variables for production
- [ ] Enable RLS policies
- [ ] Set up automated backups in Supabase
- [ ] Configure rate limiting

### Monitoring
- [ ] Set up Supabase monitoring dashboard
- [ ] Monitor database performance
- [ ] Set up error logging

## ✅ Final Checklist

- [ ] All 10 tables created in Supabase
- [ ] Supabase credentials saved in `.env`
- [ ] `supabase_flutter` package installed
- [ ] `main.dart` initialized with Supabase
- [ ] `supabase_service.dart` in `lib/AI/`
- [ ] Test saves data successfully
- [ ] Test retrieves data successfully
- [ ] Real-time subscriptions working
- [ ] RLS policies enabled
- [ ] Dashboard updated with Supabase queries
- [ ] Error handling implemented
- [ ] Network connectivity handled
- [ ] Performance optimized
- [ ] Ready for production

## 📚 Resource Files

You now have these documentation files:

1. **SUPABASE_SCHEMA_ANALYSIS.md**
   - Overview of data structures
   - Recommended table schemas
   - Relationships diagram

2. **supabase_schema_setup.sql**
   - Ready-to-run SQL script
   - Creates all 10 tables
   - Includes indexes and RLS setup

3. **SUPABASE_INTEGRATION_SETUP.md**
   - Step-by-step setup guide
   - Code examples
   - Troubleshooting section

4. **SUPABASE_SCHEMA_VISUAL_GUIDE.md**
   - Visual diagrams
   - Data flow architecture
   - Query examples
   - Performance tips

5. **supabase_service.dart**
   - Complete service class
   - All CRUD operations
   - Real-time subscriptions
   - Ready to use!

## 🆘 Troubleshooting Quick Links

| Error | Solution |
|-------|----------|
| "new row violates row-level security" | Disable RLS for testing or adjust policies |
| "Failed to initialize Supabase" | Check URL and Anon Key in `.env` |
| "No user found" | Sign in user or use anonymous auth |
| "Connection timeout" | Check internet connection and Supabase status |
| "Table not found" | Verify SQL setup completed successfully |
| "Foreign key constraint" | Ensure referenced records exist first |

## 📞 Support & Next Steps

1. **If stuck**: Check `SUPABASE_INTEGRATION_SETUP.md` troubleshooting section
2. **For docs**: Read [Supabase Flutter Docs](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
3. **For examples**: Check example code in `SUPABASE_INTEGRATION_SETUP.md`
4. **For performance**: Read `SUPABASE_SCHEMA_VISUAL_GUIDE.md` optimization section

---

## ⏱️ Estimated Total Time: 2-3 hours

- Phase 1: 15 min
- Phase 2: 10 min
- Phase 3: 20 min
- Phase 4: 30 min
- Phase 5: 15 min
- Phase 6: 20 min
- Phase 7: 45 min
- Phase 8: 30 min (varies by features)
- Phase 9: 30 min

**Total: ~215 minutes (3.5 hours)**

Good luck! 🚀
