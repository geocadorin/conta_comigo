enum CashMovementType { income, debtPayment }

class CashMovementModel {
  const CashMovementModel({
    required this.id,
    required this.date,
    required this.createdAt,
    required this.title,
    required this.subtitle,
    required this.type,
    required this.signedAmountCents,
    required this.isReversal,
    this.creditorName,
    this.balanceAfterCents = 0,
  });

  final String id;
  final DateTime date;
  final DateTime createdAt;
  final String title;
  final String subtitle;
  final CashMovementType type;
  /// Positivo = entra dinheiro no caixa; Negativo = sai dinheiro do caixa
  final int signedAmountCents;
  final bool isReversal;
  final String? creditorName;
  final int balanceAfterCents;

  CashMovementModel copyWith({int? balanceAfterCents}) {
    return CashMovementModel(
      id: id,
      date: date,
      createdAt: createdAt,
      title: title,
      subtitle: subtitle,
      type: type,
      signedAmountCents: signedAmountCents,
      isReversal: isReversal,
      creditorName: creditorName,
      balanceAfterCents: balanceAfterCents ?? this.balanceAfterCents,
    );
  }
}
