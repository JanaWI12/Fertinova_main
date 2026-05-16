"""
Industrial Analytics Suite - Complete Version
High-end data-focused engineering display with all features
"""

import streamlit as st
import plotly.graph_objects as go
import pandas as pd
import numpy as np
import time
import sys
import os
import json
from datetime import datetime

# Add parent directory to path for imports
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from shared import initialize_session_state, FACTORY_ZONES, dominant_hazard_risk

# Import chatbot engine for AI insights
# from engine import get_response  # Commented out - engine.py not available yet

# ─────────────────────────────────────────────
# PAGE CONFIG
# ─────────────────────────────────────────────
# Page configuration
st.set_page_config(
    page_title="Industrial Analytics Suite",
    page_icon="📊",
    layout="wide",
    initial_sidebar_state="expanded"
)

# Auto-refresh page every second to read live_data.json
st.markdown("""
<script>
    setTimeout(function() {
        location.reload();
    }, 1000);
</script>
""", unsafe_allow_html=True)

# ─────────────────────────────────────────────
# COLOR PALETTE - Dark Industrial Theme
# ─────────────────────────────────────────────
COLORS = {
    'bg_dark': '#0E1117',
    'bg_card': '#1a1f3a',
    'bg_lighter': '#252b4a',
    'grid': '#2a3355',
    'neon_blue': '#00d4ff',
    'neon_green': '#00ff88',
    'neon_yellow': '#ffcc00',
    'neon_red': '#ff3366',
    'neon_purple': '#b366ff',
    'metallic': '#4a5568',
    'text_primary': '#ffffff',
    'text_secondary': '#a0aab5'
}

# ─────────────────────────────────────────────
# CUSTOM CSS - Industrial Theme
# ─────────────────────────────────────────────
st.markdown(f"""
<style>
    .stApp {{
        background: {COLORS['bg_dark']};
    }}
    .main {{
        background: linear-gradient(135deg, {COLORS['bg_dark']} 0%, {COLORS['bg_card']} 100%);
    }}
    #MainMenu, footer, header {{ visibility: hidden; }}
    
    .section-title {{
        font-family: 'Segoe UI', sans-serif;
        font-size: 1.4rem;
        font-weight: 700;
        color: {COLORS['neon_blue']};
        text-transform: uppercase;
        letter-spacing: 3px;
        margin-bottom: 1.5rem;
        text-shadow: 0 0 10px rgba(0, 212, 255, 0.3);
    }}
    
    .metric-card {{
        background: linear-gradient(145deg, {COLORS['bg_card']}, {COLORS['bg_lighter']});
        border: 2px solid {COLORS['grid']};
        border-radius: 15px;
        padding: 2rem;
        text-align: center;
        box-shadow: 0 10px 40px rgba(0, 0, 0, 0.5);
        transition: all 0.3s ease;
    }}
    
    .metric-card.safe {{
        border-color: {COLORS['neon_green']};
        box-shadow: 0 0 30px rgba(0, 255, 136, 0.2);
    }}
    
    .metric-card.warning {{
        border-color: {COLORS['neon_yellow']};
        box-shadow: 0 0 30px rgba(255, 204, 0, 0.2);
    }}
    
    .metric-card.danger {{
        border-color: {COLORS['neon_red']};
        box-shadow: 0 0 30px rgba(255, 51, 102, 0.2);
        animation: pulse-danger 2s infinite;
    }}
    
    @keyframes pulse-danger {{
        0%, 100% {{ box-shadow: 0 0 30px rgba(255, 51, 102, 0.2); }}
        50% {{ box-shadow: 0 0 50px rgba(255, 51, 102, 0.4); }}
    }}
    
    .metric-value {{
        font-family: 'Segoe UI', sans-serif;
        font-size: 3.5rem;
        font-weight: 900;
        color: {COLORS['text_primary']};
        line-height: 1;
        margin-bottom: 0.5rem;
    }}
    
    .metric-unit {{
        font-size: 1.2rem;
        color: {COLORS['text_secondary']};
        margin-left: 0.3rem;
    }}
    
    .metric-label {{
        font-size: 0.9rem;
        color: {COLORS['text_secondary']};
        text-transform: uppercase;
        letter-spacing: 2px;
        margin-bottom: 0.5rem;
    }}
    
    .live-indicator {{
        display: inline-flex;
        align-items: center;
        gap: 0.5rem;
        padding: 0.5rem 1.2rem;
        background: rgba(0, 255, 136, 0.1);
        border: 1px solid {COLORS['neon_green']};
        border-radius: 25px;
        font-size: 0.85rem;
        color: {COLORS['neon_green']};
        font-weight: 600;
        text-transform: uppercase;
        letter-spacing: 2px;
    }}
    
    .live-dot {{
        width: 10px;
        height: 10px;
        background: {COLORS['neon_green']};
        border-radius: 50%;
        animation: pulse-live 1.5s infinite;
    }}
    
    @keyframes pulse-live {{
        0%, 100% {{ opacity: 1; }}
        50% {{ opacity: 0.3; }}
    }}
</style>
""", unsafe_allow_html=True)

# ─────────────────────────────────────────────
# INITIALIZE SESSION STATE
# ─────────────────────────────────────────────
initialize_session_state()

# Initialize safe default values if session state is empty
if not hasattr(st.session_state, 'complete_analysis') or not st.session_state.complete_analysis:
    st.session_state.complete_analysis = {
        'temperature': 25.0,
        'hf_concentration': 0.1,
        'so2_level': 0.5,
        'risk_score': 5.0,
        'location': 'Mixing Unit',
        'timestamp': datetime.now()
    }

if not hasattr(st.session_state, 'analysis_history') or not st.session_state.analysis_history:
    st.session_state.analysis_history = [{
        'temperature': 25.0,
        'hf_concentration': 0.1,
        'so2_level': 0.5,
        'risk_score': 5.0,
        'timestamp': datetime.now()
    }]

# Initialize system_active for emergency shutdown
if not hasattr(st.session_state, 'system_active'):
    st.session_state.system_active = True

