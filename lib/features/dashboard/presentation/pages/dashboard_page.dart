import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../routes/app_routes.dart';
import '../../../cash_flow/controllers/cash_flow_controller.dart';
import '../../../debts/controllers/debts_controller.dart';

class DashboardPage extends GetView<CashFlowController> {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final debtsCtrl = Get.find<DebtsController>();

    return RefreshIndicator(
      onRefresh: controller.refreshAll,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
        children: [
          Text(
            'Olá! Hoje é ${DateFormatter.formatBr(DateTime.now())}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          // Hero Card: Quanto posso gastar hoje?
          Obx(() {
            final balance = controller.currentCashBalanceCents;
            final isNegative = balance < 0;
            return Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: isNegative ? AppColors.danger : AppColors.primary,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quanto posso gastar hoje?',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    CurrencyFormatter.formatCents(balance),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    isNegative
                        ? 'Atenção: seu caixa está negativo.'
                        : 'Dinheiro real disponível no seu caixa agora.',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 14),
          // Atalhos rápidos
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.incomeForm),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Nova Entrada', style: TextStyle(fontSize: 16)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary),
                  onPressed: () => _openPayDebtPicker(context, debtsCtrl),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Pagar Dívida', style: TextStyle(fontSize: 16)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Central de Alertas Automáticos
          Obx(() {
            final alerts = <Widget>[];
            if (controller.currentCashBalanceCents < 0) {
              alerts.add(
                const _AlertBanner(
                  icon: Icons.warning_amber_rounded,
                  bg: AppColors.dangerBg,
                  fg: AppColors.danger,
                  text: 'Caixa negativo! As saídas superaram o dinheiro disponível.',
                ),
              );
            }
            if (controller.overdueDebtsCount > 0) {
              alerts.add(
                _AlertBanner(
                  icon: Icons.error_outline_rounded,
                  bg: AppColors.dangerBg,
                  fg: AppColors.danger,
                  text:
                      'Você tem ${controller.overdueDebtsCount} dívida(s) atrasada(s).',
                ),
              );
            }
            if (controller.dueSoonDebtsCount > 0) {
              alerts.add(
                _AlertBanner(
                  icon: Icons.schedule_rounded,
                  bg: AppColors.warningBg,
                  fg: AppColors.warning,
                  text:
                      '${controller.dueSoonDebtsCount} dívida(s) vencendo nos próximos 3 dias.',
                ),
              );
            }
            if (controller.currentWeekBalanceCents < 0) {
              alerts.add(
                _AlertBanner(
                  icon: Icons.trending_down_rounded,
                  bg: AppColors.warningBg,
                  fg: AppColors.warning,
                  text:
                      'Nesta semana as saídas passaram as entradas em ${CurrencyFormatter.formatCents(controller.currentWeekBalanceCents.abs())}.',
                ),
              );
            }
            if (alerts.isEmpty) {
              alerts.add(
                const _AlertBanner(
                  icon: Icons.check_circle_outline_rounded,
                  bg: AppColors.positiveBg,
                  fg: AppColors.positive,
                  text: 'Tudo em dia! Nenhum pagamento atrasado e caixa positivo.',
                ),
              );
            }
            return Column(children: alerts);
          }),
          const SizedBox(height: 16),
          const Text(
            'Resumo do Período',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 46,
            child: Obx(() {
              final active = controller.dashboardPeriod.value;
              const items = [
                (DashboardPeriod.estaSemana, 'Esta semana'),
                (DashboardPeriod.esteMes, 'Este mês'),
                (DashboardPeriod.ultimos3Meses, 'Últimos 3 meses'),
                (DashboardPeriod.todoPeriodo, 'Todo o período'),
              ];

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final (p, label) = items[index];
                  final selected = active == p;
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
                    onSelected: (_) => controller.dashboardPeriod.value = p,
                  );
                },
              );
            }),
          ),
          const SizedBox(height: 14),
          Obx(
            () => Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _KpiCard(
                        label: 'Recebido no período',
                        value: CurrencyFormatter.formatCents(controller.periodIncomesCents),
                        color: AppColors.positive,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _KpiCard(
                        label: 'Pago em dívidas',
                        value: CurrencyFormatter.formatCents(controller.periodPaymentsCents),
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _KpiCard(
                        label: 'Ainda falta pagar',
                        value: CurrencyFormatter.formatCents(controller.openDebtsRemainingCents),
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _KpiCard(
                        label: 'Dívidas quitadas',
                        value: '${controller.paidOffDebtsCount}',
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Entradas das Últimas 6 Semanas',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final weeks = controller.last6WeeksIncomes;
            final maxVal = weeks.fold<int>(
              10000,
              (prev, e) => e.cents > prev ? e.cents : prev,
            );
            return Container(
              height: 220,
              padding: const EdgeInsets.fromLTRB(14, 20, 14, 10),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: BarChart(
                BarChartData(
                  maxY: (maxVal / 100.0) * 1.2,
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (val, _) {
                          final idx = val.toInt();
                          if (idx < 0 || idx >= weeks.length) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              weeks[idx].label,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var i = 0; i < weeks.length; i++)
                      BarChartGroupData(
                        x: i,
                        barRods: [
                          BarChartRodData(
                            toY: weeks[i].cents / 100.0,
                            width: 22,
                            borderRadius: BorderRadius.circular(6),
                            color: i == weeks.length - 1
                                ? AppColors.secondary
                                : AppColors.primary,
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _openPayDebtPicker(BuildContext context, DebtsController debtsCtrl) {
    final openDebts = debtsCtrl.debts.where((d) => d.remainingCents > 0).toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Para quem você vai pagar?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            if (openDebts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'Você não tem dívidas em aberto no momento.',
                  style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: openDebts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final d = openDebts[index];
                    return ListTile(
                      tileColor: AppColors.background,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      title: Text(
                        d.creditorName,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      subtitle: Text(
                        'Falta ${CurrencyFormatter.formatCents(d.remainingCents)}',
                        style: const TextStyle(fontSize: 15),
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.pop(ctx);
                        Get.toNamed(AppRoutes.debtDetail, arguments: d.id);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _AlertBanner extends StatelessWidget {
  const _AlertBanner({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.text,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: fg, size: 24),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: fg,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
