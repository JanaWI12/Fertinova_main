// ─── CENTRALIZED ZONE DATA ────────────────────────────────────────────────────────────
// Shared zone data used across Analytics Dashboard and Engineer Portal

class ZoneData {
  final String nameEn;
  final String nameAr;
  final double riskPercent;
  final ZoneStatus status;
  final double healthPercentage;
  final double riskValue;
  final double temp;
  final double hf;
  final double so2;

  ZoneData({
    required this.nameEn,
    required this.nameAr,
    required this.riskPercent,
    required this.status,
    required this.healthPercentage,
    required this.riskValue,
    required this.temp,
    required this.hf,
    required this.so2,
  });
}

enum ZoneStatus { normal, warning, danger }

// ─── SHARED ZONE LIST ─────────────────────────────────────────────────────────────
// Centralized list of 6 zones with consistent naming and order
final List<ZoneData> sharedZones = [
  ZoneData(
    nameEn: 'Ammonia Synthesis Unit',
    nameAr: 'وحدة تصنيع الأمونيا',
    riskPercent: 0.0,
    status: ZoneStatus.normal,
    healthPercentage: 100.0,
    riskValue: 0.0,
    temp: 25.0,
    hf: 0.0,
    so2: 0.0,
  ),
  ZoneData(
    nameEn: 'Urea Granulation Plant',
    nameAr: 'مصنع تحبيب اليوريا',
    riskPercent: 0.0,
    status: ZoneStatus.normal,
    healthPercentage: 100.0,
    riskValue: 0.0,
    temp: 25.0,
    hf: 0.0,
    so2: 0.0,
  ),
  ZoneData(
    nameEn: 'Nitric Acid Storage',
    nameAr: 'مخازن حمض النيتريك',
    riskPercent: 0.0,
    status: ZoneStatus.normal,
    healthPercentage: 100.0,
    riskValue: 0.0,
    temp: 25.0,
    hf: 0.0,
    so2: 0.0,
  ),
  ZoneData(
    nameEn: 'Gas Reforming Section',
    nameAr: 'قسم إصلاح الغاز',
    riskPercent: 0.0,
    status: ZoneStatus.normal,
    healthPercentage: 100.0,
    riskValue: 0.0,
    temp: 25.0,
    hf: 0.0,
    so2: 0.0,
  ),
  ZoneData(
    nameEn: 'Steam Generation Plant',
    nameAr: 'محطة توليد البخار',
    riskPercent: 0.0,
    status: ZoneStatus.normal,
    healthPercentage: 100.0,
    riskValue: 0.0,
    temp: 25.0,
    hf: 0.0,
    so2: 0.0,
  ),
  ZoneData(
    nameEn: 'Packaging & Logistics Zone',
    nameAr: 'منطقة التعبئة والخدمات اللوجستية',
    riskPercent: 0.0,
    status: ZoneStatus.normal,
    healthPercentage: 100.0,
    riskValue: 0.0,
    temp: 25.0,
    hf: 0.0,
    so2: 0.0,
  ),
];

// ─── ZONE FORMATS FOR DIFFERENT USES ─────────────────────────────────────────────
// Format for dropdown selection (English | Arabic)
List<String> get zoneDropdownOptions => sharedZones
    .map((zone) => '${zone.nameEn} | ${zone.nameAr}')
    .toList();

// Helper to get zone by English name
ZoneData? getZoneByName(String nameEn) {
  try {
    return sharedZones.firstWhere((zone) => zone.nameEn == nameEn);
  } catch (e) {
    return null;
  }
}
