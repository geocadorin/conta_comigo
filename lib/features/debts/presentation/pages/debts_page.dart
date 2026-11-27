import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../routes/app_routes.dart';
import '../../controllers/debts_controller.dart';
import '../../models/debt_model.dart';

class DebtsPage extends GetView<DebtsController> {
  const DebtsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: controller.loadDebts,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        children: [
          Text('Minhas Dívidas', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 14),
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
                    'Total que ainda falta pagar',
                    style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.formatCents(controller.totalRemainingCents),
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (controller.totalWeeklyPlanCents > 0) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Planejado por semana: ${CurrencyFormatter.formatCents(controller.totalWeeklyPlanCents)} (não desconta até pagar)',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.debtForm),
            icon: const Icon(Icons.add_circle_outline_rounded, size: 24),
            label: const Text('Cadastrar Nova Dívida'),
          ),
          const SizedBox(height: 16),
          Obx(
            () => TextField(
              controller: controller.searchTextController,
              onChanged: (v) => controller.searchQuery.value = v,
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                hintText: 'Buscar por nome ou motivo...',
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
              final active = controller.activeFilter.value;
              final items = [
                (DebtFilter.todas, 'Todas (${controller.countByFilter(DebtFilter.todas)})'),
                (DebtFilter.naoQuitadas, 'Não quitadas (${controller.countByFilter(DebtFilter.naoQuitadas)})'),
                (DebtFilter.atrasadas, 'Atrasadas (${controller.countByFilter(DebtFilter.atrasadas)})'),
                (DebtFilter.quitadas, 'Quitadas (${controller.countByFilter(DebtFilter.quitadas)})'),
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
                    onSelected: (_) => controller.activeFilter.value = filter,
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 16),
          Obx(() {
            if (controller.isLoading.value && controller.debts.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            final list = controller.filteredDebts;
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
                    Icon(Icons.inbox_outlined, size: 44, color: AppColors.textSecondary),
                    SizedBox(height: 10),
                    Text(
                      'Nenhuma dívida encontrada neste filtro.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: list
                  .map((debt) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _DebtCard(debt: debt),
                      ))
                  .toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({required this.debt});
  final DebtModel debt;

  @override
  Widget build(BuildContext context) {
    final (badgeText, badgeBg, badgeFg) = switch (debt.dueAlertStatus) {
      DueAlertStatus.concluida => ('Quitada', AppColors.positiveBg, AppColors.positive),
      DueAlertStatus.atrasado => ('Atrasada', AppColors.dangerBg, AppColors.danger),
      DueAlertStatus.venceEmBreve => ('Vence em breve', AppColors.warningBg, AppColors.warning),
      DueAlertStatus.noPrazo => ('No prazo', AppColors.primarySoft, AppColors.primary),
      DueAlertStatus.semPrazo => ('Sem data', AppColors.background, AppColors.textSecondary),
    };

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => Get.toNamed(AppRoutes.debtDetail, arguments: debt.id),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    debt.creditorName,
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeText,
                    style: TextStyle(
                      color: badgeFg,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              debt.description,
              style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: debt.progress,
                minHeight: 10,
                backgroundColor: AppColors.primarySoft,
                color: debt.remainingCents == 0 ? AppColors.positive : AppColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Falta: ${CurrencyFormatter.formatCents(debt.remainingCents)}',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
                Text(
                  'Pago: ${CurrencyFormatter.formatCents(debt.netPaidCents)}',
                  style: const TextStyle(fontSize: 15, color: AppColors.textSecondary),
                ),
              ],
            ),
            if (debt.nextDueDate != null && debt.remainingCents > 0) ...[
              const SizedBox(height: 6),
              Text(
                'Próximo vencimento: ${DateFormatter.formatBr(debt.nextDueDate!)}',
                style: const TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
