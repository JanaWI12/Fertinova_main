import '../../domain/entities/worker_entity.dart';

class WorkerModel extends WorkerEntity {
  const WorkerModel({
    required super.id,
    required super.name,
    required super.role,
    required super.shift,
    required super.isActive,
    super.phone,
    super.email,
    required super.createdAt,
  });

  factory WorkerModel.fromMap(Map<String, dynamic> map) {
    return WorkerModel(
      id: map['id'] as String,
      name: map['name'] as String,
      role: map['role'] as String,
      shift: map['shift'] as String,
      isActive: map['is_active'] as bool? ?? true,
      phone: map['phone'] as String?,
      email: map['email'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'role': role,
      'shift': shift,
      'is_active': isActive,
      'phone': phone,
      'email': email,
      'created_at': createdAt.toIso8601String(),
    };
  }

  WorkerModel copyWith({
    String? id,
    String? name,
    String? role,
    String? shift,
    bool? isActive,
    String? phone,
    String? email,
    DateTime? createdAt,
  }) {
    return WorkerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      shift: shift ?? this.shift,
      isActive: isActive ?? this.isActive,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
