# Supabase Schema Visual Guide

## Database Relationships Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         SUPABASE DATABASE SCHEMA                             │
└─────────────────────────────────────────────────────────────────────────────┘

                    ┌──────────────────────┐
                    │     FACILITIES       │
                    ├──────────────────────┤
                    │ id (UUID)            │
                    │ name                 │
                    │ location             │
                    │ risk_threshold       │
                    │ is_active            │
                    └──────────────────────┘
                            │
                            │ (1:N)
                ┌───────────┴────────────┬──────────────────┐
                │                        │                  │
        ┌───────▼──────┐      ┌──────────▼────┐     ┌──────▼──────────────┐
        │    USERS     │      │ANALYSIS_      │     │  SAFETY_PROTOCOLS  │
        ├──────────────┤      │RECORDS        │     ├────────────────────┤
        │ id (UUID)    │      ├───────────────┤     │ id (UUID)          │
        │ email        │      │ id (UUID)     │     │ action             │
        │ full_name    │      │ created_at    │     │ arabic_action      │
        │ role         │      │ hf_conc...    │     │ priority           │
        │ facility_id  │      │ so2_level     │     │ category           │
        │ is_active    │      │ temperature   │     │ status             │
        └──────┬───────┘      │ ...           │     └────────────────────┘
               │              │ risk_score    │
               │              │ prediction    │
               │ (1:N)        │ trend         │
               │              │ anomaly       │
               │              │ priority      │     ┌──────────────────┐
               │              │ explanation.. │     │     ALERTS       │
               │              │ recommend...  │─────┼──────────────────┤
               │              │ user_id       │(1:N)│ id (UUID)        │
               │              │ facility_id   │     │ created_at       │
               │              │ shift_id      │     │ alert_type       │
               │              └───────────────┘     │ message          │
               │                                     │ arabic_message   │
               └─────────────────┬───────────────────┼ priority         │
                                 │                   │ is_critical      │
                                 │                   │ is_acknowledged  │
                                 │                   │ analysis_id      │
                                 │                   │ user_id          │
                                 │                   │ facility_id      │
                                 └─────────────────►└──────────────────┘

                    ┌──────────────────────┐
                    │   STATISTICS         │
                    ├──────────────────────┤
                    │ id (UUID)            │
                    │ total_analyses       │
                    │ average_risk         │
                    │ critical_count       │
                    │ high_count           │
                    │ medium_count         │
                    │ low_count            │
                    │ max_risk             │
                    │ min_risk             │
                    │ facility_id          │
                    │ period_type          │
                    └──────────────────────┘

        ┌──────────────────────┐  ┌──────────────────┐  ┌───────────────────┐
        │  SYSTEM_HEALTH       │  │  AUDIT_LOGS      │  │  SHIFT_ASSIGNMENTS│
        ├──────────────────────┤  ├──────────────────┤  ├───────────────────┤
        │ id (UUID)            │  │ id (UUID)        │  │ id (UUID)         │
        │ created_at           │  │ action           │  │ user_id           │
        │ status               │  │ entity_type      │  │ shift_id          │
        │ version              │  │ entity_id        │  │ assignment_date   │
        │ response_time_ms     │  │ old_values       │  │ is_completed      │
        │ details (JSON)       │  │ new_values       │  └───────────────────┘
        └──────────────────────┘  │ user_id          │
                                  │ facility_id      │
                                  │ notes            │
                                  └──────────────────┘
```

---

## Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                              DATA FLOW ARCHITECTURE                          │
└─────────────────────────────────────────────────────────────────────────────┘

                    ┌──────────────────────────┐
                    │   FLUTTER MOBILE APP     │
                    │  (Firtinova Dashboard)   │
                    └───────────┬──────────────┘
                                │
                    ┌───────────▼──────────────┐
                    │   API_SERVICE.dart       │
                    │  (Local API calls)       │
                    └───────────┬──────────────┘
                                │
                ┌───────────────┼───────────────┐
                │               │               │
        ┌───────▼──────┐   ┌────▼─────┐   ┌───▼──────────┐
        │   Python     │   │ Supabase  │   │ Local Cache  │
        │ Backend      │   │ Service   │   │ (Optional)   │
        │ (REST API)   │   │ (Real-DB) │   │              │
        └───────┬──────┘   └────┬─────┘   └───┬──────────┘
                │                │            │
                │         ┌──────▼─────────┐  │
                │         │  SUPABASE      │◄─┘
                │         │  Database      │
                │         └────────────────┘
                │
        ┌───────▼──────────────────────────────┐
        │         SENSOR DATA INPUT            │
        │  (HF, SO2, Temp, Pressure, etc.)     │
        └───────┬──────────────────────────────┘
                │
        ┌───────▼──────────────────────────────┐
        │    ANALYSIS & PREDICTIONS            │
        │  (Risk Score, Anomaly Detection)     │
        └───────┬──────────────────────────────┘
                │
        ┌───────▼──────────────────────────────┐
        │       STORE IN SUPABASE              │
        │                                      │
        │  • analysis_records                  │
        │  • alerts                            │
        │  • statistics                        │
        │  • audit_logs                        │
        └───────┬──────────────────────────────┘
                │
        ┌───────▼──────────────────────────────┐
        │    REAL-TIME SUBSCRIPTIONS           │
        │                                      │
        │  • Alert notifications               │
        │  • Analysis updates                  │
        └───────┬──────────────────────────────┘
                │
        ┌───────▼──────────────────────────────┐
        │    DISPLAY ON DASHBOARD              │
        │                                      │
        │  • Current Risk Level                │
        │  • Active Alerts                     │
        │  • Historical Trends                 │
        │  • Safety Recommendations            │
        └──────────────────────────────────────┘
```

