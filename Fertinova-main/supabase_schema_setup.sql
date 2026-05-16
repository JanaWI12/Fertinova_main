-- ============================================================
-- SUPABASE SCHEMA SETUP FOR AI SAFETY MONITORING SYSTEM
-- ============================================================
-- Run this SQL in Supabase's SQL Editor to create all tables

-- Enable UUID extension if not already enabled
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- 1. FACILITIES TABLE
-- ============================================================
CREATE TABLE facilities (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  name VARCHAR(255) NOT NULL,
  location VARCHAR(255),
  description TEXT,
  
  risk_threshold FLOAT DEFAULT 0.7,
  is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_facilities_name ON facilities(name);
CREATE INDEX idx_facilities_is_active ON facilities(is_active);

-- ============================================================
-- 2. USERS TABLE
-- ============================================================
CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  email VARCHAR(255) UNIQUE,
  full_name VARCHAR(255),
  role VARCHAR(50), -- 'ADMIN', 'SUPERVISOR', 'WORKER', 'ANALYST'
  
  facility_id UUID REFERENCES facilities(id) ON DELETE SET NULL,
  is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_facility_id ON users(facility_id);

-- ============================================================
-- 3. ANALYSIS RECORDS TABLE (Core Data)
-- ============================================================
CREATE TABLE analysis_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Sensor Data Input
  hf_concentration FLOAT NOT NULL,
  so2_level FLOAT NOT NULL,
  temperature FLOAT NOT NULL,
  pressure FLOAT NOT NULL,
  worker_compliance FLOAT NOT NULL,
  incidents_count INT NOT NULL DEFAULT 0,
  corrosion_index FLOAT NOT NULL,
  dust_level FLOAT NOT NULL,
  humidity FLOAT NOT NULL,
  
  -- Analysis Results
  risk_score FLOAT NOT NULL,
  prediction VARCHAR(50), -- 'SAFE', 'WARNING', 'DANGER'
  trend VARCHAR(50), -- 'INCREASING', 'DECREASING', 'STABLE'
  trend_icon VARCHAR(50),
  anomaly BOOLEAN DEFAULT FALSE,
  anomaly_status VARCHAR(100),
  projected_risk FLOAT,
  forecast_window INT DEFAULT 15,
  explanations TEXT,
  priority VARCHAR(20), -- 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'
  recommendations TEXT[],
  
  -- Metadata & Relationships
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  facility_id UUID REFERENCES facilities(id) ON DELETE CASCADE,
  shift_id VARCHAR(100),
  
  -- Audit
  data_source VARCHAR(100) DEFAULT 'API' -- 'API', 'MOBILE', 'MANUAL'
);

CREATE INDEX idx_analysis_created_at ON analysis_records(created_at DESC);
CREATE INDEX idx_analysis_priority ON analysis_records(priority);
CREATE INDEX idx_analysis_user_id ON analysis_records(user_id);
CREATE INDEX idx_analysis_facility_id ON analysis_records(facility_id);
CREATE INDEX idx_analysis_risk_score ON analysis_records(risk_score DESC);

-- ============================================================
-- 4. ALERTS TABLE
-- ============================================================
CREATE TABLE alerts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  alert_type VARCHAR(100) NOT NULL, -- 'SENSOR_ANOMALY', 'RISK_THRESHOLD', 'WORKER_SAFETY', etc.
  message TEXT NOT NULL,
  arabic_message TEXT,
  priority VARCHAR(20) NOT NULL, -- 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'
  is_critical BOOLEAN DEFAULT FALSE,
  
  -- Relationships
  analysis_id UUID REFERENCES analysis_records(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  facility_id UUID REFERENCES facilities(id) ON DELETE CASCADE,
  
  -- Status Tracking
  is_acknowledged BOOLEAN DEFAULT FALSE,
  acknowledged_at TIMESTAMP WITH TIME ZONE,
  acknowledged_by UUID REFERENCES users(id) ON DELETE SET NULL,
  
  -- Resolution
  is_resolved BOOLEAN DEFAULT FALSE,
  resolved_at TIMESTAMP WITH TIME ZONE,
  resolution_notes TEXT
);

CREATE INDEX idx_alerts_created_at ON alerts(created_at DESC);
CREATE INDEX idx_alerts_priority ON alerts(priority);
CREATE INDEX idx_alerts_is_critical ON alerts(is_critical);
CREATE INDEX idx_alerts_is_acknowledged ON alerts(is_acknowledged);
CREATE INDEX idx_alerts_facility_id ON alerts(facility_id);

-- ============================================================
-- 5. SAFETY PROTOCOLS TABLE
-- ============================================================
CREATE TABLE safety_protocols (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  action VARCHAR(255) NOT NULL,
  arabic_action TEXT,
  priority VARCHAR(20), -- 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'
  description TEXT,
  
  -- Classification
  category VARCHAR(100), -- 'EVACUATION', 'EQUIPMENT', 'MONITORING', 'FIRST_AID'
  applicable_scenarios VARCHAR(255)[],
  status VARCHAR(50) DEFAULT 'ACTIVE', -- 'ACTIVE', 'INACTIVE', 'DEPRECATED'
  
  -- Metadata
  created_by UUID REFERENCES users(id) ON DELETE SET NULL,
  facility_id UUID REFERENCES facilities(id) ON DELETE SET NULL -- NULL = applies to all
);

CREATE INDEX idx_protocols_priority ON safety_protocols(priority);
CREATE INDEX idx_protocols_category ON safety_protocols(category);
CREATE INDEX idx_protocols_status ON safety_protocols(status);

