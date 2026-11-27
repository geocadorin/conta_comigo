import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';

class AuthRepository {
  AuthRepository(this._supabaseService);
  final SupabaseService _supabaseService;

  SupabaseClient get _client => _supabaseService.client;

  Session? get currentSession => _client.auth.currentSession;
  Stream<AuthState> get onAuthStateChange => _client.auth.onAuthStateChange;

  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    // Garante que saldo inicial e os 12 serviços existam no primeiro acesso
    await _client.rpc('ensure_user_initialized');
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }
}
