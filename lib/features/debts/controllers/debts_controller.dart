import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/services/connectivity_service.dart';
import '../data/debts_repository.dart';
import '../models/debt_model.dart';

enum DebtFilter { todas, naoQuitadas, atrasadas, quitadas }

class DebtsController extends GetxController {
  DebtsController(this._repository, this._connectivity);

  final DebtsRepository _repository;
  final ConnectivityService _connectivity;

  final RxList<DebtModel> debts = <DebtModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final Rx<DebtFilter> activeFilter = DebtFilter.todas.obs;
  final RxString searchQuery = ''.obs;
  final searchTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadDebts();
  }

  int get totalRemainingCents =>
      debts.fold(0, (sum, d) => sum + d.remainingCents);

  int get totalWeeklyPlanCents => debts
      .where((d) => d.remainingCents > 0)
      .fold(0, (sum, d) => sum + (d.weeklyPlanCents ?? 0));

  int countByFilter(DebtFilter filter) {
    switch (filter) {
      case DebtFilter.todas:
        return debts.length;
      case DebtFilter.naoQuitadas:
        return debts.where((d) => d.remainingCents > 0).length;
      case DebtFilter.atrasadas:
        return debts
            .where((d) => d.dueAlertStatus == DueAlertStatus.atrasado)
            .length;
      case DebtFilter.quitadas:
        return debts.where((d) => d.remainingCents == 0).length;
    }
  }

  List<DebtModel> get filteredDebts {
    final query = searchQuery.value.trim().toLowerCase();
    return debts.where((d) {
      final matchesFilter = switch (activeFilter.value) {
        DebtFilter.todas => true,
        DebtFilter.naoQuitadas => d.remainingCents > 0,
        DebtFilter.atrasadas => d.dueAlertStatus == DueAlertStatus.atrasado,
        DebtFilter.quitadas => d.remainingCents == 0,
      };
      if (!matchesFilter) return false;
      if (query.isEmpty) return true;
      return d.creditorName.toLowerCase().contains(query) ||
          d.description.toLowerCase().contains(query);
    }).toList();
  }

  DebtModel? findById(String id) {
    return debts.firstWhereOrNull((d) => d.id == id);
  }

  void clearSearch() {
    searchTextController.clear();
    searchQuery.value = '';
  }

  Future<void> loadDebts() async {
    if (!_connectivity.isOnline.value) return;
    try {
      isLoading.value = true;
      debts.value = await _repository.fetchDebtsWithPayments();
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

  Future<bool> createDebt({
    required String creditorName,
    required String description,
    required DateTime debtDate,
    required int originalAmountCents,
    int? weeklyPlanCents,
    int? agreedWeekday,
    DateTime? nextDueDate,
  }) async {
    if (isSubmitting.value) return false;
    if (!_connectivity.isOnline.value) {
      Get.snackbar(
        'Sem internet',
        'Conecte-se à internet para cadastrar a dívida.',
        backgroundColor: AppColors.warningBg,
        colorText: AppColors.warning,
      );
      return false;
    }

    try {
      isSubmitting.value = true;
      await _repository.createDebt(
        creditorName: creditorName,
        description: description,
        debtDate: debtDate,
        originalAmountCents: originalAmountCents,
        weeklyPlanCents: weeklyPlanCents,
        agreedWeekday: agreedWeekday,
        nextDueDate: nextDueDate,
      );
      await loadDebts();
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
      isSubmitting.value = false;
    }
  }

  Future<bool> registerPayment({
    required String debtId,
    required DateTime paymentDate,
    required int amountCents,
    required String paymentMethod,
    String? notes,
    bool advanceDueDate = false,
  }) async {
    if (isSubmitting.value) return false;
    if (!_connectivity.isOnline.value) {
      Get.snackbar(
        'Sem internet',
        'Conecte-se à internet para registrar o pagamento.',
        backgroundColor: AppColors.warningBg,
        colorText: AppColors.warning,
      );
      return false;
    }

    try {
      isSubmitting.value = true;
      await _repository.registerPayment(
        debtId: debtId,
        paymentDate: paymentDate,
        amountCents: amountCents,
        paymentMethod: paymentMethod,
        notes: notes,
        advanceDueDate: advanceDueDate,
      );
      await loadDebts();
      return true;
    } catch (e) {
      Get.snackbar(
        'Erro ao registrar',
        ErrorMapper.toUserMessage(e),
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<bool> reversePayment({
    required String paymentId,
    String? notes,
  }) async {
    if (isSubmitting.value) return false;
    if (!_connectivity.isOnline.value) return false;

    try {
      isSubmitting.value = true;
      await _repository.reversePayment(paymentId: paymentId, notes: notes);
      await loadDebts();
      return true;
    } catch (e) {
      Get.snackbar(
        'Erro ao estornar',
        ErrorMapper.toUserMessage(e),
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
