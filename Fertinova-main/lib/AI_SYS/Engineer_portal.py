"""
Industrial Safety ML System - Engineer Portal V1
Real-time sensor monitoring and risk assessment
"""

import streamlit as st
import pandas as pd
import numpy as np
from datetime import datetime
import sys
import os
import json

# Add parent directory to path for imports
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from shared import (
    SafetyMLModel, 
    VoiceAlertSystem, 
    AIInsightEngine, 
    INDUSTRIAL_PROTOCOLS,
    get_custom_css,
    initialize_session_state,
    get_complete_analysis,
    FACTORY_ZONES,
    dominant_hazard_risk,
    display_all_protocols
)


# Page configuration
st.set_page_config(
    page_title="Fertinova AI - Engineer Portal",
    page_icon="",
    layout="wide",
    initial_sidebar_state="expanded"
)

# Apply custom CSS
st.markdown(get_custom_css(), unsafe_allow_html=True)

# Initialize session state
initialize_session_state()

# Engineer Portal page
def show_engineer_portal():
    """Display Engineer Portal with sliders, analysis, and API Console"""
    st.markdown("## 🏭 Engineer Portal")
    st.markdown("---")
    
    # Unit selector at the top
    col1, col2, col3 = st.columns([1, 2, 1])
    with col2:
        selected_unit = st.selectbox(
            "🏭 Select Unit | اختر الوحدة",
            FACTORY_ZONES,
            index=0,
            key="location_selector"
        )
    st.markdown("---")
    
    # Sidebar controls
    st.sidebar.markdown("### 📊 Sensor Inputs | مدخلات المستشعرات")
    st.sidebar.markdown("---")
    
    # HF Concentration
    hf_concentration = st.sidebar.slider(
        "☢️ HF Concentration (ppm) | تركيز HF (جزء في المليون)",
        min_value=0.0,
        max_value=10.0,
        value=st.session_state.get('hf_concentration', 2.5),
        step=0.1,
        key='hf_val',
        help="Hydrofluoric acid concentration | تركيز حمض الهيدروفلوريك"
    )
    
    # SO2 Level
    so2_level = st.sidebar.slider(
        "💨 SO2 Level (ppm) | مستوى ثاني أكسيد الكبريت (جزء في المليون)",
        min_value=0.0,
        max_value=10.0,
        value=st.session_state.get('so2_level', 5.0),
        step=0.1,
        key='so2_val',
        help="Sulfur dioxide concentration | تركيز ثاني أكسيد الكبريت"
    )
    
    # Temperature
    temperature = st.sidebar.slider(
        "🌡️ Temperature (°C) | درجة الحرارة (مئوية)",
        min_value=0,
        max_value=100,
        value=st.session_state.get('temperature', 25),
        step=1,
        key='temp_val',
        help="Operating temperature range | نطاق درجة حرارة التشغيل"
    )
    
    # Pressure
    pressure = st.sidebar.slider(
        "🔵 Pressure (bar) | الضغط (بار)",
        min_value=1.0,
        max_value=11.0,
        value=st.session_state.get('pressure', 8.1),
        step=0.1,
        key='pressure',
        help="System pressure | ضغط النظام"
    )
    
    # Worker Compliance
    worker_compliance = st.sidebar.slider(
        "👷 Worker Compliance (%) | امتثال العمال (%)",
        min_value=0,
        max_value=100,
        value=st.session_state.get('worker_compliance', 83),
        key='worker_compliance',
        help="Safety protocol compliance percentage | نسبة الامتثال لبروتوكولات السلامة"
    )
    
    # Incidents Count
    incidents_count = st.sidebar.slider(
        "📊 Incidents Count | عدد الحوادث",
        min_value=0,
        max_value=10,
        value=6,
        help="Number of recent incidents | عدد الحوادث الأخيرة"
    )
    
    # Corrosion Index
    corrosion_index = st.sidebar.slider(
        "🔴 Corrosion Index | مؤشر التآكل",
        min_value=0.0,
        max_value=1.0,
        value=0.9,
        step=0.01,
        help="Equipment corrosion level | مستوى تآكل المعدات"
    )
    
    # Calculate risk score immediately after getting slider values
    calculated_risk_score = dominant_hazard_risk(
        hf_concentration, 
        so2_level, 
        temperature, 
        pressure, 
        corrosion_index, 
        worker_compliance, 
        incidents_count, 
    )
    
    # Check anomaly status
    anomaly_detected = calculated_risk_score > 40
    
    # Store in session state for global access
    st.session_state.global_risk_score = calculated_risk_score
    st.session_state.anomaly_detected = anomaly_detected
        
    # Save current slider values to live_data.json for real-time Dashboard sync
    selected_unit = st.session_state.get('location_selector', FACTORY_ZONES[0])
    live_data = {
        'selected_unit': selected_unit,
        'temperature': temperature,
        'hf_concentration': hf_concentration,
        'so2_level': so2_level,
        'pressure': pressure,
        'worker_compliance': worker_compliance,
        'location': selected_unit,
        'timestamp': datetime.now().isoformat()
    }
    
    # Get the parent directory (Fertinova folder)
    parent_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    live_data_path = os.path.join(parent_dir, 'live_data.json')
    
    try:
        print(f'UPDATING JSON: {live_data}')
        with open(live_data_path, 'w') as f:
            json.dump(live_data, f)
        # Force immediate write to disk to prevent cached values
        f.flush()
        os.fsync(f.fileno())
    except Exception as e:
        print(f'Error writing JSON: {e}')
        pass  # Silently handle file write errors
    
    # Run Analysis button
    # Update complete_analysis with live slider values for Dashboard sync
    st.session_state.complete_analysis = {
        'temperature': temperature,
        'hf_concentration': hf_concentration,
        'so2_level': so2_level,
        'risk_score': st.session_state.get('complete_analysis', {}).get('risk_score', 5.0),
        'location': st.session_state.get('location_selector', FACTORY_ZONES[0]),
        'timestamp': datetime.now()
    }
    
    # Save slider values to live_data.json for Dashboard sync
    selected_unit = st.session_state.get('location_selector', FACTORY_ZONES[0])
    live_data = {
        'selected_unit': selected_unit,
        'temperature': temperature,
        'hf_concentration': hf_concentration,
        'so2_level': so2_level,
        'pressure': pressure,
        'worker_compliance': worker_compliance,
        'location': selected_unit,
        'timestamp': datetime.now().isoformat()
    }
    
    # Get the parent directory (Fertinova folder)
    parent_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    live_data_path = os.path.join(parent_dir, 'live_data.json')
    
    try:
        with open(live_data_path, 'w') as f:
            json.dump(live_data, f)
        # Force immediate write to disk to prevent cached values
        f.flush()
        os.fsync(f.fileno())
    except Exception as e:
        pass  # Silently handle file write errors
    
    if st.sidebar.button("🚀 Run Analysis | إجراء التحليل", type="primary"):
        # Update session state with current slider values
        st.session_state['hf_concentration'] = hf_concentration
        st.session_state['so2_level'] = so2_level
        st.session_state['temperature'] = temperature
        
        # Calculate risk score using all 9 variables from sliders
        calculated_score = dominant_hazard_risk(
            hf_concentration,
            so2_level,
            temperature,
            pressure,
            corrosion_index,
            worker_compliance,
            incidents_count,
        )
        
        # Explicitly update session state
        st.session_state['global_risk_score'] = calculated_score
        
        # Prepare input data with 9 features for RandomForestClassifier
        # Order: HF, SO2, Temp, Pressure, Corrosion, Compliance, Incidents, Dust=0, Humidity=0
        input_data = {
            'hf_concentration': hf_concentration,
            'so2_level': so2_level,
            'temperature': temperature,
            'pressure': pressure,
            'corrosion_index': corrosion_index,
            'worker_compliance': worker_compliance,
            'incidents_count': incidents_count,
            'dust_level': 0.0,  # Fixed safe value for Dust
            'humidity': 0.0,     # Fixed safe value for Humidity
        }
        
        # Create prediction structure for compatibility
        prediction = {
            'risk_score': calculated_score,
            'priority': 'CRITICAL' if calculated_score > 70 else 'MEDIUM' if calculated_score >= 40 else 'NORMAL'
        }
        
        # Store in session state with correct structure
        # Status Logic Fix: Force CRITICAL if HF, SO2, Temp, or Compliance outside safe zones
        critical_thresholds = {
            'hf': 2.0,
            'so2': 5.0,
            'temp': 50,
            'compliance': 70
        }
        
        has_critical_sensor = (
            hf_concentration > critical_thresholds['hf'] or
            so2_level > critical_thresholds['so2'] or
            temperature > critical_thresholds['temp'] or
            worker_compliance < critical_thresholds['compliance']
        )
        
        # Override priority to CRITICAL if any of the 4 specified metrics are outside safe zones
        if has_critical_sensor:
            display_priority = 'CRITICAL'
        else:
            display_priority = prediction.get('priority', 'NORMAL')
        
        st.session_state.prediction = {
            "temperature": input_data['temperature'],
            "gas_levels": {"HF": input_data['hf_concentration'], "SO2": input_data['so2_level']},
            "risk_score": prediction['risk_score'],
            "status": "Dangerous" if prediction['risk_score'] > 50 else "Safe",
            "priority": display_priority
        }
        st.session_state.input_data = input_data
        
        # ALSO save to complete_analysis for Analytics Dashboard sync
        st.session_state.complete_analysis = {
            'temperature': input_data['temperature'],
            'hf_concentration': input_data['hf_concentration'],
            'so2_level': input_data['so2_level'],
            'risk_score': prediction['risk_score'],
            'location': st.session_state.get('location_selector', FACTORY_ZONES[0]),
            'timestamp': datetime.now()
        }
        
        # Log analysis event
        event = {
            'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'event': 'Analysis Run',
            'risk_score': prediction['risk_score'],
            'priority': prediction.get('priority', 'NORMAL')
        }
        st.session_state.activity_log.append(event)
        
        # Save to analysis history for Reports tab
        history_entry = {
            'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
            'unit_location': st.session_state.get('location_selector', FACTORY_ZONES[0]),
            'hf_concentration': input_data['hf_concentration'],
            'so2_level': input_data['so2_level'],
            'temperature': input_data['temperature'],
            'pressure': input_data['pressure'],
            'worker_compliance': input_data['worker_compliance'],
            'incidents_count': input_data['incidents_count'],
            'corrosion_index': input_data['corrosion_index'],
            'risk_score': prediction['risk_score'],
            'priority': prediction.get('priority', 'NORMAL')
        }
        st.session_state.analysis_history.append(history_entry)
        
        # Show emergency toast if risk score exceeds 50%
        if prediction['risk_score'] > 50:
            st.toast(f"🚨 EMERGENCY: Risk Score {prediction['risk_score']:.1f}% - Immediate Action Required!", icon="⚠️")
        
        # SMART AUDIO ALERT SYSTEM - Exact Trigger Conditions
        # Trigger if: Risk Score > 50% OR hf > 3.0 OR so2 > 5.0
        should_trigger_alert = (
            calculated_score > 50 or
            hf_concentration > 3.0 or
            so2_level > 5.0
        )
        
        if should_trigger_alert:
            # Get selected unit/location
            unit_name = st.session_state.get('location_selector', FACTORY_ZONES[0])
            
            # Identify the highest risk sensor and specific problem
            sensor_risks = {
                'HF': hf_concentration / 10.0,  # Normalized to 0-1
                'SO2': so2_level / 10.0,
                'Temperature': temperature / 100.0,
                'Pressure': (pressure - 1.0) / 10.0,
                'Corrosion': corrosion_index,
                'Compliance': (100 - worker_compliance) / 100.0,  # Inverted
                'Incidents': incidents_count / 10.0
            }
            
            # Find highest risk sensor
            highest_risk_sensor = max(sensor_risks, key=sensor_risks.get)
            highest_risk_value = sensor_risks[highest_risk_sensor]
            
            # Define problem descriptions and solutions for each sensor
            sensor_problems = {
                'HF': "High HF gas levels detected",
                'SO2': "Elevated SO2 concentration detected", 
                'Temperature': "Critical temperature exceeded",
                'Pressure': "High pressure system alert",
                'Corrosion': "High corrosion rate detected",
                'Compliance': "Low safety compliance observed",
                'Incidents': "Recurring safety incidents reported"
            }
            
            sensor_solutions = {
                'HF': "Activate emergency scrubbers and evacuate area immediately",
                'SO2': "Start gas filtration system and verify all seals",
                'Temperature': "Engage secondary cooling system and reduce process load",
                'Pressure': "Open relief valves immediately and reduce feed flow",
                'Corrosion': "Apply anti-corrosion coating and schedule ultrasonic thickness testing",
                'Compliance': "Conduct emergency safety briefing and supervise work area",
                'Incidents': "Conduct thorough incident investigation and implement corrective actions"
            }
            
            # Get the specific problem and solution
            specific_problem = sensor_problems[highest_risk_sensor]
            specific_solution = sensor_solutions[highest_risk_sensor]
            
            # Use AI engine to get enhanced solution (if available)
            try:
                ai_engine = st.session_state.ai_insight_engine
                ai_insight = ai_engine.generate_explainability(input_data, calculated_score)
                # Extract AI recommendation if available (fallback to predefined solution)
                ai_solution = specific_solution  # Default to our predefined solution
            except:
                ai_solution = specific_solution
            
            # Create dynamic bilingual voice message
            # Format: "Warning in the [Location]. [Specific Problem]. [Solution]."
            location_arabic = {
                'Production Zone A': 'منطقة الإنتاج أ',
                'Production Zone B': 'منطقة الإنتاج ب', 
                'Storage Area': 'منطقة التخزين',
                'Maintenance Area': 'منطقة الصيانة',
                'Control Room': 'غرفة التحكم'
            }.get(unit_name, f'منطقة {unit_name}')
            
            # Build smart voice message - Exact format: 'Warning! [Problem] detected. Action: [Best Solution]'
            voice_message = f"Warning! {specific_problem} detected. Action: {ai_solution}."
            
            # Store alert text for display
            st.session_state.alert_message = f"⚠️ {voice_message}"
            st.session_state.full_alert_text = voice_message
            
            # Log alert event with enhanced details
            alert_event = {
                'timestamp': datetime.now().strftime('%Y-%m-%d %H:%M:%S'),
                'event': 'Smart Alert Triggered',
                'priority': display_priority,
                'trigger_condition': f"Risk Score: {calculated_score:.1f}%, HF: {hf_concentration:.1f}, SO2: {so2_level:.1f}",
                'highest_risk_sensor': highest_risk_sensor,
                'alert_text': st.session_state.full_alert_text
            }
            st.session_state.activity_log.append(alert_event)
            
            # SMART AUDIO TRIGGER - Only once when threshold is first crossed
            current_alert_signature = f"{unit_name}_{highest_risk_sensor}_{calculated_score:.0f}"
            if st.session_state.get('last_alert_signature') != current_alert_signature:
                try:
                    # Speak the enhanced voice message
                    st.session_state.voice_system.speak(st.session_state.full_alert_text)
                    # Update alert signature to prevent infinite looping
                    st.session_state.last_alert_signature = current_alert_signature
                    print(f"Smart alert triggered: {voice_message}")
                except Exception as e:
                    # If voice fails, continue with UI but show small warning
                    print(f"Smart voice alert failed: {e}")
                    st.session_state.last_alert_signature = current_alert_signature
        
        # Calculate AI Insights AFTER voice alert (for display only)
        ai_engine = st.session_state.ai_insight_engine
        ml_model = st.session_state.ml_model
        
        # Use consolidated analysis function
        complete_analysis = get_complete_analysis(input_data, ml_model, ai_engine)
        
        # Store complete analysis in session state
        st.session_state.complete_analysis = complete_analysis
        st.session_state.explainability = complete_analysis['explanations']
        
        # Refresh at very end of button click logic
        st.rerun()
    
    # Display results
    if 'prediction' in st.session_state and st.session_state.prediction is not None:
        prediction = st.session_state.prediction
        input_data = st.session_state.input_data
        
        # Main results card
        col1, col2 = st.columns(2)
        
        with col1:
            st.markdown("""
            <div class="metric-card">
                <h3>🎯 Risk Score | درجة الخطر</h3>
                <h1 style="color: #e53e3e; font-size: 3rem;">{:.1f}</h1>
            </div>
            """.format(prediction.get('risk_score', 0)), unsafe_allow_html=True)
        
        with col2:
            priority = prediction.get('priority', 'NORMAL')
            priority_color = {
                'CRITICAL': '#e53e3e',
                'HIGH': '#dd6b20',
                'MEDIUM': '#d69e2e',
                'LOW': '#38a169',
                'NORMAL': '#38a169'
            }.get(priority, '#718096')
            
            st.markdown("""
            <div class="metric-card">
                <h3>⚠️ Priority | الأولوية</h3>
                <h1 style="color: {}; font-size: 2rem;">{}</h1>
            </div>
            """.format(priority_color, priority), unsafe_allow_html=True)
        
        # Detailed Analysis - Temperature, SO2, HF only
        st.markdown("### 📋 Sensor Readings | قراءات المستشعرات")
        st.markdown("---")
        
        # Display 3 metrics in clean cards
        col1, col2, col3 = st.columns(3)
        
        with col1:
            st.markdown(f"""
            <div style="background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                        padding: 30px; border-radius: 15px; border: 2px solid #3182ce; 
                        box-shadow: 0 4px 8px rgba(0, 0, 0, 0.3); text-align: center;">
                <h4 style="color: #9ae6b4; margin-bottom: 15px; font-size: 1rem;">🌡️ Temperature</h4>
                <h2 style="color: #ffffff; font-size: 2.5rem; font-weight: bold; margin: 0;">{temperature}°C</h2>
            </div>
            """, unsafe_allow_html=True)
        
        with col2:
            st.markdown(f"""
            <div style="background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                        padding: 30px; border-radius: 15px; border: 2px solid #3182ce; 
                        box-shadow: 0 4px 8px rgba(0, 0, 0, 0.3); text-align: center;">
                <h4 style="color: #9ae6b4; margin-bottom: 15px; font-size: 1rem;">💨 SO2 Level</h4>
                <h2 style="color: #ffffff; font-size: 2.5rem; font-weight: bold; margin: 0;">{so2_level} ppm</h2>
            </div>
            """, unsafe_allow_html=True)
        
        with col3:
            st.markdown(f"""
            <div style="background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                        padding: 30px; border-radius: 15px; border: 2px solid #3182ce; 
                        box-shadow: 0 4px 8px rgba(0, 0, 0, 0.3); text-align: center;">
                <h4 style="color: #9ae6b4; margin-bottom: 15px; font-size: 1rem;">☢️ HF Concentration</h4>
                <h2 style="color: #ffffff; font-size: 2.5rem; font-weight: bold; margin: 0;">{hf_concentration} ppm</h2>
            </div>
            """, unsafe_allow_html=True)
        
        # AI Insight Engine - Visual Display
        st.markdown("### 🤖 AI Insight Engine")
        st.markdown("---")
        
        # Use consolidated analysis from session state with defaults to prevent KeyError
        complete_analysis = st.session_state.complete_analysis
        
        # Ensure complete_analysis always contains required keys to prevent KeyError
        if 'trend' not in complete_analysis:
            complete_analysis['trend'] = 'Stable'
        if 'trend_icon' not in complete_analysis:
            complete_analysis['trend_icon'] = '➡️'
        if 'status' not in complete_analysis:
            complete_analysis['status'] = 'Safe'
        # Dynamic Anomaly Detection based on sensor limits and Risk Score
        # Check if any sensor exceeds limits or Risk Score > 40%
        HF_LIMIT = 3.0
        SO2_LIMIT = 5.0
        TEMP_LIMIT = 60.0
        PRESSURE_LIMIT = 12.0
        CORROSION_LIMIT = 0.7
        COMPLIANCE_LIMIT = 70.0
        
        # Get current sensor values
        hf_concentration = st.session_state.get('hf_concentration', 0)
        so2_level = st.session_state.get('so2_level', 0)
        temperature = st.session_state.get('temperature', 0)
        pressure = st.session_state.get('pressure', 1.0)
        corrosion_index = st.session_state.get('corrosion_index', 0)
        worker_compliance = st.session_state.get('worker_compliance', 100)
        risk_score = st.session_state.get('global_risk_score', 0)
        
        # Check for anomalies
        sensor_anomaly = (
            hf_concentration > HF_LIMIT or
            so2_level > SO2_LIMIT or
            temperature > TEMP_LIMIT or
            pressure > PRESSURE_LIMIT or
            corrosion_index > CORROSION_LIMIT or
            worker_compliance < COMPLIANCE_LIMIT
        )
        
        # Use anomaly_detected from the top of the function
        complete_analysis['anomaly'] = anomaly_detected
        complete_analysis['anomaly_status'] = 'Anomaly Detected' if anomaly_detected else 'Normal'
        if 'unit' not in complete_analysis:
            complete_analysis['unit'] = st.session_state.get('location_selector', FACTORY_ZONES[0])
        
        # Display AI Insights in a distinct container with 3 columns
        with st.container():
            st.markdown("""
            <div style="background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                        padding: 25px; border-radius: 15px; border: 2px solid #3182ce; 
                        box-shadow: 0 8px 16px rgba(0, 0, 0, 0.4);">
            """, unsafe_allow_html=True)
            
            col1, col2, col3 = st.columns(3)
            
            with col1:
                # Display Smart AI Analysis with percentage increases for Temp, HF, SO2
                if 'input_data' in st.session_state:
                    input_data = st.session_state.input_data
                    # Define industrial thresholds
                    TEMP_LIMIT = 60.0
                    HF_LIMIT = 3.0
                    SO2_LIMIT = 5.0
                    
                    safe_limits = {
                        'temperature': TEMP_LIMIT,
                        'hf_concentration': HF_LIMIT,
                        'so2_level': SO2_LIMIT
                    }
                    
                    high_sensors = []
                    for param, limit in safe_limits.items():
                        value = input_data[param]
                        # Only calculate percentage if value exceeds limit: ((Current - Limit) / Limit) * 100
                        if value > limit:
                            percentage = round(((value - limit) / limit) * 100, 1)
                            if param == 'temperature':
                                high_sensors.append(f"⚠️ Temperature: {percentage:.1f}% above safety limit.")
                            elif param == 'hf_concentration':
                                high_sensors.append(f"⚠️ HF Level: {percentage:.1f}% above safety limit.")
                            elif param == 'so2_level':
                                high_sensors.append(f"⚠️ SO2 Level: {percentage:.1f}% above safety limit.")
                    
                    if high_sensors:
                        # Show warnings only when values exceed limits
                        warning_text = '<br>'.join(high_sensors)
                        if complete_analysis.get('anomaly', False):
                            # Find which sensor is causing the anomaly
                            anomaly_sensors = []
                            if hf_concentration > HF_LIMIT:
                                anomaly_sensors.append("HF")
                            if so2_level > SO2_LIMIT:
                                anomaly_sensors.append("SO2")
                            if temperature > TEMP_LIMIT:
                                anomaly_sensors.append("Temperature")
                            if pressure > PRESSURE_LIMIT:
                                anomaly_sensors.append("Pressure")
                            if corrosion_index > CORROSION_LIMIT:
                                anomaly_sensors.append("Corrosion")
                            if worker_compliance < COMPLIANCE_LIMIT:
                                anomaly_sensors.append("Worker Compliance")
                            
                            sensor_names = ", ".join(anomaly_sensors)
                            anomaly_prefix = f"Anomaly Detected: {sensor_names} {'are' if len(anomaly_sensors) > 1 else 'is'} exceeding safety parameters. "
                        else:
                            anomaly_prefix = ""
                        
                        st.markdown(f"""
                        <div style='background: rgba(237, 137, 54, 0.2); padding: 20px; 
                                    border-radius: 10px; border-left: 4px solid #ed8936;'>
                            <h4 style='color: #fbd38d; margin-bottom: 10px;'>🤖 AI Analysis</h4>
                            <p style='color: #ffffff; font-size: 0.95rem; margin: 5px 0; line-height: 1.8;'>{anomaly_prefix}{warning_text}</p>
                        </div>
                        """, unsafe_allow_html=True)
                    else:
                        # Show normal status when all parameters are within limits
                        st.markdown(f"""
                        <div style='background: rgba(72, 187, 120, 0.2); padding: 20px; 
                                    border-radius: 10px; border-left: 4px solid #48bb78;'>
                            <h4 style='color: #9ae6b4; margin-bottom: 10px;'>🤖 AI Analysis</h4>
                            <p style='color: #ffffff; font-size: 0.95rem; margin: 5px 0; line-height: 1.8;'>Temperature is Stable | درجة الحرارة مستقرة</p>
                        </div>
                        """, unsafe_allow_html=True)
            
            with col2:
                trend_icon = complete_analysis.get('trend_icon', '✅')
                trend_forecast = f"{trend_icon} {complete_analysis.get('trend', 'Stable')}"
                
                # Only show prediction if values are increasing
                if complete_analysis.get('show_prediction', False):
                    forecast_window = complete_analysis['forecast_window']
                    projected_risk = complete_analysis['projected_risk']
                    time_to_danger = complete_analysis.get('time_to_danger')
                    
                    # Format window text with bold/red if 5m
                    if forecast_window == 5:
                        window_text = f"<span style='color: #e53e3e; font-weight: bold;'>{forecast_window}m</span>"
                    else:
                        window_text = f"{forecast_window}m"
                    
                    # Build prediction message with time to danger
                    prediction_message = f"Projected Risk (in {window_text}): {projected_risk}%"
                    if time_to_danger and time_to_danger != "Already critical":
                        prediction_message += f"<br><span style='color: #fbbf24; font-weight: 600;'>⚠️ Time to Danger: {time_to_danger}</span>"
                    elif time_to_danger == "Already critical":
                        prediction_message += f"<br><span style='color: #ef4444; font-weight: 700;'>🚨 {time_to_danger}</span>"
                    
                    st.markdown(f"""
                    <div style="background: rgba(72, 187, 120, 0.2); padding: 20px; 
                                border-radius: 10px; border-left: 4px solid #48bb78;">
                        <h4 style="color: #9ae6b4; margin-bottom: 10px;">📊 Trend Forecast</h4>
                        <p style="color: #ffffff; font-size: 1.1rem; margin: 5px 0;">Trend: {complete_analysis.get('trend', 'Stable')}</p>
                        <p style="color: #ffffff; font-size: 1.1rem; margin: 5px 0;">{prediction_message}</p>
                    </div>
                    """, unsafe_allow_html=True)
                else:
                    # Show only trend if stable or decreasing
                    st.markdown(f"""
                    <div style="background: rgba(72, 187, 120, 0.2); padding: 20px; 
                                border-radius: 10px; border-left: 4px solid #48bb78;">
                        <h4 style="color: #9ae6b4; margin-bottom: 10px;">📊 Trend Forecast</h4>
                        <p style="color: #ffffff; font-size: 1.1rem; margin: 5px 0;">Trend: {complete_analysis.get('trend', 'Stable')}</p>
                        <p style="color: #9ae6b4; font-size: 0.95rem; margin: 5px 0;">Values stable/decreasing - No projection needed</p>
                    </div>
                    """, unsafe_allow_html=True)
            
            with col3:
                has_anomaly = complete_analysis.get('anomaly', False)
                anomaly_text = "YES | يوجد خلل" if has_anomaly else "NO | لا يوجد"
                anomaly_color = "#e53e3e" if has_anomaly else "#22c55e"
                anomaly_icon = "🚨" if has_anomaly else "✅"
                st.markdown(f"""
                <div style="background: rgba(237, 137, 54, 0.2); padding: 20px; 
                            border-radius: 10px; border-left: 4px solid #ed8936;">
                    <h4 style="color: #fbd38d; margin-bottom: 10px;">🔍 Data Integrity</h4>
                    <p style="color: #ffffff; font-size: 1.1rem; margin: 5px 0;">Status: {complete_analysis.get('anomaly_status', 'Normal')}</p>
                    <p style="color: {anomaly_color}; font-size: 1.2rem; margin: 5px 0; font-weight: bold;">{anomaly_icon} Anomaly: {anomaly_text}</p>
                </div>
                """, unsafe_allow_html=True)
        # ─────────────────────────────────────────────
        # GLOBAL INDUSTRIAL PROTOCOLS SECTION - SHARED FUNCTION
        st.markdown("### 🛡️ Global Industrial Protocols | بروتوكولات السلامة العالمية")
        st.markdown("---")
        
        # Call shared function to display all 7 protocols with audio trigger logic
        if 'input_data' in st.session_state:
            display_all_protocols(st.session_state.input_data)

# Show the page
show_engineer_portal()