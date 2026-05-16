class Worker {
  final String id;
  final String name;
  final String role;
  final String shift;
  final bool isActive;
  final String? phone;
  final String? email;
  final DateTime createdAt;

  Worker({
    required this.id,
    required this.name,
    required this.role,
    required this.shift,
    required this.isActive,
    this.phone,
    this.email,
    required this.createdAt,
  });

  factory Worker.fromMap(Map<String, dynamic> map) {
    return Worker(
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
}
