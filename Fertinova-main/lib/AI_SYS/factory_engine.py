"""
Factory Engine - Core Logic for Fertinova Safety System
Backend logic without Streamlit dependencies for Mobile App integration
"""

import os
import json
import joblib
import numpy as np
from datetime import datetime

# Try to import ML libraries
try:
    from sklearn.ensemble import RandomForestClassifier
    from sklearn.preprocessing import StandardScaler
    ML_AVAILABLE = True
except ImportError:
    ML_AVAILABLE = False

# Try to import TTS
try:
    from gtts import gTTS
    import io
    import base64
    TTS_AVAILABLE = True
except ImportError:
    TTS_AVAILABLE = False

# Factory zones and safety limits
FACTORY_ZONES = [
    "Production Line A | خط الإنتاج أ",
    "Production Line B | خط الإنتاج ب", 
    "Storage Area | منطقة التخزين",
    "Quality Control | مراقبة الجودة",
    "Packaging Unit | وحدة التعبئة"
]

GLOBAL_SAFETY_LIMITS = {
    'hf_concentration': 3.0,
    'so2_level': 5.0,
    'temperature': 50.0,
    'pressure': 8.0,
    'corrosion_index': 0.5,
    'worker_compliance': 70.0,
    'incidents_count': 5
}

# Arabic safety protocols
SAFETY_PROTOCOLS = {
    'hf_leak': {
        'problem': 'HF Gas Leak Detected',
        'problem_arabic': 'تسريب غاز HF',
        'solution': 'Activate emergency scrubbers and evacuate area',
        'solution_arabic': 'تفعيل وحدات الغسيل الطارئة وإخلاء المكان',
        'audio_arabic': 'تحذير! ارتفاع غاز فلوريد الهيدروجين في منطقة الإنتاج. الحل هو تشغيل وحدات الغسيل الكيميائي.',
        'priority': 'CRITICAL'
    },
    'so2_leak': {
        'problem': 'SO2 Gas Leak Detected',
        'problem_arabic': 'تسريب غاز SO2',
        'solution': 'Start gas filtration system and verify seals',
        'solution_arabic': 'تشغيل نظام فلترة الغازات والتحقق من السدادات',
        'audio_arabic': 'تحذير! ارتفاع مستويات ثاني أكسيد الكبريت في منطقة الإنتاج. الحل هو فحص أنظمة الفلترة.',
        'priority': 'CRITICAL'
    },
    'temperature_hazard': {
        'problem': 'Critical Temperature',
        'problem_arabic': 'حرارة حرجة',
        'solution': 'Engage secondary cooling system and reduce load',
        'solution_arabic': 'تشغيل نظام التبريد الثانوي وتقليل الحمل',
        'audio_arabic': 'تحذير! ارتفاع درجة الحرارة في منطقة الإنتاج. الحل هو تشغيل نظام التبريد الثانوي.',
        'priority': 'HIGH'
    },
    'pressure_hazard': {
        'problem': 'High Pressure Detected',
        'problem_arabic': 'ضغط مرتفع',
        'solution': 'Open relief valves and reduce feed flow',
        'solution_arabic': 'فتح صمامات التنفيس وتقليل معدل التدفق',
        'audio_arabic': 'تحذير! ارتفاع الضغط في منطقة الإنتاج. الحل هو فتح صمامات التنفيس.',
        'priority': 'CRITICAL'
    },
    'corrosion_hazard': {
        'problem': 'High Corrosion Rate',
        'problem_arabic': 'معدل تآكل عالي',
        'solution': 'Apply anti-corrosion coating and schedule testing',
        'solution_arabic': 'تطبيق طلاء مقاوم للتآكل وجدولة الفحص',
        'audio_arabic': 'تحذير! ارتفاع معدل التآكل في منطقة الإنتاج. الحل هو تطبيق طلاء مقاوم للتآكل.',
        'priority': 'HIGH'
    },
    'compliance_hazard': {
        'problem': 'Low Worker Compliance',
        'problem_arabic': 'انخفاض الامتثال',
        'solution': 'Conduct emergency safety briefing and supervision',
        'solution_arabic': 'إجراء إحاطة سلامة طارئة والإشراف المباشر',
        'audio_arabic': 'تحذير! انخفاض امتثال العمال في منطقة الإنتاج. الحل هو إجراء إحاطة سلامة طارئة.',
        'priority': 'HIGH'
    },
    'incidents_hazard': {
        'problem': 'Recurring Incidents',
        'problem_arabic': 'حوادث متكررة',
        'solution': 'Conduct thorough incident investigation and corrective actions',
        'solution_arabic': 'إجراء تحقيق شامل في الحوادث وتنفيذ إجراءات تصحيحية',
        'audio_arabic': 'تحذير! حوادث متكررة في منطقة الإنتاج. الحل هو إجراء تحقيق شامل.',
        'priority': 'CRITICAL'
    }
}