# Initialize system log for sidebar
if not hasattr(st.session_state, 'system_log'):
    st.session_state.system_log = [
        {'time': datetime.now().strftime('%H:%M:%S'), 'event': 'System initialized'}
    ]

# ─────────────────────────────────────────────
# DATA LOADING FUNCTIONS
# ─────────────────────────────────────────────
def get_analysis_data():
    """Get data from live_data.json or st.session_state.complete_analysis"""
    # Try to read from live_data.json first (from Engineer Portal)
    parent_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    live_data_path = os.path.join(parent_dir, 'live_data.json')
    
    try:
        with open(live_data_path, 'r') as f:
            live_data = json.load(f)
            # Calculate risk score based on current sensor values
            temp = live_data.get('temperature', 25.0)
            hf = live_data.get('hf_concentration', 0.1)
            so2 = live_data.get('so2_level', 0.5)
            
            # Simple risk calculation for Dashboard display
            risk_score = min(100, (hf / 10 * 30) + (so2 / 15 * 25) + (temp / 350 * 25) + 20)
            
            return {
                'temperature': temp,
                'hf_concentration': hf,
                'so2_level': so2,
                'risk_score': risk_score,
                'selected_unit': live_data.get('selected_unit', live_data.get('location', FACTORY_ZONES[0])),
                'location': live_data.get('location', FACTORY_ZONES[0]),
                'timestamp': datetime.fromisoformat(live_data.get('timestamp', datetime.now().isoformat()))
            }
    except Exception as e:
        # Fallback to session state if JSON read fails
        complete = st.session_state.get('complete_analysis', {})
        return {
            'temperature': complete.get('temperature', 25.0),
            'hf_concentration': complete.get('hf_concentration', 0.1),
            'so2_level': complete.get('so2_level', 0.5),
            'risk_score': complete.get('risk_score', 5.0),
            'selected_unit': complete.get('selected_unit', complete.get('location', 'Waiting for Data...')),
            'location': complete.get('location', 'Waiting for Data...'),
            'timestamp': complete.get('timestamp', datetime.now())
        }

def calculate_system_health():
    """Calculate System Health based on average risk from history"""
    if not st.session_state.analysis_history:
        return 100.0  # Perfect health if no data
    
    total_risk = 0
    for entry in st.session_state.analysis_history:
        total_risk += entry.get('risk_score', 0)
    
    avg_risk = total_risk / len(st.session_state.analysis_history)
    health = max(0, 100 - avg_risk)  # Health is inverse of average risk
    
    return health

def get_ai_safety_insights():
    """Get AI Safety Insights by calling the chatbot engine"""
    complete = st.session_state.get('complete_analysis', {})
    
    system_data = {
        'temperature': complete.get('temperature', 25),
        'hf': complete.get('hf_concentration', 0.1),
        'so2': complete.get('so2_level', 0.5),
        'risk_score': complete.get('risk_score', 5),
        'status': 'Safe' if complete.get('risk_score', 5) < 40 else ('Warning' if complete.get('risk_score', 5) < 70 else 'Danger')
    }
    
    query = "What are the current safety recommendations?"
    
    try:
        # response = get_response(query, system_data)  # Commented out - engine.py not available yet
        response = "AI Insights coming soon..."
        return response
    except Exception as e:
        return f"AI Insights unavailable: {str(e)}"

def get_history_dataframe():
    """Convert analysis_history to dataframe for trends"""
    if not st.session_state.analysis_history:
        return pd.DataFrame()
    
    data = []
    for entry in st.session_state.analysis_history:
        data.append({
            'timestamp': entry.get('timestamp', datetime.now()),
            'risk_score': entry.get('risk_score', 0),
            'hf_concentration': entry.get('hf_concentration', 0),
            'so2_level': entry.get('so2_level', 0)
        })
    
    df = pd.DataFrame(data)
    if not df.empty and 'timestamp' in df.columns:
        df['timestamp'] = pd.to_datetime(df['timestamp'])
    
    return df

# ─────────────────────────────────────────────
# CHART CREATION FUNCTIONS
# ─────────────────────────────────────────────
def create_metallic_gauge(value, title, max_value, unit, color_safe, color_warning, color_danger):
    """Create half-circle metallic gauge chart with neon progress arcs"""
    # Determine color based on value
    threshold_high = max_value * 0.7
    threshold_low = max_value * 0.4
    
    if value >= threshold_high:
        color = color_danger
        glow_color = f"rgba(255, 51, 102, 0.3)"
    elif value >= threshold_low:
        color = color_warning
        glow_color = f"rgba(255, 204, 0, 0.3)"
    else:
        color = color_safe
        glow_color = f"rgba(0, 255, 136, 0.3)"
    
    fig = go.Figure(go.Indicator(
        mode="gauge+number",
        value=value,
        domain={'x': [0, 1], 'y': [0, 1]},
        title={'text': title, 'font': {'size': 16, 'color': COLORS['text_primary'], 'family': 'Segoe UI'}},
        gauge={
            'axis': {'range': [0, max_value], 'tickwidth': 1, 'tickcolor': COLORS['metallic']},
            'bar': {'color': color, 'line': {'color': COLORS['metallic'], 'width': 2}},
            'bgcolor': glow_color,
            'borderwidth': 2,
            'bordercolor': COLORS['metallic'],
            'steps': [
                {'range': [0, threshold_low], 'color': f"rgba(0, 255, 136, 0.1)"},
                {'range': [threshold_low, threshold_high], 'color': f"rgba(255, 204, 0, 0.1)"},
                {'range': [threshold_high, max_value], 'color': f"rgba(255, 51, 102, 0.1)"}
            ],
            'threshold': {
                'line': {'color': color, 'width': 3},
                'thickness': 0.6,
                'value': value
            }
        }
    ))
    
    fig.update_layout(
        template='plotly_dark',
        paper_bgcolor='rgba(0,0,0,0)',
        plot_bgcolor='rgba(0,0,0,0)',
        height=200,
        margin=dict(l=10, r=10, t=30, b=10),
        font={'color': COLORS['text_primary']}
    )
    
    return fig


