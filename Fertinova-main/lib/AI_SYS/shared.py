"""
Shared Constants for Fertinova Safety System
Global constants used across all modules without Streamlit dependencies
"""

# Factory Zones - Used by Engineer Portal, Analytics Dashboard, and Mobile App
FACTORY_ZONES = [
    "Ammonia Synthesis Unit | وحدة تصنيع الأمونيا",
    "Urea Granulation Plant | مصنع تحبيب اليوريا",
    "Nitric Acid Storage | مخازن حمض النيتريك",
    "Gas Reforming Section | قسم إصلاح الغاز",
    "Steam Generation Plant | محطة توليد البخار",
    "Packaging & Logistics Zone | منطقة التعبئة والخدمات اللوجستية"
]

# Global Safety Limits
HF_LIMIT = 3.0
SO2_LIMIT = 5.0
TEMP_LIMIT = 60.0

# Color Codes for Mobile App (Hex format)
COLORS = {
    'safe': '#00FF88',           # Green
    'moderate': '#FFCC00',       # Yellow
    'dangerous': '#FF3366',      # Red
    'background': '#0E1117',     # Dark background
    'card': '#1A1F3A',           # Card background
    'text_primary': '#FFFFFF',   # White text
    'text_secondary': '#A0AAB5', # Gray text
    'neon_blue': '#00D4FF',     # Blue accent
}

# Safety Protocols (Bilingual)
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

# Risk Thresholds
RISK_THRESHOLDS = {
    'safe': 40.0,        # Below 40% is safe
    'moderate': 70.0,    # 40-70% is moderate
    'dangerous': 100.0   # Above 70% is dangerous
}