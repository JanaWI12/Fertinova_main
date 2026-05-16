import 'package:equatable/equatable.dart';

abstract class WorkerEvent extends Equatable {
  const WorkerEvent();

  @override
  List<Object?> get props => [];
}

class FetchWorkersEvent extends WorkerEvent {
  const FetchWorkersEvent();
}

class FetchWorkerByIdEvent extends WorkerEvent {
  final String id;

  const FetchWorkerByIdEvent({required this.id});
}

class CreateWorkerEvent extends WorkerEvent {
  final String name;
  final String role;
  final String shift;
  final String? phone;
  final String? email;

  const CreateWorkerEvent({
    required this.name,
    required this.role,
    required this.shift,
    this.phone,
    this.email,
  });
}
