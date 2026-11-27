import '../../../core/utils/date_formatter.dart';

class IncomeModel {
  const IncomeModel({
    required this.id,
    required this.serviceNameSnapshot,
    required this.amountCents,
    required this.paymentMethod,
    required this.receivedAt,
    required this.entryType,
    required this.createdAt,
    this.serviceId,
    this.clientName,
    this.description,
    this.reversedEntryId,
  });

  final String id;
  final String? serviceId;
  final String serviceNameSnapshot;
  final String? clientName;
  final String? description;
  final int amountCents;
  final String paymentMethod; // pix | dinheiro | debito | credito | outro
  final DateTime receivedAt;
  final String entryType; // income | reversal
  final String? reversedEntryId;
  final DateTime createdAt;

  bool get isReversal => entryType == 'reversal';

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'pix':
        return 'Pix';
      case 'dinheiro':
        return 'Dinheiro';
      case 'debito':
        return 'Cartão de Débito';
      case 'credito':
        return 'Cartão de Crédito';
      default:
        return 'Outro';
    }
  }

  factory IncomeModel.fromMap(Map<String, dynamic> map) {
    return IncomeModel(
      id: map['id'] as String,
      serviceId: map['service_id'] as String?,
      serviceNameSnapshot: map['service_name_snapshot'] as String,
      clientName: map['client_name'] as String?,
      description: map['description'] as String?,
      amountCents: (map['amount_cents'] as num).toInt(),
      paymentMethod: map['payment_method'] as String,
      receivedAt: DateFormatter.parseIsoDate(map['received_at'] as String),
      entryType: map['entry_type'] as String,
      reversedEntryId: map['reversed_entry_id'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