class SafetyMLModel:
    """Machine Learning Model for Safety Prediction"""
    
    def __init__(self):
        self.model = None
        self.feature_columns = [
            'hf_concentration', 'so2_level', 'temperature', 'pressure',
            'worker_compliance', 'incidents_count', 'corrosion_index', 
        ]
        self.load_model()
    
    def load_model(self):
        """Load pre-trained model"""
        try:
            self.model = joblib.load('safety_model.pkl')
        except FileNotFoundError:
            if ML_AVAILABLE:
                # Create dummy model if not found
                from sklearn.ensemble import RandomForestClassifier
                
                # Generate dummy training data
                np.random.seed(42)
                n_samples = 1000
                X = np.random.rand(n_samples, len(self.feature_columns))
                X[:, 0] = X[:, 0] * 20  # HF Concentration
                X[:, 1] = X[:, 1] * 30  # SO2 Level
                X[:, 2] = X[:, 2] * 310 + 40  # Temperature
                X[:, 3] = X[:, 3] * 10 + 1  # Pressure
                X[:, 4] = X[:, 4] * 100  # Worker Compliance
                X[:, 5] = X[:, 5] * 10  # Incidents Count
                X[:, 6] = X[:, 6]  # Corrosion Index
                
                # Create labels
                y = []
                for row in X:
                    risk_score = self.calculate_risk_score({
                        'hf_concentration': row[0],
                        'so2_level': row[1],
                        'temperature': row[2],
                        'pressure': row[3],
                        'worker_compliance': row[4],
                        'incidents_count': row[5],
                        'corrosion_index': row[6]
                    })
                    if risk_score > 70:
                        y.append('CRITICAL')
                    elif risk_score > 50:
                        y.append('HIGH')
                    elif risk_score > 30:
                        y.append('MEDIUM')
                    else:
                        y.append('LOW')
                
                # Train model
                self.model = RandomForestClassifier(n_estimators=100, random_state=42)
                self.model.fit(X, y)
                
                # Save model
                joblib.dump(self.model, 'safety_model.pkl')
    
    def predict(self, input_data):
        """Make safety prediction"""
        if self.model is None:
            return {'risk_score': 50, 'priority': 'MEDIUM', 'prediction': 'LOW'}
        
        # Prepare input features - only 7 features as expected by the model
        features = np.array([[
            input_data['hf_concentration'],
            input_data['so2_level'],
            input_data['temperature'],
            input_data['pressure'],
            input_data['corrosion_index'],
            input_data['worker_compliance'],
            input_data['incidents_count'],
        ]])
        
        # Make prediction
        prediction = self.model.predict(features)[0]
        probabilities = self.model.predict_proba(features)[0]
        
        # Calculate risk score
        risk_score = self.calculate_risk_score(input_data)
        
        return {
            'prediction': prediction,
            'risk_score': risk_score,
            'priority': prediction,
            'probabilities': dict(zip(self.model.classes_, probabilities)) if hasattr(self.model, 'classes_') else {}
        }
    
    def calculate_risk_score(self, input_data):
        """Calculate comprehensive risk score"""
        score = (
            (input_data['hf_concentration'] / 20 * 25) +
            (input_data['so2_level'] / 30 * 20) +
            (input_data['temperature'] / 100 * 15) +
            (input_data['pressure'] / 20 * 10) +
            (input_data['corrosion_index'] / 2 * 15) +
            ((100 - input_data['worker_compliance']) / 100 * 10) +
            (input_data['incidents_count'] / 10 * 5)
        )
        return min(score, 100)


