// lib/data/repository/auth_repository.dart
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile_model.dart';
import '../service/supabase_auth_service.dart';

class AuthRepository {
  AuthRepository(this._service);

  final SupabaseAuthService _service;

  User? get currentUser => _service.currentUser;
  Stream<AuthState> get authStateChanges => _service.authStateChanges;

  Future<ProfileModel?> getCurrentProfile() async {
    final user = _service.currentUser;
    if (user == null) return null;

    final data = await _service.fetchProfileWithRoles(user.id);
    if (data == null) return null;
    return ProfileModel.fromJson(data);
  }

  Future<void> signIn({required String email, required String password}) async {
    await _service.signInWithEmail(email: email, password: password);
  }

  Future<void> signInWithGoogle() async {
    final launched = await _service.signInWithGoogle();
    if (!launched) {
      throw Exception('No se pudo abrir el inicio de sesión con Google.');
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    await _service.signUpWithEmail(
      email: email,
      password: password,
      fullName: fullName,
    );
  }

  Future<void> becomeAgent() async {
    final user = _service.currentUser;
    if (user == null) throw Exception('Debes iniciar sesión primero.');
    await _service.assignAgentRole(user.id);
  }

  Future<void> signOut() => _service.signOut();
}
