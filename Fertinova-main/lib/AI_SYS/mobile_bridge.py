"""
Mobile Bridge - Backend API for Mobile App Integration
Provides clean JSON interface to Fertinova Safety System without Streamlit dependencies
Acts as listener/pusher for Supabase real-time sync
"""

import json
import sys
import os
import asyncio
from datetime import datetime
from typing import Dict, Any, Optional

# Add parent directory to path for imports
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# Import existing logic
from factory_engine import get_complete_analysis, calculate_risk_score, analyze_safety_protocols, generate_audio_alerts
from shared import FACTORY_ZONES, COLORS, SAFETY_PROTOCOLS, RISK_THRESHOLDS

# Try to import Supabase
try:
    from supabase import create_client, Client
    SUPABASE_AVAILABLE = True
except ImportError:
    SUPABASE_AVAILABLE = False
    print("Warning: supabase package not installed. Run: pip install supabase")

# Try to import python-dotenv for environment variables
try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    print("Warning: python-dotenv not installed. Run: pip install python-dotenv")


# Safety Issues Configuration
safetyIssues = [
    {
        'problem': 'Dust Level',
        'solution': 'Activate water sprinklers system',
        'condition': {'field': 'dust_level', 'operator': '>', 'threshold': 50, 'unit': 'mg/m³'}
    },
    {
        'problem': 'Humidity',
        'solution': 'Turn on ventilation fans and air drying systems',
        'condition': {'field': 'humidity', 'operator': '>', 'threshold': 70, 'unit': '%'}
    },
    {
        'problem': 'HF Gas Leak',
        'solution': 'Close supply valves immediately and activate evacuation alarm',
        'condition': {'field': 'hf_concentration', 'operator': '>', 'threshold': 0, 'unit': 'ppm'}
    },
    {
        'problem': 'SO2 Level',
        'solution': 'Activate carbon gas scrubbers',
        'condition': {'field': 'so2_level', 'operator': '>', 'threshold': 5, 'unit': 'ppm'}
    },
    {
        'problem': 'Corrosion Index',
        'solution': 'Schedule preventive maintenance for affected pipes',
        'condition': {'field': 'corrosion_index', 'operator': '>', 'threshold': 0.5, 'unit': 'index'}
    },
    {
        'problem': 'Worker Compliance',
        'solution': 'Send automatic alert to supervisor phone',
        'condition': {'field': 'worker_compliance', 'operator': '<', 'threshold': 100, 'unit': '%'}
    },
    {
        'problem': 'Pressure',
        'solution': 'Open relief valves automatically',
        'condition': {'field': 'pressure', 'operator': 'not_between', 'min': 0.8, 'max': 1.2, 'unit': 'bar'}
    }
]


# Supabase Configuration
SUPABASE_URL = os.getenv('SUPABASE_URL')
SUPABASE_KEY = os.getenv('SUPABASE_KEY')

supabase_client: Optional[Client] = None

def init_supabase():
    """Initialize Supabase client"""
    global supabase_client
    if not SUPABASE_AVAILABLE:
        print("Supabase not available")
        return False
    
    if not SUPABASE_URL or not SUPABASE_KEY:
        print("Missing SUPABASE_URL or SUPABASE_KEY in environment")
        return False
    
    # Validate URL format
    url = SUPABASE_URL.strip()
    if not url.startswith('https://'):
        print(f"ERROR: SUPABASE_URL must start with 'https://'. Current: {url}")
        return False
    
    if not url.endswith('.co'):
        print(f"ERROR: SUPABASE_URL must end with '.co'. Current: {url}")
        return False
    
    # Check for placeholder values
    if 'your-project-id' in url:
        print(f"ERROR: SUPABASE_URL contains placeholder value. Replace 'your-project-id' with your actual Supabase project ID.")
        return False
    
    if 'your-anon-key-here' in SUPABASE_KEY:
        print(f"ERROR: SUPABASE_KEY contains placeholder value. Replace 'your-anon-key-here' with your actual Supabase anon key.")
        return False
    
    try:
        supabase_client = create_client(url, SUPABASE_KEY)
        print("Supabase client initialized successfully")
        return True
    except Exception as e:
        print(f"ERROR: Failed to initialize Supabase: {e}")
        print(f"Please check your SUPABASE_URL: {url}")
        print(f"Common issues:")
        print(f"  - URL is incorrect or project doesn't exist")
        print(f"  - Network connectivity issue")
        print(f"  - Invalid API key")
        return False


