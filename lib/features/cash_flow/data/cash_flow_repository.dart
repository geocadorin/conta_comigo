import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';

class CashFlowRepository {
  CashFlowRepository(this._supabaseService);
  final SupabaseService _supabaseService;

  SupabaseClient get _client => _supabaseService.client;

  Future<({int initialBalanceCents, bool initialSetupDone})> fetchSettings() async {
    final userId = _supabaseService.currentUser!.id;
    final data = await _client
        .from('user_financial_settings')
        .select('initial_balance_cents, initial_setup_done')
        .eq('user_id', userId)
        .maybeSingle();

    if (data == null) {
      return (initialBalanceCents: 0, initialSetupDone: false);
    }

    return (
      initialBalanceCents: (data['initial_balance_cents'] as num).toInt(),
      initialSetupDone: data['initial_setup_done'] as bool,
    );
  }

  Future<void> updateInitialBalance(int cents) async {
    final userId = _supabaseService.currentUser!.id;
    await _client.from('user_financial_settings').upsert(
      {
        'user_id': userId,
        'initial_balance_cents': cents,
        'initial_setup_done': true,
      },
      onConflict: 'user_id',
    );
  }
}
