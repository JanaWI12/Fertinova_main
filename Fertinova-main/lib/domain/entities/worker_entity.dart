import 'package:equatable/equatable.dart';

class WorkerEntity extends Equatable {
  final String id;
  final String name;
  final String role;
  final String shift;
  final bool isActive;
  final String? phone;
  final String? email;
  final DateTime createdAt;

  const WorkerEntity({
    required this.id,
    required this.name,
    required this.role,
    required this.shift,
    required this.isActive,
    this.phone,
    this.email,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        role,
        shift,
        isActive,
        phone,
        email,
        createdAt,
      ];
}