def create_factory_blueprint():
    """Create 2D Factory Blueprint Map with dark blue/grey grid and legend on right"""
    fig = go.Figure()
    
    # Read from live_data.json for real-time updates
    analysis_data = get_analysis_data()
    current_location = analysis_data['location'].lower()
    risk_score = analysis_data['risk_score']
    
    # Check if any sensor exceeds critical limits for RED coloring
    hf = analysis_data['hf_concentration']
    so2 = analysis_data['so2_level']
    temp = analysis_data['temperature']
    
    # Use proper safety limits from shared.py
    HF_LIMIT = 5.0
    SO2_LIMIT = 5.0
    TEMP_LIMIT = 50.0
    
    has_critical_sensor = (hf > HF_LIMIT or so2 > SO2_LIMIT or temp > TEMP_LIMIT)
    
    # Add grid lines for dark blue/grey grid effect
    for i in range(0, 100, 10):
        fig.add_hline(y=i/25, line_color=COLORS['grid'], line_width=0.5, opacity=0.5)
    for i in range(0, 100, 10):
        fig.add_vline(x=i/25, line_color=COLORS['grid'], line_width=0.5, opacity=0.5)
    
    # Determine overall risk level
    if risk_score >= 70:
        overall_risk = 'danger'
    elif risk_score >= 40:
        overall_risk = 'warning'
    else:
        overall_risk = 'safe'
    
    # Zone definitions - use FACTORY_ZONES from shared.py
    exact_zones = FACTORY_ZONES
    
    zone_positions = [
        (1, 3), (3, 3), (5, 3),  # Zone 1, 2, 3
        (1, 2), (3, 2), (5, 2)   # Zone 4, 5, 6
    ]
    
    zones = [
        {'name': zone_name, 'x': pos[0], 'y': pos[1], 'default_color': COLORS['grid'], 'zone_number': i+1}
        for i, (zone_name, pos) in enumerate(zip(exact_zones, zone_positions))
    ]
    
    # Add zone rectangles with dynamic coloring
    for zone in zones:
        # Check if this zone matches the current location (exact match)
        is_current_location = (zone['name'].lower() == current_location.lower())
        
        # Determine zone color based on risk and location match
        if is_current_location:
            if has_critical_sensor:
                zone_color = COLORS['neon_red']
                zone_border = COLORS['neon_red']
                zone_width = 4
                zone_opacity = 0.5
            else:
                zone_color = COLORS['neon_green']
                zone_border = COLORS['neon_green']
                zone_width = 4
                zone_opacity = 0.5
        else:
            zone_color = zone['default_color']
            zone_border = COLORS['grid']
            zone_width = 2
            zone_opacity = 0.3
        
        fig.add_shape(
            type="rect",
            x0=zone['x']-0.4, y0=zone['y']-0.4,
            x1=zone['x']+0.4, y1=zone['y']+0.4,
            line=dict(color=zone_border, width=zone_width),
            fillcolor=zone_color,
            opacity=zone_opacity
        )
        
        # Restore zone labels with proper fallback
        location_selector = st.session_state.get('location_selector', 'Standard Unit')
        
        # Show label for all zones with proper fallback
        if zone['name'] and zone['name'] != 'undefined':
            zone_label = f"Zone {zone['zone_number']}: {zone['name']}"
        else:
            zone_label = f"Zone {zone['zone_number']}: {location_selector}"
        
        fig.add_annotation(
            x=zone['x'], y=zone['y'],
            text=zone_label,
            showarrow=False,
            font=dict(size=8, color=COLORS['text_primary']),
            yshift=10
        )
    
    # Add connecting lines (factory layout)
    fig.add_shape(type="line", x0=1, y0=4, x1=5, y1=4, 
                  line=dict(color=COLORS['grid'], width=2))
    fig.add_shape(type="line", x0=1, y0=3, x1=5, y1=3, 
                  line=dict(color=COLORS['grid'], width=2))
    fig.add_shape(type="line", x0=1, y0=2, x1=5, y1=2, 
                  line=dict(color=COLORS['grid'], width=2))
    fig.add_shape(type="line", x0=1, y0=1, x1=5, y1=1, 
                  line=dict(color=COLORS['grid'], width=2))
    fig.add_shape(type="line", x0=1, y0=1, x1=1, y1=4, 
                  line=dict(color=COLORS['grid'], width=2))
    fig.add_shape(type="line", x0=3, y0=1, x1=3, y1=4, 
                  line=dict(color=COLORS['grid'], width=2))
    fig.add_shape(type="line", x0=5, y0=1, x1=5, y1=4, 
                  line=dict(color=COLORS['grid'], width=2))
    
    # Add legend on the right side
    legend_x = 6.2
    fig.add_annotation(
        x=legend_x, y=4.5,
        text="● Active (Blue)",
        showarrow=False,
        font=dict(size=11, color=COLORS['neon_blue']),
        xref='x', yref='y'
    )
    fig.add_annotation(
        x=legend_x, y=4.1,
        text="○ Inactive",
        showarrow=False,
        font=dict(size=11, color=COLORS['text_secondary']),
        xref='x', yref='y'
    )
    fig.add_annotation(
        x=legend_x, y=3.7,
        text="● Safe (Green)",
        showarrow=False,
        font=dict(size=11, color=COLORS['neon_green']),
        xref='x', yref='y'
    )
    fig.add_annotation(
        x=legend_x, y=3.3,
        text="● Warning (Yellow)",
        showarrow=False,
        font=dict(size=11, color=COLORS['neon_yellow']),
        xref='x', yref='y'
    )
    fig.add_annotation(
        x=legend_x, y=2.9,
        text="● Danger (Red)",
        showarrow=False,
        font=dict(size=11, color=COLORS['neon_red']),
        xref='x', yref='y'
    )
    
    fig.update_layout(
        template='plotly_dark',
        paper_bgcolor='rgba(0,0,0,0)',
        plot_bgcolor=COLORS['bg_dark'],
        height=400,
        margin=dict(l=20, r=120, t=40, b=20),
        xaxis=dict(showgrid=False, showticklabels=False, range=[0, 7.5]),
        yaxis=dict(showgrid=False, showticklabels=False, range=[0, 5]),
        showlegend=False,
        title_font=dict(size=18, color=COLORS['neon_blue'])
    )
    
    return fig

