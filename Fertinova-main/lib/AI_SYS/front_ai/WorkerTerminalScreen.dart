import 'package:flutter/material.dart';
import 'package:fertinova/AI_SYS/front_ai/constants.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dashboard_tab.dart';
import 'sensors_tab.dart';

class WorkerTerminalScreen extends StatefulWidget {
  const WorkerTerminalScreen({super.key});

  @override
  State<WorkerTerminalScreen> createState() => _WorkerTerminalScreenState();
}

class _WorkerTerminalScreenState extends State<WorkerTerminalScreen> {
  final supabase = Supabase.instance.client;
  RealtimeChannel? _terminalChannel;
  List<Map<String, dynamic>> _archiveData = [];
  bool _isLoading = true;
  bool _isConnected = false;
  int _selectedTab = 0;

  static const List<_TabItem> _tabs = [
    _TabItem(icon: Icons.dashboard_outlined, label: 'Dashboard'),
    _TabItem(icon: Icons.sensors, label: 'Sensors'),
  ];

  @override
  void initState() {
    super.initState();
    _subscribeToTerminalStream();
    _fetchInitialData();
  }

  @override
  void dispose() {
    _terminalChannel?.unsubscribe();
    super.dispose();
  }

  void _subscribeToTerminalStream() {
    _terminalChannel = supabase
        .channel('terminal_stream')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'risk_analysis',
          callback: (payload, [ref]) {
            if (mounted) {
              setState(() {
                _isConnected = true;
                // إضافة السجل الجديد في بداية القائمة
                _archiveData.insert(0, payload.newRecord);
              });
            }
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'risk_analysis',
          callback: (payload, [ref]) {
            if (mounted) {
              setState(() {
                _isConnected = true;
                // تحديث السجل الموجود
                final index = _archiveData.indexWhere(
                  (item) => item['id'] == payload.newRecord['id'],
                );
                if (index != -1) {
                  _archiveData[index] = payload.newRecord;
                }
              });
            }
          },
        )
        .subscribe((status, [err]) {
          if (status == RealtimeSubscribeStatus.subscribed) {
            setState(() {
              _isConnected = true;
            });
          }
        });
  }

  Future<void> _fetchInitialData() async {
    try {
      final response = await supabase
          .from('risk_analysis')
          .select()
          .order('created_at', ascending: false)
          .limit(50);

      setState(() {
        _archiveData = response;
        _isLoading = false;
      });
    } catch (e) {
      // Handle network errors gracefully - app won't crash
      print('Error fetching initial data: $e');
      if (mounted) {
        setState(() {
          _archiveData = [];
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(
              index: _selectedTab,
              children: [
                DashboardTab(
                  archiveData: _archiveData,
                  isLoading: _isLoading,
                  isConnected: _isConnected,
                ),
                SensorsTab(
                  latestData: _archiveData.isNotEmpty
                      ? _archiveData.first
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: const Color(0xFF0A0F18),
      elevation: 0,
      titleSpacing: 16,
      title: Row(
        children: [
          const Text('👷', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          const Text(
            'Worker Terminal',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {},
          child: const Text(
            'Deploy',
            style: TextStyle(
              color: kTextPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        IconButton(
          onPressed: () {},
          icon: const Icon(Icons.more_vert, color: kTextPrimary),
        ),
      ],
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: kDivider),
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0A0F18),
        border: Border(top: BorderSide(color: kDivider, width: 1)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_tabs.length, (i) {
              final selected = _selectedTab == i;
              return InkWell(
                onTap: () => setState(() => _selectedTab = i),
                borderRadius: BorderRadius.circular(12),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? kGreenText.withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _tabs[i].icon,
                        color: selected ? kGreenText : kTextSecondary,
                        size: 22,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _tabs[i].label,
                        style: TextStyle(
                          fontSize: 11,
                          color: selected ? kGreenText : kTextSecondary,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _TabItem {
  final IconData icon;
  final String label;
  const _TabItem({required this.icon, required this.label});
}