def get_risk_color(risk_score: float) -> str:
    """Get color code based on risk score"""
    if risk_score >= RISK_THRESHOLDS['dangerous']:
        return COLORS['dangerous']
    elif risk_score >= RISK_THRESHOLDS['moderate']:
        return COLORS['moderate']
    else:
        return COLORS['safe']


def get_risk_status(risk_score: float) -> str:
    """Get status label based on risk score"""
    if risk_score >= RISK_THRESHOLDS['dangerous']:
        return 'DANGEROUS'
    elif risk_score >= RISK_THRESHOLDS['moderate']:
        return 'MODERATE'
    else:
        return 'SAFE'


def get_safety_analysis(sensor_data):
    """
    Main API function for Mobile App
    
    Args:
        sensor_data (dict): Dictionary containing sensor values
            Required keys: hf_concentration, so2_level, temperature, pressure, 
                         corrosion_index, worker_compliance, incidents_count
            Optional keys: dust_level, humidity, location
    
    Returns:
        dict: JSON-compatible response with:
            - risk_score: Calculated risk score (0-100)
            - active_protocols: List of triggered safety protocols
            - audio_alerts: List of Arabic audio messages
            - priority: Overall risk priority
            - timestamp: Analysis timestamp
            - location: Factory location
    """
    
    try:
        # Ensure all required sensor values are present
        required_sensors = ['hf_concentration', 'so2_level', 'temperature', 'pressure', 
                           'corrosion_index', 'worker_compliance', 'incidents_count']
        
        missing_sensors = [key for key in required_sensors if key not in sensor_data]
        if missing_sensors:
            # Add default values for missing sensors instead of error
            print(f"Warning: Missing sensors {missing_sensors}, using default values")
            sensor_data.setdefault('incidents_count', 0)
            sensor_data.setdefault('corrosion_index', 0.0)
            sensor_data.setdefault('dust_level', 0.0)
            sensor_data.setdefault('humidity', 0.0)
        
        # Add default values for optional sensors
        sensor_data.setdefault('dust_level', 0.0)
        sensor_data.setdefault('humidity', 0.0)
        sensor_data.setdefault('location', FACTORY_ZONES[0])
        
        # Get complete analysis using factory engine
        analysis = get_complete_analysis(sensor_data)
        
        # Get risk color and status
        risk_score = analysis['risk_score']
        risk_color = get_risk_color(risk_score)
        risk_status = get_risk_status(risk_score)
        
        # Format response for mobile app
        response = {
            'status': 'success',
            'risk_score': risk_score,
            'risk_color': risk_color,
            'risk_status': risk_status,
            'priority': analysis.get('priority', analysis.get('prediction', 'MEDIUM')),
            'active_protocols': [],
            'audio_alerts': [],
            'timestamp': analysis.get('timestamp', datetime.now().isoformat()),
            'location': analysis.get('location', sensor_data.get('location', FACTORY_ZONES[0]))
        }
        
        # Process protocols for mobile app
        for protocol in analysis['protocols']:
            protocol_info = {
                'type': protocol['type'],
                'problem_en': protocol['problem'],
                'problem_ar': protocol['problem_arabic'],
                'solution_en': protocol['solution'],
                'solution_ar': protocol['solution_arabic'],
                'priority': protocol['priority'],
                'value': protocol['value'],
                'threshold': protocol['threshold']
            }
            response['active_protocols'].append(protocol_info)
        
        # Process audio alerts for mobile app
        if analysis['audio_alerts']['should_play']:
            response['audio_alerts'] = analysis['audio_alerts']['messages']
        
        return response
        
    except Exception as e:
        return {
            'status': 'error',
            'message': f'Analysis failed: {str(e)}',
            'timestamp': datetime.now().isoformat()
        }


