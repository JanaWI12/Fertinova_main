import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ReportScreenV2 extends StatefulWidget {
  const ReportScreenV2({super.key});

  @override
  State<ReportScreenV2> createState() => _ReportScreenV2State();
}

class _ReportScreenV2State extends State<ReportScreenV2> {
  List<Map<String, dynamic>> reports = [];
  Map<String, dynamic>? statistics;
  bool isLoading = true;
  String? errorMessage;
  String filterPriority = 'ALL';

  @override
  void initState() {
    super.initState();
    _loadReports();
    _loadStatistics();
  }

  Future<void> _loadReports() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8050/reports?limit=50'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> responseData = json.decode(response.body);
        setState(() {
          reports = responseData.cast<Map<String, dynamic>>();
          isLoading = false;
        });
      } else {
        throw Exception('Failed to load reports: ${response.statusCode}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Failed to load reports: $e';
        isLoading = false;
      });
    }
  }

  Future<void> _loadStatistics() async {
    try {
      final response = await http.get(
        Uri.parse('http://127.0.0.1:8050/statistics'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        setState(() {
          statistics = responseData;
        });
      }
    } catch (_) {}
  }

  List<Map<String, dynamic>> getFilteredReports() {
    if (filterPriority == 'ALL') return reports;
    return reports.where((r) => (r['priority'] ?? 'LOW') == filterPriority).toList();
  }

  Future<void> _refreshData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    await Future.wait([
      _loadReports(),
      _loadStatistics(),
    ]);
  }

  
  String _getPriorityArabic(String? priority) {
    switch (priority ?? 'LOW') {
      case 'CRITICAL':
        return '🔴 حرج';
      case 'HIGH':
        return '🟠 عالي';
      case 'MEDIUM':
        return '🟡 متوسط';
      default:
        return '🟢 منخفض';
    }
  }

  String _formatDate(String? dateString) {
    try {
      if (dateString == null || dateString.isEmpty) return '';
      final dateTime = DateTime.parse(dateString);
      return '${dateTime.year}-${dateTime.month.toString().padLeft(2, '0')}-${dateTime.day.toString().padLeft(2, '0')} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return dateString ?? '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredReports = getFilteredReports();

    return Scaffold(
      backgroundColor: const Color(0xff0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xff1E293B),
        title: const Text('📊 تقارير العمال'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshData),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!, style: const TextStyle(color: Colors.red)))
              : RefreshIndicator(
                  onRefresh: _refreshData,
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        if (statistics != null) _buildStatisticsSection(),
                        _buildFilterButtons(),
                        filteredReports.isEmpty
                            ? const Padding(
                                padding: EdgeInsets.all(40),
                                child: Text('لا توجد تقارير', style: TextStyle(color: Colors.white)),
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 16),
                                child: ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filteredReports.length,
                                  itemBuilder: (context, index) {
                                    final report = filteredReports[index];
                                    return _buildReportCard(report);
                                  },
                                ),
                              ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildStatisticsSection() {
    final avg = ((statistics!['average_risk'] ?? 0).toDouble()).toStringAsFixed(1);
    final max = ((statistics!['max_risk'] ?? 0).toDouble()).toStringAsFixed(1);

    return Column(
      children: [
        Text('Avg: $avg% | Max: $max%', style: const TextStyle(color: Colors.white)),
      ],
    );
  }

  Widget _buildFilterButtons() {
    final filters = ['ALL', 'CRITICAL', 'HIGH', 'MEDIUM', 'LOW'];

    return Wrap(
      children: filters.map((f) {
        return FilterChip(
          label: Text(f == 'ALL' ? 'الكل' : _getPriorityArabic(f)),
          selected: filterPriority == f,
          onSelected: (_) => setState(() => filterPriority = f),
        );
      }).toList(),
    );
  }

  Widget _buildReportCard(Map<String, dynamic> report) {
    final priority = report['priority'];
    final recommendations = report['recommendations'];

    return Card(
      child: ExpansionTile(
        title: Text(report['prediction'] ?? 'تحليل'),
        subtitle: Text('${_formatDate(report['timestamp'])} • ${_getPriorityArabic(priority)}'),
        children: [
          Text((report['message']?.toString().isNotEmpty == true)
              ? report['message']
              : 'لا توجد رسالة'),

          /// ✅ Recommendations FIXED
          if (recommendations is List && recommendations.isNotEmpty) ...[
            ...(recommendations).map((rec) {
              final recMap = rec is Map<String, dynamic> ? rec : {};

              return ListTile(
                title: Text(recMap['action'] ?? ''),
                subtitle: Text(recMap['arabic_action'] ?? ''),
              );
            }),
          ],

          /// ✅ Sensor Data FIXED
          _buildSensorDataGrid(
            report['sensor_data'] is Map<String, dynamic>
                ? report['sensor_data']
                : {},
          ),
        ],
      ),
    );
  }

  Widget _buildSensorDataGrid(Map<String, dynamic> data) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: data.entries.map((e) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(e.key, style: const TextStyle(color: Colors.white)),
            Text('${e.value}', style: const TextStyle(color: Colors.blue)),
          ],
        );
      }).toList(),
    );
  }
}