def create_risk_trend_chart(df):
    """Create Real-Time Risk Trend line chart with glowing line"""
    if df.empty:
        fig = go.Figure()
        fig.update_layout(
            template='plotly_dark',
            paper_bgcolor='rgba(0,0,0,0)',
            plot_bgcolor=COLORS['bg_card'],
            height=300,
            title_font=dict(size=18, color=COLORS['text_primary']),
            title_text='Risk History',
            xaxis=dict(showgrid=True, gridcolor=COLORS['grid'], title='Time'),
            yaxis=dict(showgrid=True, gridcolor=COLORS['grid'], title='Risk Score', range=[0, 100]),
            showlegend=False
        )
        fig.add_annotation(
            x=0.5, y=0.5,
            text="Waiting for Data...",
            showarrow=False,
            font=dict(size=16, color=COLORS['text_secondary']),
            xref='paper', yref='paper'
        )
        return fig
    
    fig = go.Figure()
    
    fig.add_trace(go.Scatter(
        x=df['timestamp'],
        y=df['risk_score'],
        mode='lines+markers',
        name='Risk Score',
        line=dict(color=COLORS['neon_blue'], width=4),
        marker=dict(size=8, color=COLORS['neon_blue'], line=dict(width=2, color=COLORS['text_primary'])),
        fill='tozeroy',
        fillcolor=f"rgba(0, 212, 255, 0.15)"
    ))
    
    fig.add_hline(y=70, line_dash="dash", line_color=COLORS['neon_red'], 
                  annotation_text="CRITICAL")
    fig.add_hline(y=40, line_dash="dash", line_color=COLORS['neon_yellow'], 
                  annotation_text="WARNING")
    
    fig.update_layout(
        template='plotly_dark',
        paper_bgcolor='rgba(0,0,0,0)',
        plot_bgcolor=COLORS['bg_card'],
        height=300,
        title_font=dict(size=18, color=COLORS['text_primary']),
        title_text='Risk History',
        xaxis=dict(showgrid=True, gridcolor=COLORS['grid'], title='Time'),
        yaxis=dict(showgrid=True, gridcolor=COLORS['grid'], title='Risk Score', range=[0, 100]),
        showlegend=False,
        hovermode='x unified'
    )
    
    return fig

def create_safety_donut_chart():
    """Create Dynamic Safety Gauge showing ratio of Safe Zones vs. Danger Zones"""
    # Read current data for real-time zone status
    analysis_data = get_analysis_data()
    current_location = analysis_data['selected_unit'].lower()
    risk_score = analysis_data['risk_score']
    
    # Define all factory zones - use FACTORY_ZONES from shared.py
    all_zones = [zone.lower().split(' | ')[0] for zone in FACTORY_ZONES]
    
    # Determine which zones are in danger based on sensor thresholds
    danger_zones = 0
    safe_zones = 0
    
    # Check current zone first
    hf = analysis_data['hf_concentration']
    so2 = analysis_data['so2_level']
    temp = analysis_data['temperature']
    
    # Critical thresholds
    if hf > 5.0 or so2 > 5.0 or temp > 50:
        danger_zones = 1
        safe_zones = 5
    else:
        danger_zones = 0
        safe_zones = 6
    
    # Calculate percentages
    total_zones = 6
    safe_percentage = (safe_zones / total_zones) * 100
    danger_percentage = (danger_zones / total_zones) * 100
    
    # Determine center text and colors based on status
    if danger_zones == 0:
        center_text = "SYSTEM SECURE<br>النظام آمن"
        center_color = COLORS['neon_green']
        primary_color = COLORS['neon_green']
        secondary_color = COLORS['neon_green']
    else:
        center_text = "CRITICAL<br>خطر نشط"
        center_color = '#ff0000'  # Bright Red
        primary_color = COLORS['neon_green']
        secondary_color = '#ff0000'  # Bright Red
    
    # Create donut chart with high-contrast colors
    fig = go.Figure(data=[go.Pie(
        values=[safe_percentage, danger_percentage],
        marker=dict(colors=[primary_color, secondary_color]),
        hole=0.6,
        textinfo='none',
        showlegend=False,
        sort=False
    )])
    
    # Add center annotation with larger, clearer text
    fig.add_annotation(
        x=0.5, y=0.5,
        text=f"{center_text}<br><span style='font-size:20px; font-weight: bold;'>{safe_percentage:.0f}%</span>",
        showarrow=False,
        font=dict(size=24, color=center_color, family='Arial Black')
    )
    
    # Update layout with deep grey background and high contrast
    fig.update_layout(
        template='plotly_dark',
        paper_bgcolor='rgba(0,0,0,0)',
        plot_bgcolor='#2d3748',  # Deep Grey background
        height=300,
        margin=dict(l=20, r=20, t=40, b=20),
        font=dict(size=14, color='#ffffff')  # White text for clarity
    )
    
    return fig