---

## Table Schemas at a Glance

### ANALYSIS_RECORDS (Main Data Storage)
```
Input: Sensor Data
┌────────────────────┐
│ HF Concentration   │
│ SO2 Level          │
│ Temperature        │
│ Pressure           │
│ Worker Compliance  │
│ Incidents Count    │
│ Corrosion Index    │
│ Dust Level         │
│ Humidity           │
└────────────────────┘
           │
           ▼
    [Python ML Model]
           │
           ▼
Output: Analysis Results
┌────────────────────┐
│ Risk Score         │
│ Prediction         │
│ Trend              │
│ Anomaly Detected   │
│ Priority Level     │
│ Explanations       │
│ Recommendations    │
└────────────────────┘
           │
           ▼
    [Saved to Supabase]
```

---

### ALERTS (Real-Time Notifications)
```
Trigger Conditions:
├─ Risk Score > Threshold
├─ Anomaly Detected
├─ CRITICAL Priority
└─ High Incidents Count
           │
           ▼
    [Create Alert Record]
           │
    ┌──────┴──────────┐
    │                 │
    ▼                 ▼
 [Audio Alert]   [Dashboard Alert]
 (Play Sound)    (Real-time Update)
 (Arabic TTS)    (Email/Notification)
```

---

### STATISTICS (Aggregation)
```
Time Period: Hourly, Daily, Weekly, Monthly
           │
           ▼
    [Calculate Stats]
           │
    ┌──────┴──────────────────┬──────────────┐
    │                          │              │
    ▼                          ▼              ▼
Total Analyses    Risk Metrics       Priority Breakdown
├─ Count          ├─ Average        ├─ Critical Count
├─ Date Range     ├─ Max            ├─ High Count
│                 ├─ Min            ├─ Medium Count
│                 └─ Median         └─ Low Count
│
└─► [Stored for Dashboard Charts]
```

---

## Priority Levels & Risk Thresholds

```
┌─────────────┬──────────────┬────────────┬─────────────────────┐
│ Priority    │ Risk Score   │ Color      │ Action              │
├─────────────┼──────────────┼────────────┼─────────────────────┤
│ CRITICAL    │ >= 0.9       │ 🔴 Red     │ Immediate action    │
│             │              │            │ Evacuate if needed  │
├─────────────┼──────────────┼────────────┼─────────────────────┤
│ HIGH        │ 0.7 - 0.89   │ 🟠 Orange  │ Enhanced monitoring │
│             │              │            │ Protective gear     │
├─────────────┼──────────────┼────────────┼─────────────────────┤
│ MEDIUM      │ 0.4 - 0.69   │ 🟡 Yellow  │ Continue monitoring │
│             │              │            │ Adjust parameters   │
├─────────────┼──────────────┼────────────┼─────────────────────┤
│ LOW         │ < 0.4        │ 🟢 Green   │ Normal operations   │
│             │              │            │ Routine checks      │
└─────────────┴──────────────┴────────────┴─────────────────────┘
```

---

## Data Retention Policy (Recommended)

```
┌─────────────────┬──────────────┬────────────────────┐
│ Table           │ Retention    │ Archive            │
├─────────────────┼──────────────┼────────────────────┤
│ analysis_records│ 2 years      │ Export to S3/Cloud │
│ alerts          │ 1 year       │ Archive by quarter │
│ statistics      │ 3 years      │ Keep indefinitely  │
│ audit_logs      │ 7 years      │ Legal requirement  │
│ system_health   │ 30 days      │ Rollover daily     │
└─────────────────┴──────────────┴────────────────────┘
```