def sync_to_supabase(sensor_data: Dict[str, Any]) -> Dict[str, Any]:
    """
    Process sensor data through factory_engine and sync to 3 Supabase tables
    
    Args:
        sensor_data: Dictionary of sensor values
    
    Returns:
        dict: Success status and results for each table insert
    """
    if supabase_client is None:
        print("Supabase client not initialized")
        return {'success': False, 'error': 'Supabase client not initialized'}
    
    try:
        # Get safety analysis
        analysis = get_safety_analysis(sensor_data)
        
        if analysis['status'] != 'success':
            print(f"Analysis failed: {analysis.get('message')}")
            return {'success': False, 'error': analysis.get('message')}
        
        results = {}
        timestamp = datetime.now().isoformat()
        
        # 1. Insert into sensor_readings table (all raw sensor values)
        sensor_readings_data = {
            'hf_concentration': sensor_data.get('hf_concentration', 0.0),
            'so2_level': sensor_data.get('so2_level', 0.0),
            'temperature': sensor_data.get('temperature', 25),
            'pressure': sensor_data.get('pressure', 1.0),
            'corrosion_index': sensor_data.get('corrosion_index', 0.0),
            'worker_compliance': sensor_data.get('worker_compliance', 100),
            'dust_level': sensor_data.get('dust_level', 0.0),
            'humidity': sensor_data.get('humidity', 0.0),
            'location': analysis['location'],
            'created_at': timestamp
        }
        
        try:
            result1 = supabase_client.table('sensor_readings').insert(sensor_readings_data).execute()
            results['sensor_readings'] = {'success': True, 'id': result1.data[0]['id']}
            print(f"✓ Inserted into sensor_readings table")
        except Exception as e:
            results['sensor_readings'] = {'success': False, 'error': str(e)}
            print(f"✗ Failed to insert into sensor_readings: {e}")
        
        # 2. Insert into risk_analysis table (calculated risk score, status, color, location)
        risk_analysis_data = {
            'risk_score': analysis['risk_score'],
            'risk_status': analysis['risk_status'],
            'risk_color': analysis['risk_color'],
            'location': analysis['location'],
            'progress_percentage': analysis['risk_score'], # Use risk score as progress for now
            'log_message': f"Analysis for {analysis['location']}: {analysis['risk_status']} (Risk: {analysis['risk_score']:.1f}%)",
            'hf_concentration': sensor_data.get('hf_concentration', 0.0),
            'so2_level': sensor_data.get('so2_level', 0.0),
            'temperature': sensor_data.get('temperature', 25),
            'pressure': sensor_data.get('pressure', 1.0),
            'corrosion_index': sensor_data.get('corrosion_index', 0.0),
            'worker_compliance': sensor_data.get('worker_compliance', 100),
            'incidents_count': sensor_data.get('incidents_count', 0),
            'created_at': timestamp
        }
        
        try:
            result2 = supabase_client.table('risk_analysis').insert(risk_analysis_data).execute()
            results['risk_analysis'] = {'success': True, 'id': result2.data[0]['id']}
            print(f"✓ Inserted into risk_analysis table: Risk={analysis['risk_score']:.1f}%, Status={analysis['risk_status']}")
        except Exception as e:
            results['risk_analysis'] = {'success': False, 'error': str(e)}
            print(f"✗ Failed to insert into risk_analysis: {e}")
        
        # 3. Insert into safety_alerts table (active protocols in JSON)
        safety_alerts_data = {
            'active_protocols': json.dumps(analysis['active_protocols']),
            'location': analysis['location'],
            'created_at': timestamp
        }
        
        try:
            result3 = supabase_client.table('safety_alerts').insert(safety_alerts_data).execute()
            results['safety_alerts'] = {'success': True, 'id': result3.data[0]['id']}
            print(f"✓ Inserted into safety_alerts table: {len(analysis['active_protocols'])} protocols")
        except Exception as e:
            results['safety_alerts'] = {'success': False, 'error': str(e)}
            print(f"✗ Failed to insert into safety_alerts: {e}")
        
        # Overall success if all 3 inserts succeeded
        overall_success = all(r.get('success', False) for r in results.values())
        
        print(f"\nSync complete: {sum(1 for r in results.values() if r.get('success'))}/3 tables succeeded")
        
        return {'success': overall_success, 'results': results}
        
    except Exception as e:
        print(f"Supabase sync failed: {e}")
        return {'success': False, 'error': str(e)}


