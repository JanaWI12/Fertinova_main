import '../../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn(String email, String password);
  Future<UserModel> signUp(
    String name,
    String email,
    String password,
    String role,
    String shift,
    String phone,
  );
  Future<void> signOut();
  Future<UserModel?> getCurrentUser();
}
