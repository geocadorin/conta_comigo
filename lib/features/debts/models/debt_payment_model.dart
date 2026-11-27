import '../../../core/utils/date_formatter.dart';

class DebtPaymentModel {
  const DebtPaymentModel({
    required this.id,
    required this.debtId,
    required this.paymentDate,
    required this.amountCents,
    required this.paymentMethod,
    required this.entryType,
    required this.balanceAfterCents,
    required this.createdAt,
    this.notes,
    this.reversedPaymentId,
  });

  final String id;
  final String debtId;
  final DateTime paymentDate;
  final int amountCents;
  final String paymentMethod;
  final String? notes;
  final String entryType; // 'payment' | 'reversal'
  final String? reversedPaymentId;
  final int balanceAfterCents;
  final DateTime createdAt;

  bool get isReversal => entryType == 'reversal';

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'pix':
        return 'Pix';
      case 'dinheiro':
        return 'Dinheiro';
      case 'transferencia':
        return 'Transferência';
      default:
        return 'Outro';
    }
  }

  factory DebtPaymentModel.fromMap(Map<String, dynamic> map) {
    return DebtPaymentModel(
      id: map['id'] as String,
      debtId: map['debt_id'] as String,
      paymentDate: DateFormatter.parseIsoDate(map['payment_date'] as String),
      amountCents: (map['amount_cents'] as num).toInt(),
      paymentMethod: map['payment_method'] as String,
      notes: map['notes'] as String?,
      entryType: map['entry_type'] as String,
      reversedPaymentId: map['reversed_payment_id'] as String?,
      balanceAfterCents: (map['balance_after_cents'] as num).toInt(),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
