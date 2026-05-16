# Supabase Schema Analysis for AI Folder

## Overview
Your AI folder is a **Safety Monitoring & Risk Analysis System** that tracks environmental and worker safety metrics, generates predictions, and manages alerts.

---

## Key Data Structures Identified

### 1. **Sensor Data** (Raw Input)
- HF Concentration
- SO2 Level
- Temperature
- Pressure
- Worker Compliance Score
- Incidents Count
- Corrosion Index
- Dust Level
- Humidity

### 2. **Analysis Results** (Processed Output)
- Risk Score (0.0 - 1.0)
- Prediction (e.g., "SAFE", "WARNING", "DANGER")
- Trend (e.g., "INCREASING", "DECREASING", "STABLE")
- Anomaly Detection (True/False)
- Projected Risk (future prediction)
- Priority Level (CRITICAL, HIGH, MEDIUM, LOW)
- Explanations & Recommendations
- Timestamp

### 3. **Alert System**
- Alert Types & Messages
- Arabic Messages (Bilingual support)
- Critical flags
- Priority levels
- Timestamps

### 4. **Historical Records**
- Time-series data for trends & reports
- Statistics aggregation

### 5. **Safety Protocols**
- Actions
- Arabic translations
- Priority levels

---

## Recommended Supabase Schema

### Table 1: `analysis_records`
Stores all analysis results with sensor data.

```sql
CREATE TABLE analysis_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP DEFAULT NOW(),
  
  -- Sensor Data
  hf_concentration FLOAT NOT NULL,
  so2_level FLOAT NOT NULL,
  temperature FLOAT NOT NULL,
  pressure FLOAT NOT NULL,
  worker_compliance FLOAT NOT NULL,
  incidents_count INT NOT NULL,
  corrosion_index FLOAT NOT NULL,
  dust_level FLOAT NOT NULL,
  humidity FLOAT NOT NULL,
  
  -- Analysis Results
  risk_score FLOAT NOT NULL,
  prediction VARCHAR(50),
  trend VARCHAR(50),
  trend_icon VARCHAR(50),
  anomaly BOOLEAN DEFAULT FALSE,
  anomaly_status VARCHAR(100),
  projected_risk FLOAT,
  forecast_window INT,
  explanations TEXT,
  priority VARCHAR(20),
  recommendations TEXT[],
  
  -- Metadata
  user_id UUID,
  facility_id UUID,
  shift_id VARCHAR(100),
  
  INDEX(created_at),
  INDEX(priority),
  INDEX(user_id),
  INDEX(facility_id)
);
```

---

### Table 2: `alerts`
Manages all alert notifications.

```sql
CREATE TABLE alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP DEFAULT NOW(),
  
  alert_type VARCHAR(100) NOT NULL,
  message TEXT NOT NULL,
  arabic_message TEXT,
  priority VARCHAR(20) NOT NULL,
  is_critical BOOLEAN DEFAULT FALSE,
  
  -- Relationship
  analysis_id UUID REFERENCES analysis_records(id) ON DELETE CASCADE,
  user_id UUID,
  facility_id UUID,
  
  -- Status tracking
  is_acknowledged BOOLEAN DEFAULT FALSE,
  acknowledged_at TIMESTAMP,
  acknowledged_by UUID,
  
  INDEX(created_at),
  INDEX(priority),
  INDEX(is_critical),
  INDEX(is_acknowledged)
);
```

---

### Table 3: `safety_protocols`
Stores safety protocols and procedures.

```sql
CREATE TABLE safety_protocols (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP DEFAULT NOW(),
  
  action VARCHAR(255) NOT NULL,
  arabic_action TEXT,
  priority VARCHAR(20),
  description TEXT,
  
  -- Metadata
  category VARCHAR(100),
  status VARCHAR(50) DEFAULT 'ACTIVE',
  
  INDEX(priority),
  INDEX(category)
);
```

---

### Table 4: `statistics`
Aggregated statistics for dashboards.

```sql
CREATE TABLE statistics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP DEFAULT NOW(),
  
  total_analyses INT,
  average_risk FLOAT,
  critical_count INT,
  high_count INT,
  medium_count INT,
  low_count INT,
  max_risk FLOAT,
  min_risk FLOAT,
  
  -- Time period
  period_start TIMESTAMP,
  period_end TIMESTAMP,
  facility_id UUID,
  user_id UUID,
  
  INDEX(facility_id),
  INDEX(period_start)
);
```

---

### Table 5: `system_health`
Monitors system status and availability.

```sql
CREATE TABLE system_health (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP DEFAULT NOW(),
  
  status VARCHAR(50),
  version VARCHAR(50),
  system_name VARCHAR(100),
  response_time_ms INT,
  
  INDEX(created_at)
);
```

---

### Table 6: `users` (For Multi-User Support)
Manages users and facilities.

```sql
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP DEFAULT NOW(),
  
  email VARCHAR(255) UNIQUE,
  full_name VARCHAR(255),
  role VARCHAR(50),
  
  facility_id UUID,
  is_active BOOLEAN DEFAULT TRUE
);
```

---

### Table 7: `facilities` (For Multi-Facility Support)
Manages different facilities/locations.

```sql
CREATE TABLE facilities (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP DEFAULT NOW(),
  
  name VARCHAR(255) NOT NULL,
  location VARCHAR(255),
  description TEXT,
  
  risk_threshold FLOAT DEFAULT 0.7,
  is_active BOOLEAN DEFAULT TRUE,
  
  INDEX(name)
);
```

---

## Relationships Diagram

```
facilities (1) ──── (many) users
   |
   └──── (many) analysis_records
   |        └──── (many) alerts
   |
   └──── (many) statistics

safety_protocols (global/shared across facilities)
```

---

## Key Features

✅ **Time-Series Data** - Track trends over time
✅ **Bilingual Support** - Arabic & English messages
✅ **Multi-Tenant** - Support multiple facilities/users
✅ **Alert Management** - Acknowledge and track alerts
✅ **Historical Analytics** - Aggregate statistics
✅ **Real-Time Monitoring** - Latest analysis records
✅ **Audit Trail** - Timestamps and user tracking

---

## Indexes for Performance

- `analysis_records`: created_at, priority, user_id, facility_id
- `alerts`: created_at, priority, is_critical, is_acknowledged
- `statistics`: facility_id, period_start
- `system_health`: created_at

---

## Next Steps

1. Create these tables in Supabase using the SQL above
2. Set up Row Level Security (RLS) policies for multi-tenant support
3. Create Supabase client service in Dart
4. Update API_service.dart to sync with Supabase
5. Implement real-time subscriptions for alerts