def create_gas_compliance_chart():
    """Create Horizontal Bar Chart for Gas Compliance (HF and SO2) - bars grow to the right"""
    # Read from live_data.json for real-time updates
    analysis_data = get_analysis_data()
    hf_level = analysis_data['hf_concentration']
    so2_level = analysis_data['so2_level']
    
    # Safety limits (matching Engineer Portal)
    hf_limit = 2.0
    so2_limit = 5.0
    
    # Determine bar colors (Bright Red if exceeds limit)
    hf_color = '#FF0000' if hf_level > hf_limit else COLORS['neon_green']
    so2_color = '#FF0000' if so2_level > so2_limit else COLORS['neon_green']
    
    fig = go.Figure()
    
    fig.add_trace(go.Bar(
        y=['HF Concentration'],
        x=[hf_level],
        name='HF Level',
        orientation='h',
        marker=dict(color=hf_color, line=dict(width=2, color=COLORS['text_primary'])),
        text=[f"{hf_level:.1f} ppm"],
        textposition='outside'
    ))
    
    fig.add_trace(go.Bar(
        y=['SO2 Level'],
        x=[so2_level],
        name='SO2 Level',
        orientation='h',
        marker=dict(color=so2_color, line=dict(width=2, color=COLORS['text_primary'])),
        text=[f"{so2_level:.1f} ppm"],
        textposition='outside'
    ))
    
    fig.add_vline(x=hf_limit, line_dash="dash", line_color=COLORS['neon_yellow'], annotation_text=f"HF Limit: {hf_limit} ppm")
    fig.add_vline(x=so2_limit, line_dash="dash", line_color=COLORS['neon_yellow'], annotation_text=f"SO2 Limit: {so2_limit} ppm")
    
    fig.update_layout(
        template='plotly_dark',
        paper_bgcolor='rgba(0,0,0,0)',
        plot_bgcolor=COLORS['bg_card'],
        height=300,
        title_font=dict(size=18, color=COLORS['text_primary']),
        title_text='Hazardous Levels',
        yaxis=dict(showgrid=False, title='Gas Type'),
        xaxis=dict(showgrid=True, gridcolor=COLORS['grid'], title='Concentration (ppm)', range=[0, max(so2_limit, hf_limit, so2_level, hf_level) * 1.5]),
        showlegend=False,
        hovermode='y unified'
    )
    
    return fig

def create_zone_status_table():
    """Create Zone Status Summary Data Table with Zone, Risk Score, and Status columns using live data"""
    # Get live data from session state
    prediction = st.session_state.get('prediction', {})
    input_data = st.session_state.get('input_data', {})
    location_selector = st.session_state.get('location_selector', FACTORY_ZONES[0])
    
    # Use global Risk Score from session state (no local calculations)
    current_location = location_selector
    risk_score = st.session_state.get('global_risk_score', 0)
    
    # Debug: Print current values to verify sync
    print(f"Dashboard - shared_risk_score: {risk_score}, location_selector: {location_selector}")
    
    # Determine status based on live risk score
    if risk_score > 70:
        overall_risk = 'CRITICAL'
    elif risk_score >= 40:
        overall_risk = 'MEDIUM'
    else:
        overall_risk = 'NORMAL'
    
    # Use exactly the 6 units from shared.FACTORY_ZONES
    zones = FACTORY_ZONES
    
    zone_data = []
    for zone in zones:
        # Check if this zone is the currently selected one
        is_current = (zone == current_location)
        
        if is_current:
            # Use live data for current location
            status = overall_risk
            zone_risk = risk_score
        else:
            # Show normal status for other locations (no dummy data)
            status = 'Normal'
            zone_risk = 0
        
        zone_data.append({'Zone': zone, 'Risk Score': zone_risk, 'Status': status})
    
    return pd.DataFrame(zone_data), current_location, overall_risk

def create_risk_probability_chart():
    """Create Risk Probability Area Chart for next 6 hours"""
    complete = st.session_state.get('complete_analysis', {})
    current_risk = complete.get('risk_score', 5)
    temperature = complete.get('temperature', 25)
    
    base_risk = current_risk
    temp_factor = (temperature - 25) / 100
    risk_trend = temp_factor * 10
    
    hours = list(range(7))
    risk_values = []
    for hour in hours:
        predicted_risk = base_risk + (risk_trend * hour)
        predicted_risk = min(100, max(0, predicted_risk))
        risk_values.append(predicted_risk)
    
    fig = go.Figure()
    fig.add_trace(go.Scatter(
        x=hours, y=risk_values, mode='lines', fill='tozeroy',
        name='Risk Probability',
        line=dict(color=COLORS['neon_purple'], width=3),
        fillcolor=f"rgba(179, 102, 255, 0.3)"
    ))
    fig.add_hline(y=70, line_dash="dash", line_color=COLORS['neon_red'], annotation_text="CRITICAL")
    fig.update_layout(
        template='plotly_dark',
        paper_bgcolor='rgba(0,0,0,0)',
        plot_bgcolor=COLORS['bg_card'],
        height=300,
        title_font=dict(size=18, color=COLORS['text_primary']),
        xaxis=dict(showgrid=True, gridcolor=COLORS['grid'], title='Hours from Now'),
        yaxis=dict(showgrid=True, gridcolor=COLORS['grid'], title='Risk Probability (%)', range=[0, 100]),
        showlegend=False,
        hovermode='x unified'
    )
    return fig

def create_risk_heatmap():
    """Create Risk Heatmap showing average risk per zone over time"""
    # Use historical data to create a simple heatmap
    if not st.session_state.analysis_history:
        # Return empty heatmap if no data
        fig = go.Figure()
        fig.update_layout(
            template='plotly_dark',
            paper_bgcolor='rgba(0,0,0,0)',
            plot_bgcolor=COLORS['bg_card'],
            height=200,
            margin=dict(l=20, r=20, t=40, b=20)
        )
        fig.add_annotation(
            x=0.5, y=0.5,
            text="Waiting for Data...",
            showarrow=False,
            font=dict(size=16, color=COLORS['text_secondary']),
            xref='paper', yref='paper'
        )
        return fig
    
    # Create a grid representing the FACTORY_ZONES
    zones = FACTORY_ZONES
    
    # Get latest risk from history
    latest_risk = st.session_state.analysis_history[-1].get('risk_score', 5)
    
    # Create heatmap matrix (3 rows x 4 columns)
    z_values = [[latest_risk, latest_risk, latest_risk, latest_risk],
                [latest_risk, latest_risk, latest_risk, latest_risk],
                [latest_risk, latest_risk, latest_risk, latest_risk]]
    
    fig = go.Figure(data=go.Heatmap(
        z=z_values,
        x=['Zone 1-4', 'Zone 5-8', 'Zone 9-12'],
        y=['Row 1', 'Row 2', 'Row 3'],
        colorscale=[[0, COLORS['neon_green']], [0.5, COLORS['neon_yellow']], [1, COLORS['neon_red']]],
        showscale=True,
        colorbar=dict(title='Risk Score')
    ))
    
    fig.update_layout(
        template='plotly_dark',
        paper_bgcolor='rgba(0,0,0,0)',
        plot_bgcolor=COLORS['bg_card'],
        height=200,
        margin=dict(l=20, r=20, t=40, b=20)
    )
    
    return fig

