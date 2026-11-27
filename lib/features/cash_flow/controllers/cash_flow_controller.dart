import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../debts/controllers/debts_controller.dart';
import '../../debts/models/debt_model.dart';
import '../../incomes/controllers/incomes_controller.dart';
import '../data/cash_flow_repository.dart';
import '../models/cash_movement_model.dart';

enum DashboardPeriod { estaSemana, esteMes, ultimos3Meses, todoPeriodo }

enum StatementFilter { tudo, entradas, pagamentos }

class CashFlowController extends GetxController {
  CashFlowController(
    this._repository,
    this._connectivity,
    this._incomesController,
    this._debtsController,
  );

  final CashFlowRepository _repository;
  final ConnectivityService _connectivity;
  final IncomesController _incomesController;
  final DebtsController _debtsController;

  final RxInt initialBalanceCents = 0.obs;
  final RxBool initialSetupDone = true.obs;
  final RxBool isLoading = false.obs;
  final RxBool isSaving = false.obs;

  // Filtros do Painel (Início)
  final Rx<DashboardPeriod> dashboardPeriod = DashboardPeriod.esteMes.obs;

  // Filtros do Extrato (Meu Caixa)
  final Rx<StatementFilter> statementFilter = StatementFilter.tudo.obs;
  final RxString statementSearch = ''.obs;
  final RxnString selectedCreditor = RxnString();
  final searchTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  Future<void> loadSettings() async {
    if (!_connectivity.isOnline.value) return;
    try {
      isLoading.value = true;
      final res = await _repository.fetchSettings();
      initialBalanceCents.value = res.initialBalanceCents;
      initialSetupDone.value = res.initialSetupDone;
    } catch (e) {
      Get.snackbar(
        'Atenção',
        ErrorMapper.toUserMessage(e),
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([
      loadSettings(),
      _incomesController.loadAll(),
      _debtsController.loadDebts(),
    ]);
  }

  Future<bool> saveInitialBalance(int cents) async {
    if (isSaving.value || !_connectivity.isOnline.value) return false;
    try {
      isSaving.value = true;
      await _repository.updateInitialBalance(cents);
      initialBalanceCents.value = cents;
      initialSetupDone.value = true;
      return true;
    } catch (e) {
      Get.snackbar(
        'Erro ao salvar',
        ErrorMapper.toUserMessage(e),
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
      );
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ---- Cálculos Contábeis (Regime de Caixa Estrito em Centavos) ----

  int get totalNetIncomesCents {
    var total = 0;
    for (final i in _incomesController.incomes) {
      total += i.isReversal ? -i.amountCents : i.amountCents;
    }
    return total;
  }

  int get totalNetDebtPaymentsCents {
    var total = 0;
    for (final d in _debtsController.debts) {
      total += d.netPaidCents;
    }
    return total;
  }

  /// "Quanto posso gastar hoje?" = Saldo Inicial + Entradas Líquidas - Pagamentos Líquidos
  int get currentCashBalanceCents =>
      initialBalanceCents.value + totalNetIncomesCents - totalNetDebtPaymentsCents;

  (DateTime start, DateTime end) _periodBounds(DashboardPeriod period) {
    final today = DateFormatter.todayOnly();
    return switch (period) {
      DashboardPeriod.estaSemana => (
          today.subtract(Duration(days: today.weekday - 1)),
          today.subtract(Duration(days: today.weekday - 1)).add(const Duration(days: 6)),
        ),
      DashboardPeriod.esteMes => (
          DateTime(today.year, today.month, 1),
          DateTime(today.year, today.month + 1, 0),
        ),
      DashboardPeriod.ultimos3Meses => (
          DateTime(today.year, today.month - 3, today.day),
          today,
        ),
      DashboardPeriod.todoPeriodo => (
          DateTime(2000, 1, 1),
          DateTime(2099, 12, 31),
        ),
    };
  }

  bool _inRange(DateTime date, DateTime start, DateTime end) {
    return !date.isBefore(start) && !date.isAfter(end);
  }

  int get periodIncomesCents {
    final (start, end) = _periodBounds(dashboardPeriod.value);
    var total = 0;
    for (final i in _incomesController.incomes) {
      if (_inRange(i.receivedAt, start, end)) {
        total += i.isReversal ? -i.amountCents : i.amountCents;
      }
    }
    return total;
  }

  int get periodPaymentsCents {
    final (start, end) = _periodBounds(dashboardPeriod.value);
    var total = 0;
    for (final d in _debtsController.debts) {
      for (final p in d.payments) {
        if (_inRange(p.paymentDate, start, end)) {
          total += p.isReversal ? -p.amountCents : p.amountCents;
        }
      }
    }
    return total;
  }

  int get currentWeekBalanceCents {
    final (start, end) = _periodBounds(DashboardPeriod.estaSemana);
    var inc = 0;
    for (final i in _incomesController.incomes) {
      if (_inRange(i.receivedAt, start, end)) {
        inc += i.isReversal ? -i.amountCents : i.amountCents;
      }
    }
    var pay = 0;
    for (final d in _debtsController.debts) {
      for (final p in d.payments) {
        if (_inRange(p.paymentDate, start, end)) {
          pay += p.isReversal ? -p.amountCents : p.amountCents;
        }
      }
    }
    return inc - pay;
  }

  int get overdueDebtsCount => _debtsController.debts
      .where((d) => d.dueAlertStatus == DueAlertStatus.atrasado)
      .length;

  int get dueSoonDebtsCount => _debtsController.debts
      .where((d) => d.dueAlertStatus == DueAlertStatus.venceEmBreve)
      .length;

  int get paidOffDebtsCount =>
      _debtsController.debts.where((d) => d.remainingCents == 0).length;

  int get openDebtsRemainingCents => _debtsController.totalRemainingCents;

  /// Dados das últimas 6 semanas para o gráfico de Entradas por Semana
  List<({String label, int cents})> get last6WeeksIncomes {
    final today = DateFormatter.todayOnly();
    final currentWeekStart = today.subtract(Duration(days: today.weekday - 1));
    final result = <({String label, int cents})>[];

    for (var w = 5; w >= 0; w--) {
      final start = currentWeekStart.subtract(Duration(days: w * 7));
      final end = start.add(const Duration(days: 6));
      var sum = 0;
      for (final i in _incomesController.incomes) {
        if (_inRange(i.receivedAt, start, end)) {
          sum += i.isReversal ? -i.amountCents : i.amountCents;
        }
      }
      final label = '${start.day.toString().padLeft(2, '0')}/${start.month.toString().padLeft(2, '0')}';
      result.add((label: label, cents: sum < 0 ? 0 : sum));
    }
    return result;
  }

  // ---- Extrato Cronológico Unificado ----

  List<String> get availableCreditors {
    final names = _debtsController.debts.map((d) => d.creditorName).toSet().toList()
      ..sort();
    return names;
  }

  List<CashMovementModel> get chronologicalMovements {
    final raw = <CashMovementModel>[];

    for (final i in _incomesController.incomes) {
      raw.add(
        CashMovementModel(
          id: i.id,
          date: i.receivedAt,
          createdAt: i.createdAt,
          title: i.isReversal
              ? 'Estorno: ${i.serviceNameSnapshot}'
              : i.serviceNameSnapshot,
          subtitle: [
            if (i.clientName != null && i.clientName!.isNotEmpty) i.clientName!,
            i.paymentMethodLabel,
          ].join(' • '),
          type: CashMovementType.income,
          signedAmountCents: i.isReversal ? -i.amountCents : i.amountCents,
          isReversal: i.isReversal,
        ),
      );
    }

    for (final d in _debtsController.debts) {
      for (final p in d.payments) {
        raw.add(
          CashMovementModel(
            id: p.id,
            date: p.paymentDate,
            createdAt: p.createdAt,
            title: p.isReversal
                ? 'Estorno: ${d.creditorName}'
                : 'Pagamento: ${d.creditorName}',
            subtitle: [
              p.paymentMethodLabel,
              if (p.notes != null && p.notes!.isNotEmpty) p.notes!,
            ].join(' • '),
            type: CashMovementType.debtPayment,
            signedAmountCents: p.isReversal ? p.amountCents : -p.amountCents,
            isReversal: p.isReversal,
            creditorName: d.creditorName,
          ),
        );
      }
    }

    // Ordena do mais antigo para o mais novo para calcular saldo acumulado fiel
    raw.sort((a, b) {
      final cmp = a.date.compareTo(b.date);
      return cmp != 0 ? cmp : a.createdAt.compareTo(b.createdAt);
    });

    var running = initialBalanceCents.value;
    final withBalance = <CashMovementModel>[];
    for (final m in raw) {
      running += m.signedAmountCents;
      withBalance.add(m.copyWith(balanceAfterCents: running));
    }

    // Retorna do mais recente para o mais antigo para exibição
    return withBalance.reversed.toList();
  }

  List<CashMovementModel> get filteredMovements {
    final query = statementSearch.value.trim().toLowerCase();
    final creditor = selectedCreditor.value;

    return chronologicalMovements.where((m) {
      final matchesType = switch (statementFilter.value) {
        StatementFilter.tudo => true,
        StatementFilter.entradas => m.type == CashMovementType.income,
        StatementFilter.pagamentos => m.type == CashMovementType.debtPayment,
      };
      if (!matchesType) return false;

      if (creditor != null && m.creditorName != creditor) return false;

      if (query.isEmpty) return true;
      return m.title.toLowerCase().contains(query) ||
          m.subtitle.toLowerCase().contains(query);
    }).toList();
  }

  void clearStatementSearch() {
    searchTextController.clear();
    statementSearch.value = '';
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