def get_risk_score_only(sensor_data):
    """
    Simplified function for just risk score calculation
    
    Args:
        sensor_data (dict): Sensor values
    
    Returns:
        dict: Risk score and basic info
    """
    try:
        risk_score = calculate_risk_score(
            sensor_data.get('hf_concentration', 0.0),
            sensor_data.get('so2_level', 0.0),
            sensor_data.get('temperature', 25),
            sensor_data.get('pressure', 1.0),
            sensor_data.get('corrosion_index', 0.0),
            sensor_data.get('worker_compliance', 100),
            sensor_data.get('incidents_count', 0)
        )
        
        return {
            'status': 'success',
            'risk_score': risk_score,
            'timestamp': datetime.now().isoformat()
        }
        
    except Exception as e:
        return {
            'status': 'error',
            'message': f'Risk score calculation failed: {str(e)}',
            'timestamp': datetime.now().isoformat()
        }


def get_audio_alerts_only(sensor_data):
    """
    Function to get only audio alerts
    
    Args:
        sensor_data (dict): Sensor values
    
    Returns:
        dict: Audio alert information
    """
    try:
        audio_result = generate_audio_alerts(sensor_data)
        
        return {
            'status': 'success',
            'should_play': audio_result['should_play'],
            'messages': audio_result['messages'],
            'sequence_signature': audio_result['sequence_signature'],
            'timestamp': datetime.now().isoformat()
        }
        
    except Exception as e:
        return {
            'status': 'error',
            'message': f'Audio alert generation failed: {str(e)}',
            'timestamp': datetime.now().isoformat()
        }


# API endpoint examples for documentation
def api_health_check():
    """Health check endpoint"""
    return {
        'status': 'healthy',
        'service': 'Fertinova Mobile Bridge',
        'version': '1.0.0',
        'timestamp': datetime.now().isoformat()
    }


def get_system_info():
    """Get system configuration and limits"""
    from factory_engine import GLOBAL_SAFETY_LIMITS
    
    return {
        'status': 'success',
        'factory_zones': FACTORY_ZONES,
        'safety_limits': GLOBAL_SAFETY_LIMITS,
        'safety_protocols': SAFETY_PROTOCOLS,
        'risk_thresholds': RISK_THRESHOLDS,
        'colors': COLORS,
        'timestamp': datetime.now().isoformat()
    }


# Main execution for testing
if __name__ == "__main__":
    # Initialize Supabase
    if init_supabase():
        print("Supabase initialized")
    else:
        print("Running without Supabase")
    
    # Test data
    test_sensor_data = {
        'hf_concentration': 5.0,
        'so2_level': 6.0,
        'temperature': 60,
        'pressure': 10,
        'corrosion_index': 0.6,
        'worker_compliance': 60,
        'incidents_count': 6,
        'location': FACTORY_ZONES[0]
    }
    
    print("=== Mobile Bridge Test ===")
    result = get_safety_analysis(test_sensor_data)
    print(json.dumps(result, indent=2, ensure_ascii=False))
    
    # Test Supabase sync if available
    if supabase_client:
        print("\n=== Testing Supabase Sync ===")
        sync_success = sync_to_supabase(test_sensor_data)
        print(f"Sync success: {sync_success}")
