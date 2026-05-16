part of 'dashboard_bloc.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

class LoadDashboardEvent extends DashboardEvent {
  const LoadDashboardEvent();
}

class AnalyzeSensorDataEvent extends DashboardEvent {
  final double hfConcentration;
  final double so2Level;
  final double temperature;
  final double pressure;
  final double workerCompliance;
  final int incidentsCount;
  final double corrosionIndex;
  final double dustLevel;
  final double humidity;
  final String? batchId;
  final String? workerId;

  const AnalyzeSensorDataEvent({
    required this.hfConcentration,
    required this.so2Level,
    required this.temperature,
    required this.pressure,
    required this.workerCompliance,
    required this.incidentsCount,
    required this.corrosionIndex,
    required this.dustLevel,
    required this.humidity,
    this.batchId,
    this.workerId,
  });

  @override
  List<Object?> get props => [
    hfConcentration,
    so2Level,
    temperature,
    pressure,
    workerCompliance,
    incidentsCount,
    corrosionIndex,
    dustLevel,
    humidity,
    batchId,
    workerId,
  ];
}

class LoadReportsEvent extends DashboardEvent {
  final int limit;
  final String? priority;
  final String? workerId;
  final String? batchId;

  const LoadReportsEvent({
    this.limit = 50,
    this.priority,
    this.workerId,
    this.batchId,
  });

  @override
  List<Object?> get props => [limit, priority, workerId, batchId];
}

class LoadStatisticsEvent extends DashboardEvent {
  const LoadStatisticsEvent();
}

class LoadAlertsEvent extends DashboardEvent {
  final int limit;

  const LoadAlertsEvent({this.limit = 20});

  @override
  List<Object?> get props => [limit];
}

class ClearAlertsEvent extends DashboardEvent {
  const ClearAlertsEvent();
}

class ConnectWebSocketEvent extends DashboardEvent {
  const ConnectWebSocketEvent();
}

class DisconnectWebSocketEvent extends DashboardEvent {
  const DisconnectWebSocketEvent();
}

class WebSocketMessageReceivedEvent extends DashboardEvent {
  final Map<String, dynamic> data;

  const WebSocketMessageReceivedEvent({required this.data});

  @override
  List<Object?> get props => [data];
}

class RefreshDashboardEvent extends DashboardEvent {
  const RefreshDashboardEvent();
}
