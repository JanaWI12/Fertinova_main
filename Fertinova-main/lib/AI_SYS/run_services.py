"""
Script to run FastAPI server and background mock data generator simultaneously
for Fertinova Factory Safety System
"""

import subprocess
import sys
import os
import signal
import time

# Get the directory where this script is located
script_dir = os.path.dirname(os.path.abspath(__file__))

# Paths to the services
api_server_path = os.path.join(script_dir, "api_server.py")
background_service_path = os.path.join(script_dir, "main.py")

def run_services():
    """Run both FastAPI server and background service simultaneously"""
    
    print("=" * 70)
    print("FERTINOVA FACTORY SAFETY SYSTEM - SERVICE MANAGER")
    print("=" * 70)
    print(f"Working directory: {script_dir}")
    print("-" * 70)
    
    # Check if files exist
    if not os.path.exists(api_server_path):
        print(f"ERROR: api_server.py not found at {api_server_path}")
        return
    
    if not os.path.exists(background_service_path):
        print(f"ERROR: main.py not found at {background_service_path}")
        return
    
    print("✓ Found api_server.py")
    print("✓ Found main.py")
    print("-" * 70)
    print("Starting services...")
    print("Press Ctrl+C to stop both services")
    print("-" * 70)
    
    # Start FastAPI server
    print("\n[1/2] Starting FastAPI server on http://0.0.0.0:8080...")
    api_process = subprocess.Popen(
        [sys.executable, api_server_path],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1,
        universal_newlines=True
    )
    
    # Give the API server a moment to start
    time.sleep(2)
    
    # Start background service
    print("[2/2] Starting background mock data generator...")
    bg_process = subprocess.Popen(
        [sys.executable, background_service_path],
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
        text=True,
        bufsize=1,
        universal_newlines=True
    )
    
    print("-" * 70)
    print("Both services are running!")
    print("-" * 70)
    print("FastAPI Server: http://0.0.0.0:8080")
    print("API Documentation: http://0.0.0.0:8080/docs")
    print("Background Service: Generating mock sensor data every 5 seconds")
    print("-" * 70)
    
    processes = [api_process, bg_process]
    
    try:
        # Monitor both processes and print their output
        while True:
            # Check if processes are still running
            for i, proc in enumerate(processes):
                if proc.poll() is not None:
                    print(f"\n⚠ Process {i+1} has stopped unexpectedly!")
                    print(f"   Exit code: {proc.returncode}")
            
            # Small sleep to prevent high CPU usage
            time.sleep(0.1)
            
    except KeyboardInterrupt:
        print("\n\n" + "=" * 70)
        print("Shutting down services...")
        print("=" * 70)
        
        # Terminate both processes
        for i, proc in enumerate(processes):
            if proc.poll() is None:  # If still running
                print(f"Stopping service {i+1}...")
                proc.terminate()
                try:
                    proc.wait(timeout=5)
                    print(f"✓ Service {i+1} stopped")
                except subprocess.TimeoutExpired:
                    print(f"✗ Service {i+1} did not stop gracefully, killing...")
                    proc.kill()
                    proc.wait()
        
        print("=" * 70)
        print("All services stopped successfully")
        print("=" * 70)

if __name__ == "__main__":
    run_services()
