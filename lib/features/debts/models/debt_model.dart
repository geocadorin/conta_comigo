import '../../../core/utils/date_formatter.dart';
import 'debt_payment_model.dart';

enum DebtStatus { pendente, parcialmentePaga, quitada }

enum DueAlertStatus { concluida, semPrazo, atrasado, venceEmBreve, noPrazo }

class DebtModel {
  const DebtModel({
    required this.id,
    required this.code,
    required this.creditorName,
    required this.description,
    required this.debtDate,
    required this.originalAmountCents,
    this.weeklyPlanCents,
    this.agreedWeekday,
    this.nextDueDate,
    this.payments = const [],
  });

  final String id;
  final String code;
  final String creditorName;
  final String description;
  final DateTime debtDate;
  final int originalAmountCents;
  final int? weeklyPlanCents;
  final int? agreedWeekday;
  final DateTime? nextDueDate;
  final List<DebtPaymentModel> payments;

  /// Total líquido pago em centavos (pagamentos - estornos)
  int get netPaidCents {
    var total = 0;
    for (final p in payments) {
      total += p.isReversal ? -p.amountCents : p.amountCents;
    }
    return total;
  }

  int get remainingCents {
    final diff = originalAmountCents - netPaidCents;
    return diff < 0 ? 0 : diff;
  }

  double get progress {
    if (originalAmountCents <= 0) return 0;
    final ratio = netPaidCents / originalAmountCents;
    return ratio.clamp(0.0, 1.0);
  }

  DebtStatus get status {
    if (remainingCents == 0) return DebtStatus.quitada;
    if (netPaidCents > 0) return DebtStatus.parcialmentePaga;
    return DebtStatus.pendente;
  }

  DueAlertStatus get dueAlertStatus {
    if (remainingCents == 0) return DueAlertStatus.concluida;
    if (nextDueDate == null) return DueAlertStatus.semPrazo;

    final today = DateFormatter.todayOnly();
    final due = DateTime(nextDueDate!.year, nextDueDate!.month, nextDueDate!.day);

    if (due.isBefore(today)) return DueAlertStatus.atrasado;
    if (!due.isAfter(today.add(const Duration(days: 3)))) {
      return DueAlertStatus.venceEmBreve;
    }
    return DueAlertStatus.noPrazo;
  }

  factory DebtModel.fromMap(
    Map<String, dynamic> map, {
    List<DebtPaymentModel> payments = const [],
  }) {
    return DebtModel(
      id: map['id'] as String,
      code: map['code'] as String,
      creditorName: map['creditor_name'] as String,
      description: map['description'] as String,
      debtDate: DateFormatter.parseIsoDate(map['debt_date'] as String),
      originalAmountCents: (map['original_amount_cents'] as num).toInt(),
      weeklyPlanCents: (map['weekly_plan_cents'] as num?)?.toInt(),
      agreedWeekday: (map['agreed_weekday'] as num?)?.toInt(),
      nextDueDate: map['next_due_date'] != null
          ? DateFormatter.parseIsoDate(map['next_due_date'] as String)
          : null,
      payments: payments,
    );
  }
}
