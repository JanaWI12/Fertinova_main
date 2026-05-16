"""
Main Background Service for Fertinova Mobile App Integration
Listens for sensor data, processes through factory_engine, and syncs to Supabase
"""

import sys
import os
import time
import random
import signal
from datetime import datetime

# Add current directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# Import Supabase directly
try:
    from supabase import create_client, Client
    SUPABASE_AVAILABLE = True
except ImportError:
    SUPABASE_AVAILABLE = False
    print("Warning: supabase package not installed")

from mobile_bridge import init_supabase, sync_to_supabase
from shared import FACTORY_ZONES

# Global flag for graceful shutdown
running = True

def signal_handler(signum, frame):
    """Handle shutdown signals gracefully"""
    global running
    print("\nShutdown signal received. Stopping service...")
    running = False

def generate_mock_sensor_data():
    """Generate mock sensor data for testing"""
    # Randomly vary sensor values around safe/unsafe ranges
    return {
        'hf_concentration': random.uniform(0.0, 8.0),
        'so2_level': random.uniform(0.0, 10.0),
        'temperature': random.uniform(20.0, 80.0),
        'pressure': random.uniform(1.0, 11.0),
        'corrosion_index': random.uniform(0.0, 0.8),
        'worker_compliance': random.uniform(50.0, 100.0),
        'incidents_count': random.randint(0, 8),
        'location': random.choice(FACTORY_ZONES)
    }

def run_background_service(interval_seconds=5):
    """
    Run the background service
    
    Args:
        interval_seconds: Time between sensor readings (default: 5 seconds)
    """
    print("=" * 60)
    print("FERTINOVA MOBILE APP - BACKGROUND SERVICE")
    print("=" * 60)
    print(f"Started at: {datetime.now().isoformat()}")
    print(f"Update interval: {interval_seconds} seconds")
    print("-" * 60)
    
    # Initialize Supabase
    if not init_supabase():
        print("Warning: Supabase not initialized. Running in local mode only.")
        print("Sensor data will be processed but not synced to Supabase.")
    else:
        print("Supabase initialized successfully. Ready to sync data.")
    
    print("-" * 60)
    print("Service running. Press Ctrl+C to stop.")
    print("-" * 60)
    
    cycle_count = 0
    
    while running:
        try:
            cycle_count += 1
            print(f"\n[{datetime.now().strftime('%H:%M:%S')}] Cycle #{cycle_count}")
            
            # Read latest sensor data from sensor_readings table
            try:
                if not SUPABASE_AVAILABLE:
                    raise Exception("Supabase not available")
                
                # Initialize Supabase client
                supabase_url = os.getenv('SUPABASE_URL', 'https://nswanmpgssxxwmtghrws.supabase.co')
                supabase_key = os.getenv('SUPABASE_ANON_KEY', 'sb_publishable_FDZB6IwT10PNzGffQMBgSQ_KS-sTG33')
                client = create_client(supabase_url, supabase_key)
                
                latest_reading = client.table('sensor_readings').select('*').order('created_at', desc=True).limit(1).execute()
                
                if latest_reading.data:
                    sensor_data = latest_reading.data[0]
                    print(f"Location: {sensor_data.get('location', 'Unknown')}")
                    print(f"  HF: {sensor_data.get('hf_concentration', 0):.2f} ppm | SO2: {sensor_data.get('so2_level', 0):.2f} ppm")
                    print(f"  Temp: {sensor_data.get('temperature', 0):.1f}°C | Pressure: {sensor_data.get('pressure', 0):.2f} bar")
                    print("  ✓ Read from sensor_readings table")
                else:
                    print("  No data in sensor_readings, using mock data")
                    sensor_data = generate_mock_sensor_data()
                    print(f"Location: {sensor_data['location'].split('|')[0].strip()}")
                    print(f"  HF: {sensor_data['hf_concentration']:.2f} ppm | SO2: {sensor_data['so2_level']:.2f} ppm")
                    print(f"  Temp: {sensor_data['temperature']:.1f}°C | Pressure: {sensor_data['pressure']:.2f} bar")
            except Exception as e:
                print(f"  Error reading sensor_readings: {e}, using mock data")
                sensor_data = generate_mock_sensor_data()
                print(f"Location: {sensor_data['location'].split('|')[0].strip()}")
                print(f"  HF: {sensor_data['hf_concentration']:.2f} ppm | SO2: {sensor_data['so2_level']:.2f} ppm")
                print(f"  Temp: {sensor_data['temperature']:.1f}°C | Pressure: {sensor_data['pressure']:.2f} bar")
            
            # Sync to Supabase (includes factory_engine processing)
            sync_result = sync_to_supabase(sensor_data)
            
            if sync_result.get('success'):
                print("✓ Data synced successfully to all 3 tables")
                # Show individual table results if needed
                results = sync_result.get('results', {})
                for table_name, table_result in results.items():
                    if table_result.get('success'):
                        print(f"  ✓ {table_name}: ID={table_result.get('id')}")
                    else:
                        print(f"  ✗ {table_name}: {table_result.get('error', 'Unknown error')}")
            else:
                print("✗ Sync failed (check logs above)")
                if 'error' in sync_result:
                    print(f"  Error: {sync_result['error']}")
            
            # Wait for next cycle
            print(f"Waiting {interval_seconds} seconds...")
            time.sleep(interval_seconds)
            
        except KeyboardInterrupt:
            print("\nKeyboard interrupt received")
            break
        except Exception as e:
            print(f"Error in cycle: {e}")
            time.sleep(interval_seconds)
    
    print("\nService stopped.")

