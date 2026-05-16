"""
Test script to check if port 8000 is listening on the local network
Run this script to verify the API server is accessible
"""

import socket
import sys
import requests
from datetime import datetime

LOCAL_IP = "192.168.100.69"
PORT = 8000

def test_socket_connection():
    """Test if port 8000 is open using socket"""
    print(f"Testing socket connection to {LOCAL_IP}:{PORT}...")
    try:
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        sock.settimeout(3)
        result = sock.connect_ex((LOCAL_IP, PORT))
        sock.close()
        
        if result == 0:
            print(f"✅ Port {PORT} is OPEN and listening on {LOCAL_IP}")
            return True
        else:
            print(f"❌ Port {PORT} is NOT open on {LOCAL_IP}")
            return False
    except Exception as e:
        print(f"❌ Socket test failed: {e}")
        return False

def test_http_request():
    """Test if HTTP API is responding"""
    url = f"http://{LOCAL_IP}:{PORT}/"
    print(f"\nTesting HTTP request to {url}...")
    try:
        response = requests.get(url, timeout=5)
        if response.status_code == 200:
            print(f"✅ HTTP API is responding")
            print(f"   Response: {response.json()}")
            return True
        else:
            print(f"⚠️ HTTP returned status code: {response.status_code}")
            return False
    except requests.exceptions.ConnectionError:
        print(f"❌ Connection refused - server may not be running")
        return False
    except requests.exceptions.Timeout:
        print(f"❌ Request timed out - server may be blocking connections")
        return False
    except Exception as e:
        print(f"❌ HTTP test failed: {e}")
        return False

def test_localhost():
    """Test if server is running on localhost"""
    url = "http://127.0.0.1:8000/"
    print(f"\nTesting localhost at {url}...")
    try:
        response = requests.get(url, timeout=5)
        if response.status_code == 200:
            print(f"✅ Server is running on localhost")
            return True
        else:
            print(f"⚠️ Localhost returned status code: {response.status_code}")
            return False
    except Exception as e:
        print(f"❌ Localhost test failed: {e}")
        return False

if __name__ == "__main__":
    print("=" * 60)
    print("PORT 8000 CONNECTIVITY TEST")
    print(f"Time: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
    print(f"Testing IP: {LOCAL_IP}")
    print("=" * 60)
    
    # Test localhost first
    localhost_ok = test_localhost()
    
    # Test network IP
    socket_ok = test_socket_connection()
    http_ok = test_http_request() if socket_ok else False
    
    print("\n" + "=" * 60)
    print("SUMMARY")
    print("=" * 60)
    print(f"Localhost (127.0.0.1:8000): {'✅ OK' if localhost_ok else '❌ FAIL'}")
    print(f"Network ({LOCAL_IP}:{PORT}):  {'✅ OK' if http_ok else '❌ FAIL'}")
    print("=" * 60)
    
    if localhost_ok and not http_ok:
        print("\n💡 Server is running locally but not accessible from network.")
        print("   Possible issues:")
        print("   1. Server not configured to listen on 0.0.0.0")
        print("   2. Windows Firewall blocking port 8000")
        print("   3. Device not on same WiFi network")
    elif not localhost_ok:
        print("\n💡 Server is not running. Start it with:")
        print("   python lib/AI_SYS/api_server.py")
    else:
        print("\n✅ All tests passed! Server is accessible from network.")
