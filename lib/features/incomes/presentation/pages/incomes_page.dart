import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../routes/app_routes.dart';
import '../../controllers/incomes_controller.dart';
import '../../models/income_model.dart';

class IncomesPage extends GetView<IncomesController> {
  const IncomesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.loadAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Entradas do Salão',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ),
              TextButton.icon(
                onPressed: () => Get.toNamed(AppRoutes.servicesManage),
                icon: const Icon(Icons.tune_rounded),
                label: const Text(
                  'Serviços',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Obx(
            () => Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Total recebido no período',
                    style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatCents(controller.filteredNetTotalCents),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.positive,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${controller.filteredValidCount} atendimento(s) registrado(s)',
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.incomeForm),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 24),
            label: const Text('Nova Entrada'),
          ),
          const SizedBox(height: 16),
          Obx(
            () => TextField(
              controller: controller.searchTextController,
              onChanged: (v) => controller.searchQuery.value = v,
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                hintText: 'Buscar por cliente ou serviço...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: controller.searchQuery.value.isNotEmpty
                    ? TextButton(
                        onPressed: controller.clearSearch,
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
              final active = controller.activePeriod.value;
              const items = [
                (IncomePeriodFilter.estaSemana, 'Esta semana'),
                (IncomePeriodFilter.esteMes, 'Este mês'),
                (IncomePeriodFilter.todas, 'Todas'),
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
                    onSelected: (_) => controller.activePeriod.value = filter,
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.isLoading.value && controller.incomes.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final list = controller.filteredIncomes;
            if (list.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.savings_outlined, size: 44, color: AppColors.textSecondary),
                    SizedBox(height: 10),
                    Text(
                      'Nenhuma entrada encontrada neste período.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            }

            final reversed = controller.reversedIds;
            return Column(
              children: list
                  .map(
                    (item) => _IncomeTile(
                      income: item,
                      alreadyReversed: reversed.contains(item.id),
                      onReverse: () => _confirmReverse(context, item),
                    ),
                  )
                  .toList(),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _confirmReverse(BuildContext context, IncomeModel item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Estornar esta entrada?'),
        content: Text(
          'O valor de ${CurrencyFormatter.formatCents(item.amountCents)} (${item.serviceNameSnapshot}) será descontado do caixa. O registro original continuará salvo no histórico.',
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
      final ok = await controller.reverseIncome(item.id);
      if (ok) {
        Get.snackbar(
          'Estorno realizado',
          'A entrada foi estornada mantendo o histórico seguro.',
          backgroundColor: AppColors.warningBg,
          colorText: AppColors.warning,
        );
      }
    }
  }
}

class _IncomeTile extends StatelessWidget {
  const _IncomeTile({
    required this.income,
    required this.alreadyReversed,
    required this.onReverse,
  });

  final IncomeModel income;
  final bool alreadyReversed;
  final VoidCallback onReverse;

  @override
  Widget build(BuildContext context) {
    final isRev = income.isReversal;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isRev ? AppColors.warningBg : AppColors.positiveBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isRev ? Icons.undo_rounded : Icons.arrow_downward_rounded,
              color: isRev ? AppColors.warning : AppColors.positive,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRev
                      ? 'Estorno: ${income.serviceNameSnapshot}'
                      : income.serviceNameSnapshot,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                if (income.clientName != null && income.clientName!.isNotEmpty)
                  Text(
                    'Cliente: ${income.clientName}',
                    style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                  ),
                Text(
                  '${DateFormatter.formatBr(income.receivedAt)} • ${income.paymentMethodLabel}',
                  style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isRev ? "-" : "+"}${CurrencyFormatter.formatCents(income.amountCents)}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: isRev ? AppColors.warning : AppColors.positive,
                ),
              ),
              if (!isRev && !alreadyReversed)
                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(60, 32),
                  ),
                  onPressed: onReverse,
                  child: const Text(
                    'Estornar',
                    style: TextStyle(
                      color: AppColors.danger,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
