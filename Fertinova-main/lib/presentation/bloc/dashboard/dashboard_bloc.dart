import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'dart:async';
import 'dart:convert';
import '../../../data/datasources/remote/dashboard_api_service.dart';
import '../../../data/models/dashboard_models.dart';

part 'dashboard_event.dart';
part 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardApiService apiService;
  StreamSubscription? _wsSubscription;
  WebSocketChannel? _wsChannel;

  DashboardBloc({required this.apiService}) : super(const DashboardInitial()) {
    on<LoadDashboardEvent>(_onLoadDashboard);
    on<AnalyzeSensorDataEvent>(_onAnalyzeSensorData);
    on<LoadReportsEvent>(_onLoadReports);
    on<LoadStatisticsEvent>(_onLoadStatistics);
    on<LoadAlertsEvent>(_onLoadAlerts);
    on<ClearAlertsEvent>(_onClearAlerts);
    on<ConnectWebSocketEvent>(_onConnectWebSocket);
    on<DisconnectWebSocketEvent>(_onDisconnectWebSocket);
    on<WebSocketMessageReceivedEvent>(_onWebSocketMessage);
    on<RefreshDashboardEvent>(_onRefreshDashboard);
  }

  Future<void> _onLoadDashboard(
    LoadDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    try {
      final reports = await apiService.getReports();
      final statistics = await apiService.getStatistics();
      final alerts = await apiService.getAlerts();

      emit(
        DashboardLoaded(
          reports: reports,
          statistics: statistics,
          alerts: alerts,
        ),
      );

      // Automatically connect WebSocket
      add(const ConnectWebSocketEvent());
    } catch (e) {
      emit(DashboardError(message: e.toString()));
    }
  }

  Future<void> _onAnalyzeSensorData(
    AnalyzeSensorDataEvent event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const AnalysisInProgress());
    try {
      final analysis = await apiService.analyzeSensorData(
        hfConcentration: event.hfConcentration,
        so2Level: event.so2Level,
        temperature: event.temperature,
        pressure: event.pressure,
        workerCompliance: event.workerCompliance,
        incidentsCount: event.incidentsCount,
        corrosionIndex: event.corrosionIndex,
        dustLevel: event.dustLevel,
        humidity: event.humidity,
        batchId: event.batchId,
        workerId: event.workerId,
      );

      emit(AnalysisCompleted(analysis: analysis));

      // Reload dashboard data
      add(const LoadDashboardEvent());
    } catch (e) {
      emit(DashboardError(message: e.toString()));
    }
  }

  Future<void> _onLoadReports(
    LoadReportsEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final reports = await apiService.getReports(
        limit: event.limit,
        priority: event.priority,
        workerId: event.workerId,
        batchId: event.batchId,
      );

      if (state is DashboardLoaded) {
        final currentState = state as DashboardLoaded;
        emit(currentState.copyWith(reports: reports));
      } else {
        // Fallback: load full dashboard
        add(const LoadDashboardEvent());
      }
    } catch (e) {
      emit(DashboardError(message: e.toString()));
    }
  }

  Future<void> _onLoadStatistics(
    LoadStatisticsEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final statistics = await apiService.getStatistics();

      if (state is DashboardLoaded) {
        final currentState = state as DashboardLoaded;
        emit(currentState.copyWith(statistics: statistics));
      } else {
        // Fallback: load full dashboard
        add(const LoadDashboardEvent());
      }
    } catch (e) {
      emit(DashboardError(message: e.toString()));
    }
  }

  Future<void> _onLoadAlerts(
    LoadAlertsEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final alerts = await apiService.getAlerts(limit: event.limit);

      if (state is DashboardLoaded) {
        final currentState = state as DashboardLoaded;
        emit(currentState.copyWith(alerts: alerts));
      }
    } catch (e) {
      emit(DashboardError(message: e.toString()));
    }
  }

  Future<void> _onClearAlerts(
    ClearAlertsEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      await apiService.clearAlerts();

      if (state is DashboardLoaded) {
        final currentState = state as DashboardLoaded;
        emit(currentState.copyWith(alerts: []));
      }
    } catch (e) {
      emit(DashboardError(message: e.toString()));
    }
  }

  Future<void> _onConnectWebSocket(
    ConnectWebSocketEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      _wsChannel = apiService.connectWebSocket();

      _wsSubscription = _wsChannel!.stream.listen(
        (dynamic message) {
          try {
            final data = jsonDecode(message) as Map<String, dynamic>;
            add(WebSocketMessageReceivedEvent(data: data));
          } catch (e) {
            print('Failed to parse WebSocket message: $e');
          }
        },
        onError: (error) {
          print('WebSocket error: $error');
          add(const DisconnectWebSocketEvent());
        },
        onDone: () {
          print('WebSocket connection closed');
          add(const DisconnectWebSocketEvent());
        },
      );

      if (state is DashboardLoaded) {
        final currentState = state as DashboardLoaded;
        emit(currentState.copyWith(isWebSocketConnected: true));
      }
      emit(const WebSocketConnected());
    } catch (e) {
      print('WebSocket connection failed: $e');
      emit(DashboardError(message: 'WebSocket connection failed: $e'));
    }
  }

  Future<void> _onDisconnectWebSocket(
    DisconnectWebSocketEvent event,
    Emitter<DashboardState> emit,
  ) async {
    _wsSubscription?.cancel();
    apiService.closeWebSocket();
    emit(const WebSocketDisconnected());
  }

  Future<void> _onWebSocketMessage(
    WebSocketMessageReceivedEvent event,
    Emitter<DashboardState> emit,
  ) async {
    try {
      final type = event.data['type'] as String?;

      if (type == 'alert' && state is DashboardLoaded) {
        final alertData = event.data['data'] as Map<String, dynamic>;
        final alert = AlertNotification.fromJson(alertData);
        final currentState = state as DashboardLoaded;
        final updatedAlerts = [alert, ...currentState.alerts];

        emit(currentState.copyWith(alerts: updatedAlerts));
        emit(AlertReceived(alert: alert, allAlerts: updatedAlerts));
      } else if (type == 'analysis' && state is DashboardLoaded) {
        final analysisData = event.data['data'] as Map<String, dynamic>;
        final analysis = AnalysisResponse.fromJson(analysisData);
        final currentState = state as DashboardLoaded;
        final updatedReports = [analysis, ...currentState.reports];

        emit(
          currentState.copyWith(
            reports: updatedReports,
            latestAnalysis: analysis,
          ),
        );
      } else if (type == 'stream' && state is DashboardLoaded) {
        // Handle stream data if needed
        print('Received stream data: ${event.data['data']}');
      }
    } catch (e) {
      print('Error processing WebSocket message: $e');
    }
  }

  Future<void> _onRefreshDashboard(
    RefreshDashboardEvent event,
    Emitter<DashboardState> emit,
  ) async {
    add(const LoadDashboardEvent());
  }

  @override
  Future<void> close() {
    _wsSubscription?.cancel();
    apiService.closeWebSocket();
    return super.close();
  }
}
