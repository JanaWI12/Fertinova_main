// reports_archive_screen.dart
// Reads from AnalysisStore (populated by EngineerPortalScreen).
// Shows: stats cards, risk timeline chart, full history table, CSV export.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'widgets/analysis_store.dart';
import 'widgets/analysis_record.dart';

class ReportsArchiveScreen extends StatefulWidget {
  const ReportsArchiveScreen({super.key});

  @override
  State<ReportsArchiveScreen> createState() => _ReportsArchiveScreenState();
}

class _ReportsArchiveScreenState extends State<ReportsArchiveScreen>
    with SingleTickerProviderStateMixin {
  // ── Filter state ───────────────────────────────────────────────────────────
  String _filterPriority = 'ALL';
  DateTime? _filterDate;
  String _chartMetric = 'risk'; // risk | hf | so2 | temp | compliance

  late TabController _tabController;

  // ── Colors ──────────────────────────────────────────────────────────────
  static const _bg      = Color(0xFF0A0F1E);
  static const _card    = Color(0xFF1E293B);
  static const _cyan    = Color(0xFF00FBFF);
  static const _gray    = Color(0xFF94A3B8);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Load persisted records (no-op if already loaded)
    AnalysisStore.instance.load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Filtered records ──────────────────────────────────────────────────────
  List<AnalysisRecord> get _filtered {
    var list = AnalysisStore.instance.records;
    if (_filterPriority != 'ALL') {
      list = list.where((r) => r.priority == _filterPriority).toList();
    }
    if (_filterDate != null) {
      list = list.where((r) {
        final dt = DateTime.tryParse(r.timestamp);
        if (dt == null) return false;
        return dt.year == _filterDate!.year &&
            dt.month == _filterDate!.month &&
            dt.day == _filterDate!.day;
      }).toList();
    }
    return list;
  }

  // ── Stats ─────────────────────────────────────────────────────────────────
  _Stats get _stats {
    final recs = AnalysisStore.instance.records;
    if (recs.isEmpty) return _Stats.empty();
    final risks = recs.map((r) => r.riskScore).toList();
    risks.sort();
    return _Stats(
      total: recs.length,
      avgRisk: risks.reduce((a, b) => a + b) / risks.length,
      maxRisk: risks.last,
      minRisk: risks.first,
      critical: recs.where((r) => r.priority == 'CRITICAL').length,
      high: recs.where((r) => r.priority == 'HIGH').length,
      medium: recs.where((r) => r.priority == 'MEDIUM').length,
      low: recs.where((r) => r.priority == 'LOW').length,
      avgCompliance:
          recs.map((r) => r.workerCompliance).reduce((a, b) => a + b) /
              recs.length,
    );
  }

  // ── CSV export ────────────────────────────────────────────────────────────
  Future<void> _exportCsv() async {
    try {
      final csv = AnalysisStore.instance.toCsv();
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'fertinova_report_${DateTime.now().toIso8601String().substring(0, 19).replaceAll(':', '-')}.csv';
      final file = File('${dir.path}/$fileName');
      await file.writeAsString(csv);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green.shade800,
            content: Text('✅ Saved to ${file.path}'),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade800,
            content: Text('❌ Export failed: $e'),
          ),
        );
      }
    }
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AnalysisStore.instance,
      builder: (context, _) {
        final st = _stats;
        final filtered = _filtered;

        return Scaffold(
          backgroundColor: _bg,
          appBar: _buildAppBar(st),
          body: Column(
            children: [
              _buildTabBar(),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildOverviewTab(st),
                    _buildChartTab(filtered),
                    _buildHistoryTab(filtered),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── AppBar ────────────────────────────────────────────────────────────────
  AppBar _buildAppBar(_Stats st) {
    return AppBar(
      backgroundColor: _card,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('📊 Reports Archive',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18)),
          Text('${st.total} analyses recorded',
              style: TextStyle(color: _gray, fontSize: 11)),
        ],
      ),
      actions: [
        // Date filter
        IconButton(
          tooltip: 'Filter by date',
          icon: Icon(
            Icons.calendar_today_rounded,
            color: _filterDate != null ? _cyan : Colors.white54,
          ),
          onPressed: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: _filterDate ?? DateTime.now(),
              firstDate: DateTime(2024),
              lastDate: DateTime.now(),
              builder: (ctx, child) => Theme(
                data: ThemeData.dark(),
                child: child!,
              ),
            );
            setState(() => _filterDate = picked);
          },
        ),
        // Clear date filter
        if (_filterDate != null)
          IconButton(
            icon: const Icon(Icons.clear, color: Colors.redAccent),
            onPressed: () => setState(() => _filterDate = null),
          ),
        // Export
        TextButton.icon(
          onPressed: st.total == 0 ? null : _exportCsv,
          icon: const Icon(Icons.download_rounded, size: 18),
          label: const Text('CSV'),
          style: TextButton.styleFrom(foregroundColor: _cyan),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  // ── Tab bar ───────────────────────────────────────────────────────────────
  Widget _buildTabBar() {
    return Container(
      color: _card,
      child: TabBar(
        controller: _tabController,
        indicatorColor: _cyan,
        labelColor: _cyan,
        unselectedLabelColor: _gray,
        tabs: const [
          Tab(icon: Icon(Icons.dashboard_rounded, size: 18), text: 'Overview'),
          Tab(icon: Icon(Icons.show_chart_rounded, size: 18), text: 'Chart'),
          Tab(icon: Icon(Icons.table_rows_rounded, size: 18), text: 'History'),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  TAB 1 – OVERVIEW
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildOverviewTab(_Stats st) {
    if (st.total == 0) return _emptyState();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Top metric cards ─────────────────────────────────────────────
          _sectionLabel('Key Metrics', Icons.analytics_rounded),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1.15,
            children: [
              _metricCard('Total Runs', '${st.total}',
                  Icons.play_circle_rounded, Colors.blueAccent),
              _metricCard('Avg Risk', '${st.avgRisk.toStringAsFixed(1)}%',
                  Icons.speed_rounded, Colors.orange),
              _metricCard('Max Risk', '${st.maxRisk.toStringAsFixed(1)}%',
                  Icons.trending_up_rounded, Colors.red),
              _metricCard('Min Risk', '${st.minRisk.toStringAsFixed(1)}%',
                  Icons.trending_down_rounded, Colors.green),
              _metricCard('Avg Compliance',
                  '${st.avgCompliance.toStringAsFixed(1)}%',
                  Icons.verified_rounded, Colors.teal),
              _metricCard('Anomalies',
                  '${AnalysisStore.instance.records.where((r) => r.anomaly).length}',
                  Icons.warning_amber_rounded, Colors.amber),
            ],
          ),

          const SizedBox(height: 20),

          // ── Priority breakdown ────────────────────────────────────────────
          _sectionLabel('Priority Breakdown', Icons.pie_chart_rounded),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _priorityBarSmall('CRITICAL', st.critical, st.total, Colors.red),
              _priorityBarSmall('HIGH', st.high, st.total, Colors.orange),
              _priorityBarSmall('MEDIUM', st.medium, st.total, Colors.amber),
              _priorityBarSmall('LOW', st.low, st.total, Colors.green),
            ],
          ),

          const SizedBox(height: 20),

          // ── Last 5 quick list ─────────────────────────────────────────────
          _sectionLabel('Recent Runs', Icons.history_rounded),
          const SizedBox(height: 10),
          ...AnalysisStore.instance.records
              .take(5)
              .map((r) => _recentRow(r)),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  TAB 2 – CHART
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildChartTab(List<AnalysisRecord> filtered) {
    // Show newest on right → reverse
    final chartData = filtered.reversed.toList();

    // Metric selector
    final metrics = {
      'risk': ('Risk Score', _cyan),
      'hf': ('HF (ppm)', Colors.redAccent),
      'so2': ('SO2 (ppm)', Colors.orange),
      'temp': ('Temp (°C)', Colors.amber),
      'compliance': ('Compliance %', Colors.green),
    };

    double _getValue(AnalysisRecord r) {
      switch (_chartMetric) {
        case 'hf':
          return r.hfConcentration;
        case 'so2':
          return r.so2Level;
        case 'temp':
          return r.temperature;
        case 'compliance':
          return r.workerCompliance;
        default:
          return r.riskScore;
      }
    }

    final values = chartData.map(_getValue).toList();
    final maxV = values.isEmpty
        ? 1.0
        : values.reduce((a, b) => a > b ? a : b).clamp(0.01, double.infinity);

    final metricColor = metrics[_chartMetric]!.$2;
    final metricLabel = metrics[_chartMetric]!.$1;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionLabel('Metric Selector', Icons.tune_rounded),
          const SizedBox(height: 8),
          // Metric chips
          Wrap(
            spacing: 8,
            children: metrics.entries.map((e) {
              final active = _chartMetric == e.key;
              return ChoiceChip(
                label: Text(e.value.$1,
                    style: TextStyle(
                        color: active ? Colors.black : _gray,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
                selected: active,
                selectedColor: e.value.$2,
                backgroundColor: _card,
                onSelected: (_) => setState(() => _chartMetric = e.key),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          _sectionLabel('$metricLabel Over Time', Icons.show_chart_rounded),
          const SizedBox(height: 10),
          // Chart
          Container(
            height: 260,
            padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
            decoration: BoxDecoration(
              color: _card,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: metricColor.withOpacity(0.3), width: 1.5),
            ),
            child: filtered.isEmpty 
              ? Center(child: Text('No data for this filter', style: TextStyle(color: _gray, fontSize: 12)))
              : _LineChart(
                  values: values,
                  labels: chartData
                      .map((r) => _shortTime(r.timestamp))
                      .toList(),
                  color: metricColor,
                  maxValue: maxV,
                ),
          ),
          const SizedBox(height: 20),
          // Priority filter for chart
          _sectionLabel('Filter by Priority', Icons.filter_list_rounded),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: ['ALL', 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW']
                .map((p) => ChoiceChip(
                      label: Text(p,
                          style: TextStyle(
                              color: _filterPriority == p
                                  ? Colors.black
                                  : _gray,
                              fontSize: 12)),
                      selected: _filterPriority == p,
                      selectedColor: _priorityColor(p),
                      backgroundColor: _card,
                      onSelected: (_) =>
                          setState(() => _filterPriority = p),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  TAB 3 – HISTORY TABLE
  // ══════════════════════════════════════════════════════════════════════════
  Widget _buildHistoryTab(List<AnalysisRecord> filtered) {

    return Column(
      children: [
        // Filter bar
        Container(
          color: _card,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Text('Priority:', style: TextStyle(color: _gray, fontSize: 12)),
              const SizedBox(width: 8),
              ...['ALL', 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'].map((p) {
                final active = _filterPriority == p;
                return GestureDetector(
                  onTap: () => setState(() => _filterPriority = p),
                  child: Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: active
                          ? _priorityColor(p)
                          : _priorityColor(p).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: _priorityColor(p).withOpacity(0.5)),
                    ),
                    child: Text(p,
                        style: TextStyle(
                            color: active ? Colors.black : _gray,
                            fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ),
                );
              }),
              const Spacer(),
              Text('${filtered.length} rows',
                  style: TextStyle(color: _gray, fontSize: 11)),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty 
            ? Center(child: Padding(
                padding: const EdgeInsets.only(top: 100),
                child: Text('No history found for this priority', style: TextStyle(color: _gray)),
              ))
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 100),
                child: Column(
                  children: filtered.map((r) => _historyCard(r)).toList(),
                ),
              ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════════════════════
  //  WIDGETS
  // ══════════════════════════════════════════════════════════════════════════

  Widget _metricCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(height: 4),
          FittedBox(
            child: Text(value,
                style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w900)),
          ),
          const SizedBox(height: 2),
          Text(label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: _gray, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _priorityBarSmall(String label, int count, int total, Color color) {
    final pct = total == 0 ? 0.0 : count / total;
    return LayoutBuilder(builder: (context, constraints) {
      final width = (MediaQuery.of(context).size.width - 48) / 4;
      return Container(
        width: width,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('$count',
                style: TextStyle(
                    color: color,
                    fontSize: 18,
                    fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 3,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _priorityBar(String label, int count, int total, Color color) {
    final pct = total == 0 ? 0.0 : count / total;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text('$count',
              style: TextStyle(
                  color: color,
                  fontSize: 24,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation(color),
              minHeight: 5,
            ),
          ),
          const SizedBox(height: 4),
          Text('${(pct * 100).toStringAsFixed(0)}%',
              style:
                  const TextStyle(color: _gray, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _recentRow(AnalysisRecord r) {
    final pColor = _priorityColor(r.priority);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: pColor.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
                shape: BoxShape.circle, color: pColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(_formatTimestamp(r.timestamp),
                style:
                    const TextStyle(color: Colors.white70, fontSize: 13)),
          ),
          Text('${r.riskScore.toStringAsFixed(1)}%',
              style: TextStyle(
                  color: pColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 15)),
          const SizedBox(width: 12),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: pColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(r.priority,
                style: TextStyle(
                    color: pColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }

  Widget _historyCard(AnalysisRecord r) {
    final pColor = _priorityColor(r.priority);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pColor.withOpacity(0.35), width: 1.2),
      ),
      child: Theme(
        data: ThemeData.dark(),
        child: ExpansionTile(
          tilePadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: pColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_priorityIcon(r.priority), color: pColor, size: 20),
          ),
          title: Text(_formatTimestamp(r.timestamp),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
          subtitle: Text(
              'Risk: ${r.riskScore.toStringAsFixed(1)}%  •  ${r.priority}  •  Trend: ${r.trend}',
              style: TextStyle(color: _gray, fontSize: 11)),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  const Divider(color: Colors.white12),
                  _twoColGrid([
                    _dataCell('HF Concentration',
                        '${r.hfConcentration.toStringAsFixed(2)} ppm',
                        r.hfConcentration > 10 ? Colors.red : Colors.green),
                    _dataCell('SO2 Level',
                        '${r.so2Level.toStringAsFixed(2)} ppm',
                        r.so2Level > 15 ? Colors.red : Colors.green),
                    _dataCell('Temperature',
                        '${r.temperature.toStringAsFixed(1)} °C',
                        r.temperature > 280 ? Colors.orange : Colors.green),
                    _dataCell('Pressure',
                        '${r.pressure.toStringAsFixed(2)} bar',
                        r.pressure > 8 ? Colors.orange : Colors.green),
                    _dataCell('Worker Compliance',
                        '${r.workerCompliance.toStringAsFixed(1)} %',
                        r.workerCompliance < 80 ? Colors.orange : Colors.green),
                    _dataCell('Incidents',
                        '${r.incidentsCount.toStringAsFixed(0)}',
                        r.incidentsCount > 3 ? Colors.red : Colors.green),
                    _dataCell('Corrosion Index',
                        r.corrosionIndex.toStringAsFixed(3),
                        r.corrosionIndex > 0.5 ? Colors.orange : Colors.green),
                    _dataCell('Dust Level',
                        '${r.dustLevel.toStringAsFixed(1)} %',
                        r.dustLevel > 50 ? Colors.orange : Colors.green),
                    _dataCell('Humidity',
                        '${r.humidity.toStringAsFixed(1)} %',
                        r.humidity > 70 ? Colors.orange : Colors.green),
                    _dataCell('Projected Risk',
                        '${r.projectedRisk.toStringAsFixed(1)} %',
                        r.projectedRisk > 70 ? Colors.red : Colors.green),
                  ]),
                  if (r.anomaly) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: Colors.amber.withOpacity(0.4)),
                      ),
                      child: const Text('⚠️ Anomaly detected in this run',
                          style: TextStyle(
                              color: Colors.amber, fontSize: 12)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _twoColGrid(List<Widget> cells) {
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 2) {
      rows.add(Row(
        children: [
          Expanded(child: cells[i]),
          const SizedBox(width: 8),
          Expanded(
              child: i + 1 < cells.length
                  ? cells[i + 1]
                  : const SizedBox()),
        ],
      ));
      rows.add(const SizedBox(height: 6));
    }
    return Column(children: rows);
  }

  Widget _dataCell(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.07),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(color: _gray, fontSize: 10)),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: _cyan, size: 16),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, color: Colors.white24, size: 56),
          const SizedBox(height: 16),
          const Text('No analyses recorded yet.',
              style: TextStyle(color: _gray)),
          const SizedBox(height: 8),
          const Text('Run analysis from the Engineer Portal\nto see data here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white24, fontSize: 13)),
        ],
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────────────────────────
  Color _priorityColor(String p) {
    switch (p) {
      case 'CRITICAL': return const Color(0xFFFF3B30);
      case 'HIGH':     return const Color(0xFFFF9500);
      case 'MEDIUM':   return const Color(0xFFFFCC00);
      default:         return const Color(0xFF34C759);
    }
  }

  IconData _priorityIcon(String p) {
    switch (p) {
      case 'CRITICAL': return Icons.local_fire_department_rounded;
      case 'HIGH':     return Icons.warning_rounded;
      case 'MEDIUM':   return Icons.info_rounded;
      default:         return Icons.check_circle_rounded;
    }
  }

  String _formatTimestamp(String ts) {
    final dt = DateTime.tryParse(ts)?.toLocal();
    if (dt == null) return ts;
    final pad = (int n) => n.toString().padLeft(2, '0');
    return '${dt.year}-${pad(dt.month)}-${pad(dt.day)}  '
        '${pad(dt.hour)}:${pad(dt.minute)}:${pad(dt.second)}';
  }

  String _shortTime(String ts) {
    final dt = DateTime.tryParse(ts)?.toLocal();
    if (dt == null) return ts;
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

// ══════════════════════════════════════════════════════════════════════════════
//  Stats data class
// ══════════════════════════════════════════════════════════════════════════════
class _Stats {
  final int total, critical, high, medium, low;
  final double avgRisk, maxRisk, minRisk, avgCompliance;

  const _Stats({
    required this.total,
    required this.avgRisk,
    required this.maxRisk,
    required this.minRisk,
    required this.critical,
    required this.high,
    required this.medium,
    required this.low,
    required this.avgCompliance,
  });

  factory _Stats.empty() => const _Stats(
      total: 0,
      avgRisk: 0,
      maxRisk: 0,
      minRisk: 0,
      critical: 0,
      high: 0,
      medium: 0,
      low: 0,
      avgCompliance: 0);
}

// ══════════════════════════════════════════════════════════════════════════════
//  Pure-Flutter line chart (no external package needed)
// ══════════════════════════════════════════════════════════════════════════════
class _LineChart extends StatelessWidget {
  final List<double> values;
  final List<String> labels;
  final Color color;
  final double maxValue;

  const _LineChart({
    required this.values,
    required this.labels,
    required this.color,
    required this.maxValue,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _LineChartPainter(
        values: values,
        labels: labels,
        color: color,
        maxValue: maxValue,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _LineChartPainter extends CustomPainter {
  final List<double> values;
  final List<String> labels;
  final Color color;
  final double maxValue;

  const _LineChartPainter({
    required this.values,
    required this.labels,
    required this.color,
    required this.maxValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    const leftPad  = 44.0;
    const bottomPad = 28.0;
    const topPad    = 8.0;

    final chartW = size.width - leftPad;
    final chartH = size.height - bottomPad - topPad;

    final gridPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(0.35), color.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(
          leftPad, topPad, chartW, chartH));

    // Y grid lines (5 levels)
    const ySteps = 5;
    final labelStyle = TextStyle(
        color: Colors.white38, fontSize: 9, fontFamily: 'monospace');

    for (var i = 0; i <= ySteps; i++) {
      final y = topPad + chartH - (chartH * i / ySteps);
      canvas.drawLine(
          Offset(leftPad, y), Offset(size.width, y), gridPaint);

      // Y axis labels
      final labelVal = maxValue * i / ySteps;
      final tp = TextPainter(
        text: TextSpan(
            text: labelVal.toStringAsFixed(0), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(
          canvas, Offset(leftPad - tp.width - 4, y - tp.height / 2));
    }

    // Compute points
    final n = values.length;
    Offset _pt(int i) {
      final x = leftPad + (n == 1 ? chartW / 2 : chartW * i / (n - 1));
      final y = topPad + chartH - (chartH * (values[i] / maxValue).clamp(0, 1));
      return Offset(x, y);
    }

    final pts = List.generate(n, _pt);

    // Fill area
    if (pts.length > 1) {
      final fillPath = Path()..moveTo(pts.first.dx, topPad + chartH);
      for (final p in pts) {
        fillPath.lineTo(p.dx, p.dy);
      }
      fillPath.lineTo(pts.last.dx, topPad + chartH);
      fillPath.close();
      canvas.drawPath(fillPath, fillPaint);
    }

    // Line
    if (pts.length > 1) {
      final linePath = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (var i = 1; i < pts.length; i++) {
        linePath.lineTo(pts[i].dx, pts[i].dy);
      }
      canvas.drawPath(linePath, linePaint);
    }

    // Dots + x labels
    const xLabelStyle = TextStyle(color: Colors.white38, fontSize: 9);
    const maxXLabels = 8;
    final step = (n / maxXLabels).ceil().clamp(1, n);

    for (var i = 0; i < pts.length; i++) {
      canvas.drawCircle(pts[i], 4, dotPaint);
      canvas.drawCircle(pts[i], 4,
          Paint()
            ..color = Colors.black.withOpacity(0.6)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5);

      if (i % step == 0 || i == pts.length - 1) {
        final label = i < labels.length ? labels[i] : '';
        final tp = TextPainter(
          text: TextSpan(text: label, style: xLabelStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
            canvas,
            Offset(pts[i].dx - tp.width / 2,
                topPad + chartH + 6));
      }
    }
  }

  @override
  bool shouldRepaint(_LineChartPainter old) =>
      old.values != values ||
      old.color != color ||
      old.maxValue != maxValue;
}
