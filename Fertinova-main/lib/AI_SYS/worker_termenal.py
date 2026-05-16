import streamlit as st
import json
import os
from datetime import datetime
from shared import (
    SafetyMLModel,
    VoiceAlertSystem,
    AIInsightEngine,
    INDUSTRIAL_PROTOCOLS,
    get_custom_css,
    initialize_session_state,
    get_complete_analysis,
    FACTORY_ZONES,
    dominant_hazard_risk
)

# Page configuration
st.set_page_config(
    page_title="Fertinova AI - Worker Terminal",
    page_icon="👷",
    layout="wide",
    initial_sidebar_state="collapsed"
)

# Apply custom CSS
st.markdown(get_custom_css(), unsafe_allow_html=True)

# Initialize session state
initialize_session_state()

# Worker Terminal page
def show_worker_terminal():
    """Display Worker Terminal with industrial protocols and system status"""
    st.markdown("## 👷 Worker Terminal")
    st.markdown("---")
    
    # Read live data from live_data.json
    parent_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    live_data_path = os.path.join(parent_dir, 'live_data.json')
    
    # Initialize live_data
    live_data = {}
    
    try:
        with open(live_data_path, 'r') as f:
            live_data = json.load(f)
            
        # Display current unit from live_data.json
        st.markdown(f"### 🏭 Current Unit: {live_data.get('selected_unit', 'Waiting for Data...')}")
        st.markdown("---")
        
        # Define limits
        TEMP_LIMIT = 50.0
        HF_LIMIT = 5.0
        SO2_LIMIT = 5.0
        COMPLIANCE_LIMIT = 70.0
        HUMIDITY_LIMIT = 80.0
        CORROSION_LIMIT = 0.7
        DUST_LIMIT = 70.0
        
        # Get current values
        temperature = live_data.get('temperature', 0)
        hf_concentration = live_data.get('hf_concentration', 0)
        so2_level = live_data.get('so2_level', 0)
        worker_compliance = live_data.get('worker_compliance', 100)
        humidity = live_data.get('humidity', 50)
        corrosion_index = live_data.get('corrosion_index', 0.5)
        dust_level = live_data.get('dust_level', 30)
        incidents_count = live_data.get('incidents_count', 0)
        
        # Calculate percentages above limits
        temp_percentage = round(((temperature - TEMP_LIMIT) / TEMP_LIMIT) * 100, 1) if temperature > TEMP_LIMIT else 0
        hf_percentage = round(((hf_concentration - HF_LIMIT) / HF_LIMIT) * 100, 1) if hf_concentration > HF_LIMIT else 0
        so2_percentage = round(((so2_level - SO2_LIMIT) / SO2_LIMIT) * 100, 1) if so2_level > SO2_LIMIT else 0
        
        # ─────────────────────────────────────────────
        # OVERALL SYSTEM STATUS - VERY TOP WITH WIDE CONTAINER
        # ─────────────────────────────────────────────
        
        # Wide container for Overall System Status
        with st.container():
            st.markdown("### 📊 Overall System Status | حالة النظام الإجمالية")
            st.markdown("---")
            
            col1, col2 = st.columns(2)
        
        with col1:
            # Use global Risk Score from session state (no local calculations)
            risk_score = st.session_state.get('global_risk_score', 0)
            risk_color = '#e53e3e' if risk_score > 70 else '#dd6b20' if risk_score >= 40 else '#38a169'
            risk_icon = '🚨' if risk_score > 70 else '⚠️' if risk_score >= 40 else '✅'
            
            st.markdown(f"""
            <div style='background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                       border: 2px solid {risk_color}; border-radius: 15px; 
                       box-shadow: 0 6px 12px rgba(0, 0, 0, 0.4); padding: 25px; text-align: center;'>
                <h4 style='color: #9ae6b4; margin-bottom: 15px; font-size: 1.3rem;'>{risk_icon} Risk Score | درجة الخطر</h4>
                <h1 style='color: {risk_color}; font-size: 4rem; font-weight: bold; margin: 0;'>{risk_score:.1f}</h1>
                <p style='color: #ffffff; font-size: 1.2rem; margin-top: 10px;'>Overall System Risk</p>
            </div>
            """, unsafe_allow_html=True)
        
        with col2:
            # System status based on Risk Score thresholds
            critical_alerts = []
            if risk_score > 70:
                status_text = "CRITICAL"
                status_color = '#e53e3e'
                status_icon = '🚨'
                status_arabic = 'خطر'
                critical_alerts.append("sensors")
            elif risk_score >= 40:
                status_text = "MEDIUM"
                status_color = '#dd6b20'
                status_icon = '⚠️'
                status_arabic = 'متوسط'
            else:
                status_text = "NORMAL"
                status_color = '#38a169'
                status_icon = '✅'
                status_arabic = 'طبيعي'
            
            st.markdown(f"""
            <div style='background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                       border: 2px solid {status_color}; border-radius: 15px; 
                       box-shadow: 0 6px 12px rgba(0, 0, 0, 0.4); padding: 25px; text-align: center;'>
                <h4 style='color: #9ae6b4; margin-bottom: 15px; font-size: 1.3rem;'>{status_icon} System Status | حالة النظام</h4>
                <h1 style='color: {status_color}; font-size: 3rem; font-weight: bold; margin: 0;'>{status_text}</h1>
                <p style='color: #ffffff; font-size: 1.2rem; margin-top: 10px;'>{status_arabic}</p>
            </div>
            """, unsafe_allow_html=True)
        
        st.markdown("---")
        
        # ─────────────────────────────────────────────
        # GLOBAL INDUSTRIAL PROTOCOLS SECTION
        # ─────────────────────────────────────────────
        st.markdown("### 🛡️ Global Industrial Protocols | بروتوكولات السلامة العالمية")
        st.markdown("---")
        
        # Dynamic Logic: Scan ALL sensor values from st.session_state.input_data
        input_data = st.session_state.get('input_data', {})
        
        # Get sensor values from input_data with fallbacks to live_data
        temperature = input_data.get('temperature', temperature)
        hf_concentration = input_data.get('hf_concentration', hf_concentration)
        so2_level = input_data.get('so2_level', so2_level)
        corrosion_index = input_data.get('corrosion_index', corrosion_index)
        dust_level = input_data.get('dust_level', dust_level)
        humidity = input_data.get('humidity', humidity)
        worker_compliance = input_data.get('worker_compliance', worker_compliance)
        incidents_count = input_data.get('incidents_count', incidents_count)
        
        # Create individual Action Cards for each sensor exceeding limits
        action_cards = []
        
        # HF Gas Hazard Card
        if hf_concentration > HF_LIMIT:
            severity = 'High' if hf_concentration > (HF_LIMIT * 1.5) else 'Medium'
            action_cards.append({
                'problem': 'HF Gas Leak Detected',
                'arabic_problem': 'تسريب غاز HF',
                'actions': [
                    'Activate emergency scrubbers | تفعيل وحدات الغسيل الطارئة',
                    'Evacuate non-essential personnel | إخلاء الموظفين غير الأساسيين',
                    'Seal affected area | عزل المنطقة المتأثرة'
                ],
                'severity': severity
            })
        
        # SO2 Gas Hazard Card
        if so2_level > SO2_LIMIT:
            severity = 'High' if so2_level > (SO2_LIMIT * 1.5) else 'Medium'
            action_cards.append({
                'problem': 'SO2 Gas Leak Detected',
                'arabic_problem': 'تسريب غاز SO2',
                'actions': [
                    'Start gas filtration system | تشغيل نظام فلترة الغازات',
                    'Verify seal integrity | التأكد من سلامة السدادات',
                    'Increase ventilation rate | زيادة معدل التهوية'
                ],
                'severity': severity
            })
        
        # Pressure Hazard Card
        pressure = input_data.get('pressure', 1.0)
        PRESSURE_LIMIT = 2.0
        if pressure > PRESSURE_LIMIT:
            severity = 'High' if pressure > (PRESSURE_LIMIT * 1.5) else 'Medium'
            action_cards.append({
                'problem': 'High Pressure Detected',
                'arabic_problem': 'ضغط مرتفع',
                'actions': [
                    'Open relief valves | فتح صمامات التنفيس',
                    'Reduce feed flow | تقليل معدل التدفق',
                    'Check pressure sensors | فحص مستشعرات الضغط'
                ],
                'severity': severity
            })
        
        # Temperature Hazard Card
        if temperature > TEMP_LIMIT:
            severity = 'High' if temperature > (TEMP_LIMIT * 1.5) else 'Medium'
            action_cards.append({
                'problem': 'Critical Temperature',
                'arabic_problem': 'حرارة حرجة',
                'actions': [
                    'Engage secondary cooling system | تشغيل نظام التبريد الثانوي',
                    'Reduce process load | تقليل الحمل التشغيلي',
                    'Monitor temperature sensors | مراقبة مستشعرات الحرارة'
                ],
                'severity': severity
            })
        
        # Corrosion Hazard Card
        if corrosion_index > CORROSION_LIMIT:
            severity = 'High' if corrosion_index > (CORROSION_LIMIT * 1.5) else 'Medium'
            action_cards.append({
                'problem': 'High Corrosion Rate',
                'arabic_problem': 'معدل تآكل عالي',
                'actions': [
                    'Schedule immediate maintenance | جدولة صيانة فورية',
                    'Apply corrosion inhibitors | تطبيق مثبطات التآكل',
                    'Inspect equipment integrity | فحص سلامة المعدات'
                ],
                'severity': severity
            })
        
        # Dust Hazard Card
        if dust_level > DUST_LIMIT:
            severity = 'High' if dust_level > (DUST_LIMIT * 1.5) else 'Medium'
            action_cards.append({
                'problem': 'High Dust Concentration',
                'arabic_problem': 'تركيز غبار عالي',
                'actions': [
                    'Activate dust suppression system | تفعيل نظام مكافحة الغبار',
                    'Deploy water mist system | نشر نظام الرذاذ المائي',
                    'Check filtration units | فحص وحدات الترشيح'
                ],
                'severity': severity
            })
        
        # Humidity Hazard Card
        if humidity > HUMIDITY_LIMIT:
            severity = 'High' if humidity > (HUMIDITY_LIMIT * 1.2) else 'Medium'
            action_cards.append({
                'problem': 'Excessive Humidity',
                'arabic_problem': 'رطوبة مفرطة',
                'actions': [
                    'Deploy industrial dehumidifiers | نشر مزيلات الرطوبة الصناعية',
                    'Increase air circulation | زيادة دوران الهواء',
                    'Check drainage systems | فحص أنظمة الصرف'
                ],
                'severity': severity
            })
        
        # Compliance Hazard Card
        if worker_compliance < COMPLIANCE_LIMIT:
            severity = 'High' if worker_compliance < (COMPLIANCE_LIMIT * 0.7) else 'Medium'
            action_cards.append({
                'problem': 'Low Safety Compliance',
                'arabic_problem': 'انخفاض الامتثال للسلامة',
                'actions': [
                    'Conduct safety briefing immediately | إجراء توجيه سلامة فوري',
                    'Review safety protocols | مراجعة بروتوكولات السلامة',
                    'Supervise work area | إشراف على منطقة العمل'
                ],
                'severity': severity
            })
        
        # Incident Hazard Card
        if incidents_count > 0:
            severity = 'High' if incidents_count > 2 else 'Medium'
            action_cards.append({
                'problem': 'Safety Incidents Reported',
                'arabic_problem': 'حوادث سلامة مسجلة',
                'actions': [
                    'Initiate emergency response | بدء الاستجابة الطارئة',
                    'Document incident details | توثيق تفاصيل الحادث',
                    'Review safety procedures | مراجعة إجراءات السلامة'
                ],
                'severity': severity
            })
        
        # Display Action Cards in 3-column layout
        if action_cards:
            cols = st.columns(3)
            for i, card in enumerate(action_cards):
                with cols[i % 3]:
                    severity_color = '#ef4444' if card['severity'] == 'High' else '#f59e0b'
                    
                    # Use Streamlit native components for clean rendering
                    with st.container():
                        # Problem section with red styling
                        st.markdown(f"🚨 **Problem | المشكلة**")
                        st.error(f"**{card.get('arabic_problem', '')}**\n{card.get('problem', '')}")
                        
                        # Actions section with numbered list
                        st.markdown(f"✅ **Action | الإجراء**")
                        actions_text = ""
                        for action_idx, action_item in enumerate(card['actions'], 1):
                            if '|' in action_item:
                                parts = action_item.split(' | ')
                                english_action = parts[0].strip()
                                arabic_action = parts[1].strip() if len(parts) > 1 else ""
                            else:
                                english_action = action_item.strip()
                                arabic_action = ""
                            
                            if arabic_action:
                                actions_text += f"{action_idx}. {english_action} | {arabic_action}\n"
                            else:
                                actions_text += f"{action_idx}. {english_action}\n"
                        
                        st.success(actions_text.strip())
                        
                        # Severity indicator
                        severity_text = card.get('severity', 'Medium')
                        st.markdown(f"<div style='text-align: center; padding: 5px;'><span style='color: {severity_color}; font-weight: bold;'>⚠️ {severity_text}</span></div>", unsafe_allow_html=True)
        else:
            # Clean green success message when no problems exist
            st.markdown(f"""
            <div style='background: linear-gradient(135deg, #065f46 0%, #047857 100%); 
                       border: 2px solid #22c55e; border-radius: 15px; 
                       box-shadow: 0 8px 16px rgba(34, 197, 94, 0.3); padding: 30px; margin: 20px 0; text-align: center;'>
                <h2 style='color: #22c55e; margin-bottom: 15px; font-size: 2rem;'>✅ All Systems Secured</h2>
                <p style='color: #ffffff; font-size: 1.3rem; margin-bottom: 10px;'>All operational parameters within safe limits</p>
                <p style='color: #86efac; font-size: 1.2rem; font-weight: bold;'>جميع الأنظمة آمنة</p>
            </div>
            """, unsafe_allow_html=True)
        
        st.markdown("---")
        
        # ─────────────────────────────────────────────
        # SMART SENSOR MONITORING
        # ─────────────────────────────────────────────
        st.markdown("### 📊 Smart Sensor Monitoring | مراقبة المستشعرات الذكية")
        st.markdown("---")
        
        # Create 3 smart cards for main sensors
        col1, col2, col3 = st.columns(3)
        
        # Temperature Smart Card
        with col1:
            temp_color = '#e53e3e' if temperature > TEMP_LIMIT else '#38a169'
            temp_progress = min(100, (temperature / TEMP_LIMIT) * 100)
            temp_status = "🔥 CRITICAL" if temperature > TEMP_LIMIT else "✅ NORMAL"
            
            st.markdown(f"""
            <div style='background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                       border: 2px solid {temp_color}; border-radius: 15px; 
                       box-shadow: 0 6px 12px rgba(0, 0, 0, 0.4); padding: 20px; margin: 10px 0;'>
                <h4 style='color: #9ae6b4; margin-bottom: 15px; text-align: center;'>🌡️ Temperature | درجة الحرارة</h4>
                <div style='text-align: center; margin-bottom: 15px;'>
                    <h2 style='color: {temp_color}; font-size: 2.5rem; font-weight: bold; margin: 0;'>{temperature:.1f}°C</h2>
                    <p style='color: #ffffff; font-size: 1rem; margin: 5px 0;'>Limit: {TEMP_LIMIT}°C</p>
                    <p style='color: {temp_color}; font-size: 1.1rem; font-weight: bold;'>{temp_status}</p>
                </div>
                <div style='background: #1a202c; border-radius: 10px; padding: 5px; margin: 10px 0;'>
                    <div style='background: {temp_color}; height: 20px; border-radius: 8px; width: {temp_progress}%; 
                                transition: width 0.3s ease; display: flex; align-items: center; justify-content: center;'>
                        <span style='color: white; font-size: 0.8rem; font-weight: bold;'>{temp_progress:.0f}%</span>
                    </div>
                </div>
                <p style='color: #a0aec0; text-align: center; font-size: 0.9rem;'>
                    {temp_percentage:.1f}% {'above' if temp_percentage > 0 else 'below'} safety limit
                </p>
            </div>
            """, unsafe_allow_html=True)
        
        # HF Concentration Smart Card
        with col2:
            hf_color = '#e53e3e' if hf_concentration > HF_LIMIT else '#38a169'
            hf_progress = min(100, (hf_concentration / HF_LIMIT) * 100)
            hf_status = "☢️ CRITICAL" if hf_concentration > HF_LIMIT else "✅ NORMAL"
            
            st.markdown(f"""
            <div style='background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                       border: 2px solid {hf_color}; border-radius: 15px; 
                       box-shadow: 0 6px 12px rgba(0, 0, 0, 0.4); padding: 20px; margin: 10px 0;'>
                <h4 style='color: #9ae6b4; margin-bottom: 15px; text-align: center;'>☢️ HF Concentration | تركيز HF</h4>
                <div style='text-align: center; margin-bottom: 15px;'>
                    <h2 style='color: {hf_color}; font-size: 2.5rem; font-weight: bold; margin: 0;'>{hf_concentration:.1f} ppm</h2>
                    <p style='color: #ffffff; font-size: 1rem; margin: 5px 0;'>Limit: {HF_LIMIT} ppm</p>
                    <p style='color: {hf_color}; font-size: 1.1rem; font-weight: bold;'>{hf_status}</p>
                </div>
                <div style='background: #1a202c; border-radius: 10px; padding: 5px; margin: 10px 0;'>
                    <div style='background: {hf_color}; height: 20px; border-radius: 8px; width: {hf_progress}%; 
                                transition: width 0.3s ease; display: flex; align-items: center; justify-content: center;'>
                        <span style='color: white; font-size: 0.8rem; font-weight: bold;'>{hf_progress:.0f}%</span>
                    </div>
                </div>
                <p style='color: #a0aec0; text-align: center; font-size: 0.9rem;'>
                    {hf_percentage:.1f}% {'above' if hf_percentage > 0 else 'below'} safety limit
                </p>
            </div>
            """, unsafe_allow_html=True)
        
        # SO2 Level Smart Card
        with col3:
            so2_color = '#e53e3e' if so2_level > SO2_LIMIT else '#38a169'
            so2_progress = min(100, (so2_level / SO2_LIMIT) * 100)
            so2_status = "💨 CRITICAL" if so2_level > SO2_LIMIT else "✅ NORMAL"
            
            st.markdown(f"""
            <div style='background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%); 
                       border: 2px solid {so2_color}; border-radius: 15px; 
                       box-shadow: 0 6px 12px rgba(0, 0, 0, 0.4); padding: 20px; margin: 10px 0;'>
                <h4 style='color: #9ae6b4; margin-bottom: 15px; text-align: center;'>💨 SO2 Level | مستوى SO2</h4>
                <div style='text-align: center; margin-bottom: 15px;'>
                    <h2 style='color: {so2_color}; font-size: 2.5rem; font-weight: bold; margin: 0;'>{so2_level:.1f} ppm</h2>
                    <p style='color: #ffffff; font-size: 1rem; margin: 5px 0;'>Limit: {SO2_LIMIT} ppm</p>
                    <p style='color: {so2_color}; font-size: 1.1rem; font-weight: bold;'>{so2_status}</p>
                </div>
                <div style='background: #1a202c; border-radius: 10px; padding: 5px; margin: 10px 0;'>
                    <div style='background: {so2_color}; height: 20px; border-radius: 8px; width: {so2_progress}%; 
                                transition: width 0.3s ease; display: flex; align-items: center; justify-content: center;'>
                        <span style='color: white; font-size: 0.8rem; font-weight: bold;'>{so2_progress:.0f}%</span>
                    </div>
                </div>
                <p style='color: #a0aec0; text-align: center; font-size: 0.9rem;'>
                    {so2_percentage:.1f}% {'above' if so2_percentage > 0 else 'below'} safety limit
                </p>
            </div>
            """, unsafe_allow_html=True)
        
        # Flashing Red Alert Card (only when critical limits exceeded)
        if critical_alerts:
            alert_messages = []
            if temperature > TEMP_LIMIT:
                alert_messages.append(f"🔥 High Temperature | {temp_percentage:.1f}% above limit")
            if hf_concentration > HF_LIMIT:
                alert_messages.append(f"☢️ HF Leak | {hf_percentage:.1f}% above limit")
            if so2_level > SO2_LIMIT:
                alert_messages.append(f"💨 High SO2 | {so2_percentage:.1f}% above limit")
            
            alert_text = " | ".join(alert_messages)
            
            st.markdown(f"""
            <div style='background: linear-gradient(135deg, #dc2626 0%, #991b1b 100%); 
                       border: 3px solid #ef4444; border-radius: 15px; 
                       box-shadow: 0 8px 16px rgba(239, 68, 68, 0.5); padding: 25px; margin: 15px 0; 
                       animation: pulse 2s infinite;'>
                <h2 style='color: #ffffff; margin-bottom: 15px; font-size: 2rem; text-align: center;'>🚨 CRITICAL ALERT | إنذار خطير</h2>
                <h3 style='color: #fca5a5; margin-bottom: 10px; text-align: center; font-size: 1.5rem;'>{alert_text}</h3>
                <p style='color: #ffffff; text-align: center; font-size: 1.2rem; font-weight: bold;'>IMMEDIATE ACTION REQUIRED | يتطلب إجراء فوري</p>
            </div>
            <style>
                @keyframes pulse {{
                    0% {{ opacity: 1; }}
                    50% {{ opacity: 0.7; }}
                    100% {{ opacity: 1; }}
                }}
            </style>
            """, unsafe_allow_html=True)
            
            # Show toast notification for new dangers
            if 'last_alert_state' not in st.session_state:
                st.session_state.last_alert_state = []
                
            current_alert_state = [temp_percentage > 0, hf_percentage > 0, so2_percentage > 0]
            if current_alert_state != st.session_state.last_alert_state:
                st.toast(f"🚨 CRITICAL: {alert_text} - Immediate Action Required!", icon="⚠️")
                st.session_state.last_alert_state = current_alert_state
            
    except Exception as e:
        st.error(f"Error reading live data: {e}")
        st.info("Please ensure Engineer Portal is running and updating live_data.json")

# Show the page
show_worker_terminal()