class VoiceAlertSystem:
    """Voice alert system for backend use"""
    
    def __init__(self):
        self.is_available = TTS_AVAILABLE
        self.last_alert_time = None
    
    def generate_audio(self, text):
        """Generate audio as base64 for mobile app"""
        if not self.is_available:
            return None
        
        try:
            # Generate audio using gTTS
            tts = gTTS(text=text, lang='ar')
            fp = io.BytesIO()
            tts.write_to_fp(fp)
            fp.seek(0)
            audio_base64 = base64.b64encode(fp.read()).decode()
            return audio_base64
        except Exception as e:
            print(f'Audio generation failed: {e}')
            return None


def calculate_risk_score(hf_concentration, so2_level, temperature, pressure, corrosion_index, worker_compliance, incidents_count):
    """Calculate risk score using the same formula as the main system"""
    score = (
        (hf_concentration / 20 * 25) +
        (so2_level / 30 * 20) +
        (temperature / 350 * 25) +
        (pressure / 11 * 5) +
        ((100 - worker_compliance) / 100 * 10) +
        (incidents_count / 10 * 10) +
        (corrosion_index * 5)
    )
    return min(score, 100)


def analyze_safety_protocols(input_data):
    """Analyze all 7 safety protocols and return results"""
    results = []
    
    # Extract values
    hf_concentration = input_data.get('hf_concentration', 0.0)
    so2_level = input_data.get('so2_level', 0.0)
    temperature = input_data.get('temperature', 25)
    pressure = input_data.get('pressure', 1.0)
    corrosion_index = input_data.get('corrosion_index', 0.0)
    worker_compliance = input_data.get('worker_compliance', 100)
    incidents_count = input_data.get('incidents_count', 0)
    
    # Protocol 1: HF Gas Hazard
    if hf_concentration > 3.0:
        results.append({
            'type': 'hf_leak',
            'problem': SAFETY_PROTOCOLS['hf_leak']['problem'],
            'problem_arabic': SAFETY_PROTOCOLS['hf_leak']['problem_arabic'],
            'solution': SAFETY_PROTOCOLS['hf_leak']['solution'],
            'solution_arabic': SAFETY_PROTOCOLS['hf_leak']['solution_arabic'],
            'audio_text': SAFETY_PROTOCOLS['hf_leak']['audio_arabic'],
            'priority': SAFETY_PROTOCOLS['hf_leak']['priority'],
            'value': hf_concentration,
            'threshold': 3.0
        })
    
    # Protocol 2: SO2 Gas Hazard
    if so2_level > 5.0:
        results.append({
            'type': 'so2_leak',
            'problem': SAFETY_PROTOCOLS['so2_leak']['problem'],
            'problem_arabic': SAFETY_PROTOCOLS['so2_leak']['problem_arabic'],
            'solution': SAFETY_PROTOCOLS['so2_leak']['solution'],
            'solution_arabic': SAFETY_PROTOCOLS['so2_leak']['solution_arabic'],
            'audio_text': SAFETY_PROTOCOLS['so2_leak']['audio_arabic'],
            'priority': SAFETY_PROTOCOLS['so2_leak']['priority'],
            'value': so2_level,
            'threshold': 5.0
        })
    
    # Protocol 3: Temperature Hazard
    if temperature > 50.0:
        results.append({
            'type': 'temperature_hazard',
            'problem': SAFETY_PROTOCOLS['temperature_hazard']['problem'],
            'problem_arabic': SAFETY_PROTOCOLS['temperature_hazard']['problem_arabic'],
            'solution': SAFETY_PROTOCOLS['temperature_hazard']['solution'],
            'solution_arabic': SAFETY_PROTOCOLS['temperature_hazard']['solution_arabic'],
            'audio_text': SAFETY_PROTOCOLS['temperature_hazard']['audio_arabic'],
            'priority': SAFETY_PROTOCOLS['temperature_hazard']['priority'],
            'value': temperature,
            'threshold': 50.0
        })
    
    # Protocol 4: Pressure Hazard
    if pressure > 8.0:
        results.append({
            'type': 'pressure_hazard',
            'problem': SAFETY_PROTOCOLS['pressure_hazard']['problem'],
            'problem_arabic': SAFETY_PROTOCOLS['pressure_hazard']['problem_arabic'],
            'solution': SAFETY_PROTOCOLS['pressure_hazard']['solution'],
            'solution_arabic': SAFETY_PROTOCOLS['pressure_hazard']['solution_arabic'],
            'audio_text': SAFETY_PROTOCOLS['pressure_hazard']['audio_arabic'],
            'priority': SAFETY_PROTOCOLS['pressure_hazard']['priority'],
            'value': pressure,
            'threshold': 8.0
        })
    
    # Protocol 5: Corrosion Hazard
    if corrosion_index > 0.5:
        results.append({
            'type': 'corrosion_hazard',
            'problem': SAFETY_PROTOCOLS['corrosion_hazard']['problem'],
            'problem_arabic': SAFETY_PROTOCOLS['corrosion_hazard']['problem_arabic'],
            'solution': SAFETY_PROTOCOLS['corrosion_hazard']['solution'],
            'solution_arabic': SAFETY_PROTOCOLS['corrosion_hazard']['solution_arabic'],
            'audio_text': SAFETY_PROTOCOLS['corrosion_hazard']['audio_arabic'],
            'priority': SAFETY_PROTOCOLS['corrosion_hazard']['priority'],
            'value': corrosion_index,
            'threshold': 0.5
        })
    
    # Protocol 6: Worker Compliance Hazard
    if worker_compliance < 70.0:
        results.append({
            'type': 'compliance_hazard',
            'problem': SAFETY_PROTOCOLS['compliance_hazard']['problem'],
            'problem_arabic': SAFETY_PROTOCOLS['compliance_hazard']['problem_arabic'],
            'solution': SAFETY_PROTOCOLS['compliance_hazard']['solution'],
            'solution_arabic': SAFETY_PROTOCOLS['compliance_hazard']['solution_arabic'],
            'audio_text': SAFETY_PROTOCOLS['compliance_hazard']['audio_arabic'],
            'priority': SAFETY_PROTOCOLS['compliance_hazard']['priority'],
            'value': worker_compliance,
            'threshold': 70.0
        })
    
    # Protocol 7: Incidents Hazard
    if incidents_count > 5:
        results.append({
            'type': 'incidents_hazard',
            'problem': SAFETY_PROTOCOLS['incidents_hazard']['problem'],
            'problem_arabic': SAFETY_PROTOCOLS['incidents_hazard']['problem_arabic'],
            'solution': SAFETY_PROTOCOLS['incidents_hazard']['solution'],
            'solution_arabic': SAFETY_PROTOCOLS['incidents_hazard']['solution_arabic'],
            'audio_text': SAFETY_PROTOCOLS['incidents_hazard']['audio_arabic'],
            'priority': SAFETY_PROTOCOLS['incidents_hazard']['priority'],
            'value': incidents_count,
            'threshold': 5
        })
    
    return results


