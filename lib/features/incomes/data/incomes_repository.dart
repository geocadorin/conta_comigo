import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../models/income_model.dart';
import '../models/service_item_model.dart';

class IncomesRepository {
  IncomesRepository(this._supabaseService);
  final SupabaseService _supabaseService;

  SupabaseClient get _client => _supabaseService.client;

  Future<List<ServiceItemModel>> fetchServices() async {
    final data = await _client
        .from('services')
        .select()
        .order('sort_order', ascending: true)
        .order('name', ascending: true);

    return (data as List<dynamic>)
        .map((e) => ServiceItemModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createService(String name, int sortOrder) async {
    final userId = _supabaseService.currentUser!.id;
    await _client.from('services').insert({
      'user_id': userId,
      'name': name.trim(),
      'is_active': true,
      'sort_order': sortOrder,
    });
  }

  Future<void> toggleServiceActive(String serviceId, bool isActive) async {
    await _client
        .from('services')
        .update({'is_active': isActive})
        .eq('id', serviceId);
  }

  Future<List<IncomeModel>> fetchIncomes() async {
    final data = await _client
        .from('incomes')
        .select()
        .order('received_at', ascending: false)
        .order('created_at', ascending: false);

    return (data as List<dynamic>)
        .map((e) => IncomeModel.fromMap(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> createIncome({
    required ServiceItemModel service,
    required int amountCents,
    required String paymentMethod,
    required DateTime receivedAt,
    String? clientName,
    String? description,
  }) async {
    final userId = _supabaseService.currentUser!.id;
    await _client.from('incomes').insert({
      'user_id': userId,
      'service_id': service.id,
      'service_name_snapshot': service.name,
      'client_name':
          (clientName != null && clientName.trim().isNotEmpty) ? clientName.trim() : null,
      'description':
          (description != null && description.trim().isNotEmpty) ? description.trim() : null,
      'amount_cents': amountCents,
      'payment_method': paymentMethod,
      'received_at': DateFormatter.toIsoDate(receivedAt),
      'entry_type': 'income',
    });
  }

  Future<void> reverseIncome({
    required String incomeId,
    String? notes,
  }) async {
    await _client.rpc(
      'reverse_income',
      params: {
        'p_income_id': incomeId,
        'p_notes': notes ?? 'ESTORNO / AJUSTE',
      },
    );
  }
}
