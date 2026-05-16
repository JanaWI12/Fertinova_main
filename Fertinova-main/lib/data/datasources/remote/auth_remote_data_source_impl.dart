import 'package:supabase_flutter/supabase_flutter.dart';
import '../../models/user_model.dart';
import 'auth_remote_data_source.dart';

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final SupabaseClient supabase;

  AuthRemoteDataSourceImpl(this.supabase);

  @override
  Future<UserModel> signIn(String email, String password) async {
    final response = await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) throw Exception("Login failed");

    final worker = await supabase
        .from('workers')
        .select()
        .eq('id', user.id)
        .single();

    return UserModel.fromJson(worker);
  }

  @override
  Future<UserModel> signUp(
    String name,
    String email,
    String password,
    String role,
    String shift,
    String phone,
  ) async {
    final authRes = await supabase.auth.signUp(
      email: email,
      password: password,
    );

    final user = authRes.user;
    if (user == null) throw Exception("Signup failed");

    final uid = user.id;

    await supabase.from('workers').insert({
      'id': uid,
      'name': name,
      'role': role,
      'shift': shift,
      'is_active': true,
      'email': email,
      'phone': phone,
    });

    return UserModel(
      id: uid,
      name: name,
      email: email,
      role: role,
      shift: shift,
      phone: phone,
      isActive: true,
    );
  }

  @override
  Future<void> signOut() async {
    await supabase.auth.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final user = supabase.auth.currentUser;
    if (user == null) return null;

    final worker = await supabase
        .from('workers')
        .select()
        .eq('id', user.id)
        .single();

    return UserModel.fromJson(worker);
  }
}