def check_predictive_alert():
    """Check for predictive alerts based on temperature trend"""
    if not st.session_state.analysis_history or len(st.session_state.analysis_history) < 3:
        return None, None
    
    # Get last 3 temperature readings
    last_3 = st.session_state.analysis_history[-3:]
    temps = [entry.get('temperature', 25) for entry in last_3]
    
    # Check if all 3 are above threshold (e.g., 200°C)
    threshold = 200
    if all(temp > threshold for temp in temps):
        # Check if trend is increasing
        if temps[2] > temps[1] > temps[0]:
            return 'Critical', 'Potential Equipment Fatigue Detected - Temperature rising above 200°C'
    
    return None, None

def add_system_log(event):
    """Add event to system log"""
    new_entry = {
        'time': datetime.now().strftime('%H:%M:%S'),
        'event': event
    }
    st.session_state.system_log.append(new_entry)
    # Keep only last 10 entries
    if len(st.session_state.system_log) > 10:
        st.session_state.system_log = st.session_state.system_log[-10:]

def calculate_emission_level():
    """Calculate emission level from SO2 and HF levels"""
    complete = st.session_state.get('complete_analysis', {})
    hf = complete.get('hf_concentration', 0.1)
    so2 = complete.get('so2_level', 0.5)
    
    # Simple emission index calculation
    emission_index = (hf * 10 + so2 * 5) / 10  # Normalized to 0-100 scale
    
    return emission_index

# Header
st.markdown(f"""
<div style='text-align: center; margin-bottom: 2rem; padding: 1.5rem; position: relative;'>
    <h1 style='font-size: 2.5rem; font-weight: 900; color: {COLORS["neon_blue"]}; 
                text-transform: uppercase; letter-spacing: 4px; margin-bottom: 0.5rem;'>
        📊 Industrial Analytics Suite
    </h1>
    <p style='font-size: 1rem; color: {COLORS['text_secondary']}; margin-bottom: 1rem;'>
        High-End Engineering Display
    </p>
    <span class='live-indicator'>
        <span class='live-dot'></span>
        LIVE MONITORING
    </span>
    <div style='position: absolute; top: 1rem; right: 1rem;'>
        <span style='background: rgba(0, 255, 136, 0.2); color: {COLORS['neon_green']}; 
                    padding: 0.5rem 1rem; border: 2px solid {COLORS['neon_green']}; 
                    border-radius: 25px; font-size: 0.85rem; font-weight: 700; 
                    letter-spacing: 2px; box-shadow: 0 0 20px rgba(0, 255, 136, 0.5);'>
            SYSTEM ONLINE
        </span>
    </div>
</div>
""", unsafe_allow_html=True)

# Sidebar
with st.sidebar:
    st.markdown(f"<h3 style='color: {COLORS['neon_blue']};'>⚙️ Settings</h3>", unsafe_allow_html=True)
    
    st.divider()
    
    # Download CSV button
    if st.button("📥 Export Current Session Log", use_container_width=True):
        if st.session_state.analysis_history:
            df = pd.DataFrame(st.session_state.analysis_history)
            csv = df.to_csv(index=False)
            st.download_button(
                label="Download Report",
                data=csv,
                file_name=f'analysis_report_{datetime.now().strftime("%Y%m%d_%H%M%S")}.csv',
                mime='text/csv'
            )
        else:
            st.warning("No data available")
    
    st.divider()
    
    # Emergency Shutdown button
    if st.button("🚨 EMERGENCY SHUTDOWN", use_container_width=True, type="primary"):
        st.session_state.system_active = False
        st.error("EMERGENCY SHUTDOWN INITIATED")
        st.warning("Contact safety personnel immediately")
    
    # System Restart button (only show if system is halted)
    if not st.session_state.system_active:
        if st.button("🔄 SYSTEM RESTART", use_container_width=True):
            st.session_state.system_active = True
            st.success("System restarted successfully")
            st.rerun()
    
    st.divider()
    
    # Data status
    data = get_analysis_data()
    system_health = calculate_system_health()
    
    st.markdown(f"""
    <div style='padding: 1rem; background: {COLORS['bg_card']}; border-radius: 10px;'>
        <div style='color: {COLORS['text_secondary']}; font-size: 0.85rem; margin-bottom: 0.5rem;'>LATEST READING</div>
        <div style='color: {COLORS['text_primary']}; font-size: 0.9rem;'>
            Temp: <strong>{data['temperature']:.1f}°C</strong><br>
            HF: <strong>{data['hf_concentration']:.1f} ppm</strong><br>
            SO2: <strong>{data['so2_level']:.1f} ppm</strong><br>
            Risk: <strong>{data['risk_score']:.1f}%</strong>
        </div>
    </div>
    """, unsafe_allow_html=True)
    
    st.markdown("<br>", unsafe_allow_html=True)
    
    # System Health
    health_color = COLORS['neon_green'] if system_health >= 70 else (COLORS['neon_yellow'] if system_health >= 40 else COLORS['neon_red'])
    st.markdown(f"""
    <div style='padding: 1rem; background: {COLORS['bg_card']}; border: 2px solid {health_color}; border-radius: 10px;'>
        <div style='color: {COLORS['text_secondary']}; font-size: 0.85rem; margin-bottom: 0.5rem;'>SYSTEM HEALTH</div>
        <div style='color: {health_color}; font-size: 2rem; font-weight: 700;'>
            {system_health:.1f}%
        </div>
    </div>
    """, unsafe_allow_html=True)
    
    st.divider()
    
    # System Activity Log (compact, closed by default)
    with st.expander("� System Activity Log", expanded=False):
        log_entries = st.session_state.get('system_log', [])
        for entry in log_entries[-5:]:
            st.markdown(f"""
            <div style='padding: 0.3rem; background: {COLORS['bg_lighter']}; border-radius: 3px; margin-bottom: 0.3rem;'>
                <span style='color: {COLORS['neon_yellow']}; font-size: 0.7rem;'>{entry['time']}</span><br>
                <span style='color: {COLORS['text_primary']}; font-size: 0.75rem;'>{entry['event']}</span>
            </div>
            """, unsafe_allow_html=True)
    
    st.divider()
    
    # Environmental Status
    emission_level = calculate_emission_level()
    emission_color = COLORS['neon_green'] if emission_level < 30 else (COLORS['neon_yellow'] if emission_level < 60 else COLORS['neon_red'])
    st.markdown(f"""
    <div style='padding: 1rem; background: {COLORS['bg_card']}; border: 2px solid {COLORS['grid']}; border-radius: 10px;'>
        <div style='color: {COLORS['text_secondary']}; font-size: 0.85rem; margin-bottom: 0.5rem;'>EMISSION LEVEL</div>
        <div style='color: {emission_color}; font-size: 1.5rem; font-weight: 700;'>
            {emission_level:.1f} ppm
        </div>
        <div style='color: {COLORS['text_secondary']}; font-size: 0.75rem; margin-top: 0.5rem;'>
            Carbon Footprint Index
        </div>
    </div>
    """, unsafe_allow_html=True)

