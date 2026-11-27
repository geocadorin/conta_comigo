import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';

class DebtsRepository {
  DebtsRepository(this._supabaseService);
  final SupabaseService _supabaseService;

  SupabaseClient get _client => _supabaseService.client;

  Future<List<DebtModel>> fetchDebtsWithPayments() async {
    final debtsData = await _client
        .from('debts')
        .select()
        .order('created_at', ascending: false);

    final paymentsData = await _client
        .from('debt_payments')
        .select()
        .order('payment_date', ascending: false)
        .order('created_at', ascending: false);

    final paymentsByDebt = <String, List<DebtPaymentModel>>{};
    for (final raw in paymentsData as List<dynamic>) {
      final p = DebtPaymentModel.fromMap(raw as Map<String, dynamic>);
      paymentsByDebt.putIfAbsent(p.debtId, () => []).add(p);
    }

    return (debtsData as List<dynamic>).map((raw) {
      final map = raw as Map<String, dynamic>;
      final id = map['id'] as String;
      return DebtModel.fromMap(map, payments: paymentsByDebt[id] ?? const []);
    }).toList();
  }

  Future<void> createDebt({
    required String creditorName,
    required String description,
    required DateTime debtDate,
    required int originalAmountCents,
    int? weeklyPlanCents,
    int? agreedWeekday,
    DateTime? nextDueDate,
  }) async {
    final userId = _supabaseService.currentUser!.id;

    // Gera próximo código sequencial DIV-01, DIV-02...
    final existing = await _client.from('debts').select('id');
    final nextNumber = (existing as List<dynamic>).length + 1;
    final code = 'DIV-${nextNumber.toString().padLeft(2, '0')}';

    await _client.from('debts').insert({
      'user_id': userId,
      'code': code,
      'creditor_name': creditorName.trim(),
      'description': description.trim(),
      'debt_date': DateFormatter.toIsoDate(debtDate),
      'original_amount_cents': originalAmountCents,
      'weekly_plan_cents': weeklyPlanCents,
      'agreed_weekday': agreedWeekday,
      'next_due_date':
          nextDueDate != null ? DateFormatter.toIsoDate(nextDueDate) : null,
    });
  }

  Future<void> registerPayment({
    required String debtId,
    required DateTime paymentDate,
    required int amountCents,
    required String paymentMethod,
    String? notes,
    bool advanceDueDate = false,
  }) async {
    await _client.rpc(
      'register_debt_payment',
      params: {
        'p_debt_id': debtId,
        'p_payment_date': DateFormatter.toIsoDate(paymentDate),
        'p_amount_cents': amountCents,
        'p_payment_method': paymentMethod,
        'p_notes': notes,
        'p_advance_due_date': advanceDueDate,
      },
    );
  }

  Future<void> reversePayment({
    required String paymentId,
    String? notes,
  }) async {
    await _client.rpc(
      'reverse_debt_payment',
      params: {
        'p_payment_id': paymentId,
        'p_notes': notes ?? 'ESTORNO / AJUSTE',
      },
    );
  }
}