def run_single_test():
    """Run a single test cycle"""
    print("=" * 60)
    print("FERTINOVA MOBILE APP - SINGLE TEST CYCLE")
    print("=" * 60)
    
    # Initialize Supabase
    if not init_supabase():
        print("Warning: Supabase not initialized")
    else:
        print("Supabase initialized successfully")
    
    # Generate test data
    sensor_data = generate_mock_sensor_data()
    print("\nTest Sensor Data:")
    print(f"  Location: {sensor_data['location']}")
    print(f"  HF Concentration: {sensor_data['hf_concentration']:.2f} ppm")
    print(f"  SO2 Level: {sensor_data['so2_level']:.2f} ppm")
    print(f"  Temperature: {sensor_data['temperature']:.1f}°C")
    print(f"  Pressure: {sensor_data['pressure']:.2f} bar")
    print(f"  Corrosion Index: {sensor_data['corrosion_index']:.2f}")
    print(f"  Worker Compliance: {sensor_data['worker_compliance']:.1f}%")
    print(f"  Incidents Count: {sensor_data['incidents_count']}")
    
    # Sync to Supabase
    print("\nProcessing and syncing...")
    sync_result = sync_to_supabase(sensor_data)
    
    if sync_result.get('success'):
        print("✓ Test completed successfully")
        # Show individual table results
        results = sync_result.get('results', {})
        for table_name, table_result in results.items():
            if table_result.get('success'):
                print(f"  ✓ {table_name}: ID={table_result.get('id')}")
            else:
                print(f"  ✗ {table_name}: {table_result.get('error', 'Unknown error')}")
    else:
        print("✗ Test failed")
        if 'error' in sync_result:
            print(f"  Error: {sync_result['error']}")

if __name__ == "__main__":
    # Register signal handlers for graceful shutdown
    signal.signal(signal.SIGINT, signal_handler)
    signal.signal(signal.SIGTERM, signal_handler)
    
    # Check command line arguments
    if len(sys.argv) > 1 and sys.argv[1] == "--test":
        # Run single test
        run_single_test()
    elif len(sys.argv) > 1 and sys.argv[1] == "--interval":
        # Run with custom interval
        try:
            interval = int(sys.argv[2])
            run_background_service(interval)
        except (ValueError, IndexError):
            print("Invalid interval. Usage: python main.py --interval <seconds>")
            print("Running with default interval of 5 seconds...")
            run_background_service(5)
    else:
        # Run with default interval
        run_background_service(5)