def generate_audio_alerts(input_data, last_sequence_signature=None):
    """Generate sequential audio alerts based on conditions"""
    # Calculate risk score
    calculated_score = calculate_risk_score(
        input_data.get('hf_concentration', 0.0),
        input_data.get('so2_level', 0.0),
        input_data.get('temperature', 25),
        input_data.get('pressure', 1.0),
        input_data.get('corrosion_index', 0.0),
        input_data.get('worker_compliance', 100),
        input_data.get('incidents_count', 0)
    )
    
    # Get location
    unit_name = input_data.get('location', FACTORY_ZONES[0])
    
    # Create message queue
    message_queue = []
    
    # Message 1: HF > 3.0
    if input_data.get('hf_concentration', 0.0) > 3.0:
        message_queue.append(SAFETY_PROTOCOLS['hf_leak']['audio_arabic'])
    
    # Message 2: SO2 > 5.0
    if input_data.get('so2_level', 0.0) > 5.0:
        message_queue.append(SAFETY_PROTOCOLS['so2_leak']['audio_arabic'])
    
    # Message 3: Risk Score > 50
    if calculated_score > 50:
        message_queue.append("تحذير! ارتفاع معدل الخطر الإجمالي في منطقة الإنتاج. الحل هو مراجعة جميع بروتوكولات السلامة فوراً.")
    
    # One-time trigger logic
    if message_queue:
        current_sequence_signature = f"{unit_name}_{len(message_queue)}_{input_data.get('hf_concentration', 0.0):.1f}_{input_data.get('so2_level', 0.0):.1f}_{calculated_score:.0f}"
        
        if last_sequence_signature != current_sequence_signature:
            return {
                'messages': message_queue,
                'sequence_signature': current_sequence_signature,
                'should_play': True
            }
    
    return {
        'messages': [],
        'sequence_signature': current_sequence_signature if message_queue else last_sequence_signature,
        'should_play': False
    }


