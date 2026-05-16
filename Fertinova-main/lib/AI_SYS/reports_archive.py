import streamlit as st
import pandas as pd
from datetime import datetime
from shared import (
    get_custom_css,
    initialize_session_state
)

# Page configuration
st.set_page_config(
    page_title="Fertinova AI - Reports Archive",
    page_icon="📊",
    layout="wide",
    initial_sidebar_state="collapsed"
)

# Apply custom CSS
st.markdown(get_custom_css(), unsafe_allow_html=True)

# Initialize session state
initialize_session_state()

# Reports Archive page
def show_reports_archive():
    """Display Reports Archive with historical data and CSV export"""
    st.markdown("## 📊 Reports Archive | أرشيف التقارير")
    st.markdown("---")
    
    # Get history data
    history = st.session_state.analysis_history
    
    if not history:
        st.info("ℹ️ No analysis data available yet. Run analysis from Engineer Portal to populate this report.")
        return
    
    # Convert to DataFrame
    df = pd.DataFrame(history)
    
    # Top Row: Metrics
    st.subheader("📈 Key Metrics | المؤشرات الرئيسية")
    col1, col2, col3 = st.columns(3)
    
    with col1:
        total_alerts = len(df[df['priority'].isin(['CRITICAL', 'HIGH'])])
        st.metric("Total Alerts | إجمالي التنبيهات", total_alerts)
    
    with col2:
        max_risk = df['risk_score'].max()
        st.metric("Max Risk Today | أعلى مخاطرة اليوم", f"{max_risk:.1f}%")
    
    with col3:
        avg_compliance = df['worker_compliance'].mean()
        st.metric("Avg Compliance | متوسط الامتثال", f"{avg_compliance:.1f}%")
    
    st.markdown("---")
    
    # Middle Row: Line Chart
    st.subheader("📉 Risk Score Timeline | جدول المخاطرة الزمني")
    
    # Create chart data
    chart_data = df[['timestamp', 'risk_score']].copy()
    chart_data['timestamp'] = pd.to_datetime(chart_data['timestamp'])
    
    st.line_chart(chart_data.set_index('timestamp'))
    
    st.markdown("---")
    
    # Bottom Row: Professional DataFrame
    st.subheader("📋 Analysis History | سجل التحليلات")
    
    # Display full history table
    st.dataframe(df, use_container_width=True)
    
    # Export Feature
    st.markdown("---")
    st.subheader("💾 Export Data | تصدير البيانات")
    
    # Convert to CSV
    csv = df.to_csv(index=False).encode('utf-8')
    
    st.download_button(
        label="📥 Download CSV | تحميل ملف CSV",
        data=csv,
        file_name=f'safety_analysis_report_{datetime.now().strftime("%Y%m%d_%H%M%S")}.csv',
        mime='text/csv'
    )

# Show the page
show_reports_archive()