---

## Example Query Patterns

### Get High-Risk Records from Last Hour
```sql
SELECT * FROM analysis_records
WHERE facility_id = 'facility-123'
  AND created_at > NOW() - INTERVAL '1 hour'
  AND risk_score >= 0.7
ORDER BY risk_score DESC;
```

### Get Critical Alerts for Today
```sql
SELECT * FROM alerts
WHERE facility_id = 'facility-123'
  AND DATE(created_at) = CURRENT_DATE
  AND priority = 'CRITICAL'
  AND is_acknowledged = false;
```

### Get Daily Statistics
```sql
SELECT 
  DATE(created_at) as date,
  COUNT(*) as total_analyses,
  AVG(risk_score) as avg_risk,
  MAX(risk_score) as max_risk,
  SUM(CASE WHEN priority = 'CRITICAL' THEN 1 ELSE 0 END) as critical_count
FROM analysis_records
WHERE facility_id = 'facility-123'
  AND created_at >= NOW() - INTERVAL '7 days'
GROUP BY DATE(created_at)
ORDER BY date DESC;
```

### Get Unresolved Alerts by Priority
```sql
SELECT 
  priority,
  COUNT(*) as count,
  MAX(created_at) as latest
FROM alerts
WHERE facility_id = 'facility-123'
  AND is_resolved = false
GROUP BY priority
ORDER BY 
  CASE 
    WHEN priority = 'CRITICAL' THEN 1
    WHEN priority = 'HIGH' THEN 2
    WHEN priority = 'MEDIUM' THEN 3
    ELSE 4
  END;
```

---

## Performance Optimization Tips

### 1. Indexing
- ✅ All foreign keys are indexed
- ✅ Timestamps are indexed for time-based queries
- ✅ Priority fields are indexed for filtering

### 2. Query Optimization
- Use pagination: `LIMIT 50 OFFSET 0`
- Filter early: Use WHERE before SELECT
- Aggregate in database, not in app

### 3. Real-Time Subscriptions
- Only subscribe to data you need
- Unsubscribe when leaving screen
- Implement connection retry logic

### 4. Caching
- Cache statistics (update hourly)
- Cache safety protocols (rarely change)
- Cache user permissions

---

## Security Architecture

```
┌────────────────────────────────────┐
│   Flutter Mobile Application       │
│   (Authenticated User)             │
└────────────┬───────────────────────┘
             │
   ┌─────────▼──────────┐
   │  Supabase JWT Auth │
   │  (Automatic)       │
   └─────────┬──────────┘
             │
   ┌─────────▼──────────────────────────┐
   │  Row Level Security (RLS) Policies  │
   │                                     │
   │  ✓ Users see own facility only     │
   │  ✓ Cannot access other facilities   │
   │  ✓ Cannot modify others' data       │
   └─────────┬──────────────────────────┘
             │
   ┌─────────▼──────────────────────────┐
   │  PostgreSQL Database               │
   │  (End-to-end encrypted)            │
   │                                     │
   │  ✓ Encrypted at rest               │
   │  ✓ Encrypted in transit (HTTPS)    │
   │  ✓ Automatic backups               │
   └─────────────────────────────────────┘
```

---

## Monitoring & Alerts

```
Real-Time Alerts:
┌──────────────────────────────────────┐
│ Alert Condition Met                  │
│  (Risk > 0.7 OR Anomaly Detected)    │
└─────────────┬────────────────────────┘
              │
    ┌─────────▼────────────┐
    │ Save Alert Record    │
    │ in Supabase          │
    └─────────┬────────────┘
              │
    ┌─────────▼──────────────────┐
    │ Real-Time Notification     │
    │  via Supabase Subscription  │
    └─────────┬──────────────────┘
              │
    ┌─────────▼──────────────────┐
    │ Multi-Channel Alert        │
    ├──────────────────────────┤
    │ • Push Notification      │
    │ • Audio Alert (Arabic)   │
    │ • Dashboard Badge        │
    │ • Email to Supervisor    │
    └──────────────────────────┘
```

---

## Deployment Checklist

- [ ] Create Supabase project
- [ ] Run schema setup SQL
- [ ] Configure environment variables
- [ ] Initialize Supabase in main.dart
- [ ] Update API_service.dart
- [ ] Test with sample data
- [ ] Enable Row-Level Security
- [ ] Set up authentication
- [ ] Configure backup policies
- [ ] Set monitoring alerts
- [ ] Document custom queries
- [ ] Train team on system
- [ ] Deploy to production
