part of 'dashboard_bloc.dart';

abstract class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

class DashboardLoaded extends DashboardState {
  final List<AnalysisResponse> reports;
  final Statistics statistics;
  final List<AlertNotification> alerts;
  final AnalysisResponse? latestAnalysis;
  final bool isWebSocketConnected;

  const DashboardLoaded({
    required this.reports,
    required this.statistics,
    required this.alerts,
    this.latestAnalysis,
    this.isWebSocketConnected = false,
  });

  DashboardLoaded copyWith({
    List<AnalysisResponse>? reports,
    Statistics? statistics,
    List<AlertNotification>? alerts,
    AnalysisResponse? latestAnalysis,
    bool? isWebSocketConnected,
  }) {
    return DashboardLoaded(
      reports: reports ?? this.reports,
      statistics: statistics ?? this.statistics,
      alerts: alerts ?? this.alerts,
      latestAnalysis: latestAnalysis ?? this.latestAnalysis,
      isWebSocketConnected: isWebSocketConnected ?? this.isWebSocketConnected,
    );
  }

  @override
  List<Object?> get props => [
    reports,
    statistics,
    alerts,
    latestAnalysis,
    isWebSocketConnected,
  ];
}

class DashboardError extends DashboardState {
  final String message;

  const DashboardError({required this.message});

  @override
  List<Object?> get props => [message];
}

class AnalysisInProgress extends DashboardState {
  const AnalysisInProgress();
}

class AnalysisCompleted extends DashboardState {
  final AnalysisResponse analysis;

  const AnalysisCompleted({required this.analysis});

  @override
  List<Object?> get props => [analysis];
}

class WebSocketConnected extends DashboardState {
  const WebSocketConnected();
}

class WebSocketDisconnected extends DashboardState {
  const WebSocketDisconnected();
}

class AlertReceived extends DashboardState {
  final AlertNotification alert;
  final List<AlertNotification> allAlerts;

  const AlertReceived({required this.alert, required this.allAlerts});

  @override
  List<Object?> get props => [alert, allAlerts];
}
