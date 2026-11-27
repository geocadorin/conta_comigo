import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/money_input_formatter.dart';
import '../../../../routes/app_routes.dart';
import '../../controllers/cash_flow_controller.dart';
import '../../models/cash_movement_model.dart';

class CashFlowPage extends GetView<CashFlowController> {
  const CashFlowPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        children: [
          Text('Meu Caixa', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
          // Card de Saldo Inicial editável
          Obx(
            () => Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Saldo Inicial do Caixa',
                          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          CurrencyFormatter.formatCents(
                            controller.initialBalanceCents.value,
                          ),
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => _openEditInitialBalance(context),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Alterar'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            tileColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            leading: const Icon(Icons.tune_rounded, color: AppColors.primary),
            title: const Text(
              'Gerenciar Serviços do Salão',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Get.toNamed(AppRoutes.servicesManage),
          ),
          const SizedBox(height: 22),
          const Text(
            'Extrato Completo (por data)',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Obx(
            () => TextField(
              controller: controller.searchTextController,
              onChanged: (v) => controller.statementSearch.value = v,
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                hintText: 'Buscar por pessoa, serviço ou forma...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: controller.statementSearch.value.isNotEmpty
                    ? TextButton(
                        onPressed: controller.clearStatementSearch,
                        child: const Text(
                          'Limpar',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      )
                    : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 46,
            child: Obx(() {
              final active = controller.statementFilter.value;
              const items = [
                (StatementFilter.tudo, 'Tudo'),
                (StatementFilter.entradas, 'Entradas'),
                (StatementFilter.pagamentos, 'Pagamentos'),
              ];

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final (filter, label) = items[index];
                  final selected = active == filter;
                  return ChoiceChip(
                    label: Text(
                      label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    backgroundColor: AppColors.surface,
                    side: const BorderSide(color: AppColors.border),
                    shape: const StadiumBorder(),
                    onSelected: (_) => controller.statementFilter.value = filter,
                  );
                },
              );
            }),
          ),
          // Filtro rápido por Credor
          Obx(() {
            final creditors = controller.availableCreditors;
            if (creditors.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: creditors.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    if (index == 0) {
                      final selected = controller.selectedCreditor.value == null;
                      return ChoiceChip(
                        label: const Text('Todas as pessoas'),
                        selected: selected,
                        selectedColor: AppColors.primarySoft,
                        onSelected: (_) => controller.selectedCreditor.value = null,
                      );
                    }
                    final name = creditors[index - 1];
                    final selected = controller.selectedCreditor.value == name;
                    return ChoiceChip(
                      label: Text(name),
                      selected: selected,
                      selectedColor: AppColors.primarySoft,
                      onSelected: (_) {
                        controller.selectedCreditor.value = selected ? null : name;
                        if (!selected) {
                          controller.statementFilter.value = StatementFilter.pagamentos;
                        }
                      },
                    );
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          Obx(() {
            final list = controller.filteredMovements;
            if (list.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Text(
                  'Nenhuma movimentação encontrada neste filtro.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              );
            }

            return Column(
              children: list.map((m) {
                final isPositive = m.signedAmountCents >= 0;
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
                        m.isReversal
                            ? Icons.undo_rounded
                            : (isPositive
                                ? Icons.arrow_downward_rounded
                                : Icons.arrow_upward_rounded),
                        color: m.isReversal
                            ? AppColors.warning
                            : (isPositive ? AppColors.positive : AppColors.danger),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              '${DateFormatter.formatBr(m.date)} • ${m.subtitle}',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${isPositive ? "+" : "-"}${CurrencyFormatter.formatCents(m.signedAmountCents.abs())}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: isPositive ? AppColors.positive : AppColors.danger,
                            ),
                          ),
                          Text(
                            'Saldo: ${CurrencyFormatter.formatCents(m.balanceAfterCents)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            );
          }),
        ],
      ),
    );
  }

  void _openEditInitialBalance(BuildContext context) {
    final ctrl = TextEditingController(
      text: CurrencyFormatter.formatCents(controller.initialBalanceCents.value),
    );

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Saldo Inicial do Caixa'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Informe quanto dinheiro você já tinha no caixa antes de começar a lançar no aplicativo.',
              style: TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              inputFormatters: [MoneyInputFormatter()],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(labelText: 'Valor inicial'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 46)),
            onPressed: () async {
              final cents = CurrencyFormatter.parseToCents(ctrl.text);
              final ok = await controller.saveInitialBalance(cents);
              if (ok && ctx.mounted) {
                Navigator.pop(ctx);
                Get.snackbar(
                  'Saldo inicial atualizado',
                  'Seu caixa foi recalculado automaticamente.',
                  backgroundColor: AppColors.positiveBg,
                  colorText: AppColors.positive,
                );
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