-- ============================================================
-- 6. STATISTICS TABLE (Aggregated Data)
-- ============================================================
CREATE TABLE statistics (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  -- Counts
  total_analyses INT DEFAULT 0,
  critical_count INT DEFAULT 0,
  high_count INT DEFAULT 0,
  medium_count INT DEFAULT 0,
  low_count INT DEFAULT 0,
  anomaly_count INT DEFAULT 0,
  
  -- Risk Metrics
  average_risk FLOAT DEFAULT 0,
  max_risk FLOAT DEFAULT 0,
  min_risk FLOAT DEFAULT 0,
  median_risk FLOAT DEFAULT 0,
  
  -- Time Period
  period_start TIMESTAMP WITH TIME ZONE,
  period_end TIMESTAMP WITH TIME ZONE,
  period_type VARCHAR(20), -- 'HOURLY', 'DAILY', 'WEEKLY', 'MONTHLY'
  
  -- Relationships
  facility_id UUID REFERENCES facilities(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE SET NULL
);

CREATE INDEX idx_statistics_facility_id ON statistics(facility_id);
CREATE INDEX idx_statistics_period_start ON statistics(period_start DESC);
CREATE INDEX idx_statistics_period_type ON statistics(period_type);

-- ============================================================
-- 7. SYSTEM HEALTH TABLE (Monitoring)
-- ============================================================
CREATE TABLE system_health (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  status VARCHAR(50), -- 'HEALTHY', 'DEGRADED', 'OFFLINE'
  version VARCHAR(50),
  system_name VARCHAR(100),
  response_time_ms INT,
  
  -- Detailed Status
  database_status VARCHAR(50),
  api_status VARCHAR(50),
  sensor_connection_status VARCHAR(50),
  
  details JSONB -- For storing any additional info
);

CREATE INDEX idx_system_health_created_at ON system_health(created_at DESC);
CREATE INDEX idx_system_health_status ON system_health(status);

-- ============================================================
-- 8. AUDIT LOG TABLE (For Compliance)
-- ============================================================
CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  action VARCHAR(255) NOT NULL, -- 'ALERT_ACKNOWLEDGED', 'PROTOCOL_UPDATED', etc.
  entity_type VARCHAR(100), -- 'ALERT', 'PROTOCOL', 'USER', 'FACILITY'
  entity_id UUID,
  
  old_values JSONB,
  new_values JSONB,
  
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  facility_id UUID REFERENCES facilities(id) ON DELETE SET NULL,
  
  ip_address VARCHAR(45),
  notes TEXT
);

CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at DESC);
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity_type ON audit_logs(entity_type);

-- ============================================================
-- 9. SHIFT SCHEDULE TABLE (For shift-based tracking)
-- ============================================================
CREATE TABLE shifts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  shift_name VARCHAR(100), -- 'MORNING', 'AFTERNOON', 'NIGHT'
  start_time TIME NOT NULL,
  end_time TIME NOT NULL,
  
  facility_id UUID REFERENCES facilities(id) ON DELETE CASCADE,
  is_active BOOLEAN DEFAULT TRUE
);

CREATE INDEX idx_shifts_facility_id ON shifts(facility_id);

-- ============================================================
-- 10. SHIFT ASSIGNMENTS TABLE
-- ============================================================
CREATE TABLE shift_assignments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  shift_id UUID NOT NULL REFERENCES shifts(id) ON DELETE CASCADE,
  assignment_date DATE NOT NULL,
  
  is_completed BOOLEAN DEFAULT FALSE,
  notes TEXT
);

CREATE INDEX idx_shift_assignments_user_id ON shift_assignments(user_id);
CREATE INDEX idx_shift_assignments_shift_id ON shift_assignments(shift_id);
CREATE INDEX idx_shift_assignments_assignment_date ON shift_assignments(assignment_date);

-- ============================================================
-- OPTIONAL: Enable Row Level Security (RLS) for Multi-Tenancy
-- ============================================================

-- Enable RLS
ALTER TABLE analysis_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE alerts ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE facilities ENABLE ROW LEVEL SECURITY;
ALTER TABLE statistics ENABLE ROW LEVEL SECURITY;
ALTER TABLE safety_protocols ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs ENABLE ROW LEVEL SECURITY;
ALTER TABLE shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE shift_assignments ENABLE ROW LEVEL SECURITY;

-- Example RLS Policy: Users can only see data from their facility
CREATE POLICY "users_can_view_own_facility_data" ON analysis_records
  FOR SELECT USING (
    facility_id IN (
      SELECT facility_id FROM users WHERE id = auth.uid()
    )
  );

CREATE POLICY "users_can_view_own_alerts" ON alerts
  FOR SELECT USING (
    facility_id IN (
      SELECT facility_id FROM users WHERE id = auth.uid()
    )
  );

-- ============================================================
-- SUMMARY
-- ============================================================
-- Tables Created:
-- 1. facilities - Facility/location management
-- 2. users - User accounts and roles
-- 3. analysis_records - Main sensor data & analysis results
-- 4. alerts - Alert notifications
-- 5. safety_protocols - Safety procedures
-- 6. statistics - Aggregated analytics
-- 7. system_health - System monitoring
-- 8. audit_logs - Compliance logging
-- 9. shifts - Shift definitions
-- 10. shift_assignments - Shift assignments to users

-- Total: 10 tables with 40+ indexes for optimal performance
-- ============================================================
