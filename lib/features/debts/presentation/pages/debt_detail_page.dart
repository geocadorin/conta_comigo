import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/money_input_formatter.dart';
import '../../controllers/debts_controller.dart';
import '../../models/debt_model.dart';
import '../../models/debt_payment_model.dart';

class DebtDetailPage extends GetView<DebtsController> {
  const DebtDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final debtId = Get.arguments as String;

    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes da Dívida')),
      body: Obx(() {
        final debt = controller.findById(debtId);
        if (debt == null) {
          return const Center(child: Text('Dívida não encontrada.'));
        }

        final reversedIds = debt.payments
            .where((p) => p.reversedPaymentId != null)
            .map((p) => p.reversedPaymentId!)
            .toSet();

        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    debt.creditorName,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${debt.description} • ${debt.code}',
                    style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: debt.progress,
                      minHeight: 12,
                      backgroundColor: AppColors.primarySoft,
                      color: debt.remainingCents == 0
                          ? AppColors.positive
                          : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _Metric(
                        label: 'Ainda falta',
                        value: CurrencyFormatter.formatCents(debt.remainingCents),
                        highlight: true,
                      ),
                      _Metric(
                        label: 'Já pago',
                        value: CurrencyFormatter.formatCents(debt.netPaidCents),
                      ),
                      _Metric(
                        label: 'Total',
                        value: CurrencyFormatter.formatCents(debt.originalAmountCents),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (debt.remainingCents > 0)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
                onPressed: () => _openPaymentSheet(context, debt),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('Registrar Pagamento'),
              ),
            const SizedBox(height: 24),
            const Text(
              'Histórico de Pagamentos',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 10),
            if (debt.payments.isEmpty)
              const Text(
                'Nenhum pagamento registrado ainda.',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              )
            else
              ...debt.payments.map(
                (p) => _PaymentTile(
                  payment: p,
                  alreadyReversed: reversedIds.contains(p.id),
                  onReverse: () => _confirmReverse(context, p),
                ),
              ),
          ],
        );
      }),
    );
  }

  void _openPaymentSheet(BuildContext context, DebtModel debt) {
    final suggested = debt.weeklyPlanCents != null &&
            debt.weeklyPlanCents! > 0 &&
            debt.weeklyPlanCents! <= debt.remainingCents
        ? debt.weeklyPlanCents!
        : debt.remainingCents;

    final amountCtrl = TextEditingController(
      text: CurrencyFormatter.formatCents(suggested),
    );
    final notesCtrl = TextEditingController();
    String method = 'pix';
    bool advanceDueDate = debt.nextDueDate != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            20,
            20,
            MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pagar ${debt.creditorName}',
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Saldo restante: ${CurrencyFormatter.formatCents(debt.remainingCents)}',
                  style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [MoneyInputFormatter()],
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
                  decoration: const InputDecoration(labelText: 'Valor pago agora'),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Forma de pagamento',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ('pix', 'Pix'),
                    ('dinheiro', 'Dinheiro'),
                    ('transferencia', 'Transferência'),
                    ('outro', 'Outro'),
                  ].map((item) {
                    final selected = method == item.$1;
                    return ChoiceChip(
                      label: Text(
                        item.$2,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: selected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                      selected: selected,
                      selectedColor: AppColors.primary,
                      onSelected: (_) => setModalState(() => method = item.$1),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Observação (opcional)',
                    hintText: 'Ex.: Parcela da semana',
                  ),
                ),
                if (debt.nextDueDate != null) ...[
                  const SizedBox(height: 10),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: advanceDueDate,
                    title: const Text(
                      'Avançar próximo vencimento em 7 dias',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    onChanged: (v) => setModalState(() => advanceDueDate = v),
                  ),
                ],
                const SizedBox(height: 16),
                Obx(
                  () => ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () async {
                            final cents = CurrencyFormatter.parseToCents(amountCtrl.text);
                            if (cents <= 0) return;
                            final ok = await controller.registerPayment(
                              debtId: debt.id,
                              paymentDate: DateFormatter.todayOnly(),
                              amountCents: cents,
                              paymentMethod: method,
                              notes: notesCtrl.text,
                              advanceDueDate: advanceDueDate,
                            );
                            if (ok && ctx.mounted) {
                              Navigator.pop(ctx);
                              Get.snackbar(
                                'Pagamento registrado',
                                'Valor de ${CurrencyFormatter.formatCents(cents)} salvo no histórico.',
                                backgroundColor: AppColors.positiveBg,
                                colorText: AppColors.positive,
                              );
                            }
                          },
                    child: controller.isSubmitting.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Confirmar Pagamento'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReverse(BuildContext context, DebtPaymentModel p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Estornar pagamento?'),
        content: Text(
          'O valor de ${CurrencyFormatter.formatCents(p.amountCents)} voltará para o seu caixa e para o saldo da dívida. O registro antigo continuará salvo no histórico.',
          style: const TextStyle(fontSize: 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(120, 46),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Estornar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final ok = await controller.reversePayment(paymentId: p.id);
      if (ok) {
        Get.snackbar(
          'Estorno realizado',
          'O saldo foi atualizado mantendo o histórico seguro.',
          backgroundColor: AppColors.warningBg,
          colorText: AppColors.warning,
        );
      }
    }
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: highlight ? 18 : 16,
            fontWeight: FontWeight.w800,
            color: highlight ? AppColors.primary : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.payment,
    required this.alreadyReversed,
    required this.onReverse,
  });

  final DebtPaymentModel payment;
  final bool alreadyReversed;
  final VoidCallback onReverse;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            payment.isReversal ? Icons.undo_rounded : Icons.check_circle_outline_rounded,
            color: payment.isReversal ? AppColors.warning : AppColors.positive,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${payment.isReversal ? "Estorno" : "Pagamento"} • ${CurrencyFormatter.formatCents(payment.amountCents)}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                Text(
                  '${DateFormatter.formatBr(payment.paymentDate)} • ${payment.paymentMethodLabel}',
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
                if (payment.notes != null && payment.notes!.isNotEmpty)
                  Text(
                    payment.notes!,
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
              ],
            ),
          ),
          if (!payment.isReversal && !alreadyReversed)
            TextButton(
              onPressed: onReverse,
              child: const Text(
                'Estornar',
                style: TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