# Placeholders for smooth updates
top_row = st.empty()
middle_row = st.empty()
bottom_row = st.empty()
analytics_row = st.empty()
event_log_row = st.empty()

# Main render - State-driven (instant updates when session_state changes)
try:
    # Load data
    data = get_analysis_data()
    history_df = get_history_dataframe()
    
    # Check if system is halted
    if not st.session_state.system_active:
        # Show SYSTEM HALTED overlay
        st.markdown(f"""
        <div style='position: fixed; top: 0; left: 0; right: 0; bottom: 0; 
                    background: rgba(0, 0, 0, 0.9); z-index: 9999; 
                    display: flex; align-items: center; justify-content: center;'>
            <div style='text-align: center;'>
                <h1 style='font-size: 4rem; color: {COLORS['neon_red']}; 
                            font-weight: 900; text-transform: uppercase; letter-spacing: 10px;'>
                    ⚠️ SYSTEM HALTED
                </h1>
                <p style='font-size: 1.5rem; color: {COLORS['text_primary']}; margin-top: 1rem;'>
                    Emergency Shutdown Active
                </p>
                <p style='font-size: 1rem; color: {COLORS['text_secondary']}; margin-top: 0.5rem;'>
                    Use the sidebar to restart the system
                </p>
            </div>
        </div>
        """, unsafe_allow_html=True)
        
        # Set all values to zero when halted
        data = {
            'temperature': 0,
            'hf_concentration': 0,
            'so2_level': 0,
            'risk_score': 0,
            'location': 'SYSTEM HALTED',
            'timestamp': datetime.now()
        }
    
    # TOP ROW: 4 Half-Circle Metallic Gauge Charts
    with top_row.container():
        col1, col2, col3, col4 = st.columns(4)
        
        with col1:
            # Pull risk score directly from global session state
            risk_score = st.session_state.get('global_risk_score', 0.0)
            fig_risk = create_metallic_gauge(
                risk_score,
                'Risk',
                100,
                '%',
                COLORS['neon_green'],
                COLORS['neon_yellow'],
                COLORS['neon_red']
            )
            st.plotly_chart(fig_risk, use_container_width=True)
        
        with col2:
            # Pull temperature directly from session state
            temperature = st.session_state.get('temperature', 25)
            fig_temp = create_metallic_gauge(
                temperature,
                'Temp',
                400,
                '°C',
                COLORS['neon_green'],
                COLORS['neon_yellow'],
                COLORS['neon_red']
            )
            st.plotly_chart(fig_temp, use_container_width=True)
        
        with col3:
            # Pull HF concentration directly from session state
            hf_concentration = st.session_state.get('hf_concentration', 0.0)
            fig_hf = create_metallic_gauge(
                hf_concentration,
                'HF',
                20,
                'ppm',
                COLORS['neon_green'],
                COLORS['neon_yellow'],
                COLORS['neon_red']
            )
            st.plotly_chart(fig_hf, use_container_width=True)
        
        with col4:
            # Pull SO2 level directly from session state
            so2_level = st.session_state.get('so2_level', 0.0)
            fig_so2 = create_metallic_gauge(
                so2_level,
                'SO2',
                20,
                'ppm',
                COLORS['neon_green'],
                COLORS['neon_yellow'],
                COLORS['neon_red']
            )
            st.plotly_chart(fig_so2, use_container_width=True)
    
    st.markdown("<br>", unsafe_allow_html=True)
    
    # STATUS BAR: Wide slim green-bordered box
    risk_score = data['risk_score']
    
    # Fix undefined title with proper fallback logic
    selected_unit_name = data.get('selected_unit', data.get('location', st.session_state.get('location_selector', 'Global Overview | نظرة عامة')))
    
    # Additional fallback for empty data
    if not selected_unit_name or selected_unit_name == 'Waiting for Data...':
        selected_unit_name = 'System Monitor | مراقب النظام'
    
    if risk_score >= 70:
        status_text = f"⚠️ Alert: High Risk in {selected_unit_name}"
        status_color = COLORS['neon_red']
    elif risk_score >= 40:
        status_text = f"⚡ Warning: Elevated Risk in {selected_unit_name}"
        status_color = COLORS['neon_yellow']
    else:
        status_text = f"✅ Status: All Zones Secured in {selected_unit_name}"
        status_color = COLORS['neon_green']
    
    st.markdown(f"""
    <div style='text-align: center; padding: 0.8rem; background: {COLORS['bg_card']}; 
                border: 2px solid {status_color}; border-radius: 8px; margin-bottom: 1rem;'>
        <span style='font-size: 1.2rem; font-weight: 700; color: {status_color}; letter-spacing: 2px;'>
            {status_text}
        </span>
    </div>
    """, unsafe_allow_html=True)
    
    # MIDDLE ROW: Factory Blueprint Map
    with middle_row.container():
        st.markdown(f"<div class='section-title'>🏭 Facility Strategic Layout</div>", unsafe_allow_html=True)
        fig_blueprint = create_factory_blueprint()
        st.plotly_chart(fig_blueprint, use_container_width=True)
    
    st.markdown("<br>", unsafe_allow_html=True)
    
    # BOTTOM ROW: Two Columns - Gas Monitoring + Risk Trend
    with bottom_row.container():
        col1, col2 = st.columns(2)
        
        with col1:
            st.markdown(f"<div class='section-title'>🧪 Hazardous Gas Concentration</div>", unsafe_allow_html=True)
            fig_gas = create_gas_compliance_chart()
            st.plotly_chart(fig_gas, use_container_width=True)
        
        with col2:
            st.markdown(f"<div class='section-title'>💎 REAL-TIME RISK TREND</div>", unsafe_allow_html=True)
            fig_trend = create_risk_trend_chart(history_df)
            st.plotly_chart(fig_trend, use_container_width=True)
    
    st.markdown("<br>", unsafe_allow_html=True)
    
    # SECOND BOTTOM ROW: Donut Chart + Zone Status Summary Table
    with analytics_row.container():
        col1, col2 = st.columns(2)
        
        with col1:
            st.markdown(f"<div class='section-title'>📊 Safety Distribution Overview</div>", unsafe_allow_html=True)
            fig_donut = create_safety_donut_chart()
            st.plotly_chart(fig_donut, use_container_width=True)
        
        with col2:
            st.markdown(f"<div class='section-title'>📋 ZONE STATUS SUMMARY</div>", unsafe_allow_html=True)
            zone_df, current_loc, overall_risk = create_zone_status_table()
            
            # Custom Dark Metallic Styled Table
            st.markdown("""
            <style>
            .metallic-table {
                background: linear-gradient(135deg, #1e3a5f 0%, #2d4a6f 100%);
                border: 2px solid #4a5568;
                border-radius: 12px;
                padding: 10px;
                margin: 5px 0;
                box-shadow: 0 6px 12px rgba(0, 0, 0, 0.4);
            }
            .metallic-table table {
                width: 100%;
                border-collapse: collapse;
                color: #ffffff;
                font-family: 'Segoe UI', sans-serif;
            }
            .metallic-table th {
                background: linear-gradient(135deg, #374151 0%, #4b5563 100%);
                color: #ffffff;
                font-weight: bold;
                font-size: 0.85rem;
                padding: 8px;
                text-align: left;
                border-bottom: 2px solid #6b7280;
            }
            .metallic-table td {
                padding: 6px 8px;
                border-bottom: 1px solid #4a5568;
                font-size: 0.8rem;
                color: #ffffff !important;
            }
            .metallic-table .zone-name {
                color: #00d4ff !important;
                font-weight: bold;
            }
            .risk-high { color: #ef4444; font-weight: bold; }
            .risk-medium { color: #f59e0b; font-weight: bold; }
            .risk-low { color: #22c55e; font-weight: bold; }
            .status-safe { color: #22c55e; }
            .status-warning { color: #f59e0b; }
            .status-danger { color: #ef4444; }
            </style>
            """, unsafe_allow_html=True)
            
            # Build HTML table with string concatenation to avoid f-string issues
            table_html = "<div class='metallic-table'><table>"
            table_html += "<thead><tr><th>Zone</th><th>Risk %</th><th>Status</th></tr></thead><tbody>"
            
            for _, row in zone_df.iterrows():
                zone = str(row['Zone'])
                risk = float(row['Risk Score'])
                status = str(row['Status'])
                
                # Determine status icon and color
                if status == 'CRITICAL':
                    status_icon = "🚨"
                    status_class = "status-danger"
                elif status == 'MEDIUM':
                    status_icon = "⚠️"
                    status_class = "status-warning"
                else:
                    status_icon = "✅"
                    status_class = "status-safe"
                
                # Determine risk color class
                if risk > 70:
                    risk_class = "risk-high"
                elif risk >= 40:
                    risk_class = "risk-medium"
                else:
                    risk_class = "risk-low"
                
                # Build table row with proper escaping
                table_html += "<tr>"
                table_html += f"<td class='zone-name'>{zone}</td>"
                table_html += f"<td class='{risk_class}'>{risk:.1f}%</td>"
                table_html += f"<td class='{status_class}'>{status_icon} {status}</td>"
                table_html += "</tr>"
            
            table_html += "</tbody></table></div>"
            
            # Render HTML table
            st.markdown(table_html, unsafe_allow_html=True)
    
    st.markdown("<br>", unsafe_allow_html=True)
    
    # Add log entry for data update
    add_system_log(f"Data updated - Risk: {data['risk_score']:.1f}%")
    
    st.markdown("<br>", unsafe_allow_html=True)
    
    # LIVE EVENT LOG ROW
    with event_log_row.container():
        with st.expander("📜 System Event Log", expanded=False):
            log_entries = st.session_state.get('system_log', [])
            st.markdown(f"""
            <div style='padding: 1rem; background: {COLORS['bg_card']}; border: 1px solid {COLORS['grid']}; border-radius: 10px;'>
            """, unsafe_allow_html=True)
            for entry in log_entries[-5:]:
                st.markdown(f"""
                <div style='padding: 0.5rem; border-bottom: 1px solid {COLORS['grid']}; margin-bottom: 0.5rem;'>
                    <span style='color: {COLORS['neon_yellow']}; font-weight: 700;'>{entry['time']}</span>
                    <span style='color: {COLORS['text_primary']}; margin-left: 1rem;'>{entry['event']}</span>
                </div>
                """, unsafe_allow_html=True)
            st.markdown("</div>", unsafe_allow_html=True)
    
except Exception as e:
    st.error(f"Error: {str(e)}")
 