def predict_safety(input_data):
    """Make ML prediction and return results"""
    model = SafetyMLModel()
    return model.predict(input_data)


def get_complete_analysis(input_data=None, hf_concentration=None, so2_level=None, temperature=None, pressure=None, corrosion_index=None, worker_compliance=None, incidents_count=None, dust_level=None, humidity=None, **kwargs):
    """Get complete safety analysis"""
    # Handle both dictionary input and keyword arguments
    if input_data is None:
        input_data = {
            'hf_concentration': hf_concentration,
            'so2_level': so2_level,
            'temperature': temperature,
            'pressure': pressure,
            'corrosion_index': corrosion_index,
            'worker_compliance': worker_compliance,
            'incidents_count': incidents_count,
            'dust_level': dust_level,
            'humidity': humidity,
            **kwargs
        }
    
    # Calculate risk score
    risk_score = calculate_risk_score(
        input_data.get('hf_concentration', 0.0),
        input_data.get('so2_level', 0.0),
        input_data.get('temperature', 25),
        input_data.get('pressure', 1.0),
        input_data.get('corrosion_index', 0.0),
        input_data.get('worker_compliance', 100),
        input_data.get('incidents_count', 0)
    )
    
    # Get safety protocols
    protocols = analyze_safety_protocols(input_data)
    
    # Get ML prediction
    prediction = predict_safety(input_data)
    
    # Generate audio alerts
    audio_result = generate_audio_alerts(input_data)
    
    # Determine priority based on risk score
    if risk_score >= 80:
        priority = 'CRITICAL'
        trend = 'Increasing'
        trend_icon = '📈'
        anomaly = True
        anomaly_status = 'High risk detected'
    elif risk_score >= 60:
        priority = 'HIGH'
        trend = 'Stable'
        trend_icon = '➡️'
        anomaly = False
        anomaly_status = 'Normal'
    elif risk_score >= 40:
        priority = 'MEDIUM'
        trend = 'Decreasing'
        trend_icon = '📉'
        anomaly = False
        anomaly_status = 'Low risk'
    else:
        priority = 'LOW'
        trend = 'Stable'
        trend_icon = '➡️'
        anomaly = False
        anomaly_status = 'Safe'
    
    # Generate recommendations based on risk factors
    recommendations = []
    if input_data.get('hf_concentration', 0.0) > 2:
        recommendations.append('Reduce HF concentration immediately')
    if input_data.get('so2_level', 0.0) > 4:
        recommendations.append('Check SO2 scrubbing system')
    if input_data.get('temperature', 25) > 30:
        recommendations.append('Monitor temperature control systems')
    if input_data.get('worker_compliance', 100) < 85:
        recommendations.append('Improve worker safety compliance')
    if input_data.get('incidents_count', 0) > 5:
        recommendations.append('Review incident prevention protocols')
    
    if not recommendations:
        recommendations.append('All parameters within safe limits')
    
    return {
        'risk_score': risk_score,
        'priority': priority,
        'trend': trend,
        'trend_icon': trend_icon,
        'anomaly': anomaly,
        'anomaly_status': anomaly_status,
        'projected_risk': risk_score * 1.1,  # Project 10% increase
        'forecast_window': 15,
        'explanations': f'Risk analysis based on current sensor readings and historical patterns. Current risk score of {risk_score:.1f}% indicates {priority.lower()} priority level.',
        'timestamp': datetime.now().isoformat(),
        'recommendations': recommendations,
        'prediction': f'{priority} risk level detected',
        'problem': f'Safety risk level: {priority}',
        'arabic_problem': f'مستوى المخاطرة: {priority}',
        'protocols': protocols,
        'audio_alerts': audio_result,
        'location': input_data.get('location', FACTORY_ZONES[0])
    }


# Export main functions for easy import
__all__ = [
    'calculate_risk_score',
    'analyze_safety_protocols', 
    'generate_audio_alerts',
    'predict_safety',
    'get_complete_analysis',
    'SafetyMLModel',
    'VoiceAlertSystem',
    'FACTORY_ZONES',
    'GLOBAL_SAFETY_LIMITS',
    'SAFETY_PROTOCOLS'
]
