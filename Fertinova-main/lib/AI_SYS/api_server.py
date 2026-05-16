"""
FastAPI Server for Fertinova Mobile App
Provides REST API endpoints for Flutter app to connect to
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import List, Optional
import sys
import os

# Add current directory to path
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from factory_engine import get_complete_analysis, calculate_risk_score
from mobile_bridge import sync_to_supabase
from shared import FACTORY_ZONES

app = FastAPI(title="Fertinova API", version="1.0.0")

# Configure CORS for mobile access
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Allow all origins for mobile development
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Request/Response Models
class SensorData(BaseModel):
    hf_concentration: float
    so2_level: float
    temperature: float
    pressure: float
    worker_compliance: float
    incidents_count: int
    corrosion_index: float
    dust_level: float
    humidity: float

class AnalysisRequest(BaseModel):
    sensor_data: SensorData

@app.get("/")
async def root():
    """Root endpoint - health check"""
    return {
        "status": "ok",
        "message": "Fertinova API Server is running",
        "version": "1.0.0"
    }

@app.get("/health")
async def health():
    """Health check endpoint"""
    return {
        "status": "healthy",
        "timestamp": "2024-01-01T00:00:00Z",
        "version": "1.0.0",
        "name": "Fertinova API"
    }

@app.post("/analyze")
async def analyze(request: AnalysisRequest):
    """Analyze sensor data and return risk assessment"""
    try:
        print(f"📥 Received analysis request: {request}")
        data = request.sensor_data
        print(f"📊 Sensor data: {data}")
        
        # Use factory_engine to get analysis
        sensor_dict = {
            'hf_concentration': data.hf_concentration,
            'so2_level': data.so2_level,
            'temperature': data.temperature,
            'pressure': data.pressure,
            'worker_compliance': data.worker_compliance,
            'incidents_count': data.incidents_count,
            'corrosion_index': data.corrosion_index,
            'dust_level': data.dust_level,
            'humidity': data.humidity
        }
        print(f"🔧 Calling get_complete_analysis with: {sensor_dict}")
        result = get_complete_analysis(sensor_dict)
        print(f"✅ Analysis result: {result}")
        
        # Sync to Supabase
        sync_data = {
            'hf_concentration': data.hf_concentration,
            'so2_level': data.so2_level,
            'temperature': data.temperature,
            'pressure': data.pressure,
            'worker_compliance': data.worker_compliance,
            'incidents_count': data.incidents_count,
            'corrosion_index': data.corrosion_index,
            'dust_level': data.dust_level,
            'humidity': data.humidity,
            'location': FACTORY_ZONES[0]
        }
        print(f"💾 Syncing to Supabase: {sync_data}")
        sync_to_supabase(sync_data)
        print("✅ Successfully synced to Supabase")
        
        return result
        
    except Exception as e:
        print(f"❌ Error in analyze endpoint: {type(e).__name__}: {e}")
        import traceback
        print(f"📋 Full traceback: {traceback.format_exc()}")
        raise HTTPException(status_code=500, detail=f"{type(e).__name__}: {str(e)}")

@app.get("/history")
async def get_history(limit: int = 50):
    """Get analysis history (placeholder - returns empty list)"""
    return {"records": []}

@app.get("/alerts")
async def get_alerts(limit: int = 50):
    """Get alerts (placeholder - returns empty list)"""
    return {"alerts": []}

@app.get("/protocols")
async def get_protocols():
    """Get safety protocols (placeholder)"""
    return {"protocols": []}

@app.get("/statistics")
async def get_statistics():
    """Get statistics (placeholder)"""
    return {
        "total_analyses": 0,
        "average_risk": 0.0,
        "critical_count": 0,
        "high_count": 0,
        "medium_count": 0,
        "low_count": 0,
        "max_risk": 0.0,
        "min_risk": 0.0
    }

@app.post("/clear-history")
async def clear_history():
    """Clear history (placeholder)"""
    return {"success": True}

@app.post("/clear-alerts")
async def clear_alerts():
    """Clear alerts (placeholder)"""
    return {"success": True}

if __name__ == "__main__":
    import uvicorn
    
    print("=" * 60)
    print("FERTINOVA API SERVER")
    print("=" * 60)
    print("Starting FastAPI server on http://0.0.0.0:8080")
    print("Mobile devices can connect using IP: 192.168.100.69:8080")
    print("=" * 60)
    
    uvicorn.run(app, host="0.0.0.0", port=8080)
