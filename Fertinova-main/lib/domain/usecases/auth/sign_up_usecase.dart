import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../core/errors/failures.dart';
import '../../../core/usecases/usecase.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

class SignUpParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final String role;
  final String shift;
  final String phone;

  const SignUpParams({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    required this.shift,
    required this.phone,
  });

  @override
  List<Object> get props => [name, email, password, role, shift, phone];
}

class SignUpUseCase implements UseCase<User, SignUpParams> {
  final AuthRepository repository;

  SignUpUseCase(this.repository);

  @override
  Future<Either<Failure, User>> call(SignUpParams params) async {
    return await repository.signUp(
      params.name,
      params.email,
      params.password,
      params.role,
      params.shift,
      params.phone,
    );
  }
}
