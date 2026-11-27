import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../data/incomes_repository.dart';
import '../models/income_model.dart';
import '../models/service_item_model.dart';

enum IncomePeriodFilter { estaSemana, esteMes, todas }

class IncomesController extends GetxController {
  IncomesController(this._repository, this._connectivity);

  final IncomesRepository _repository;
  final ConnectivityService _connectivity;

  final RxList<IncomeModel> incomes = <IncomeModel>[].obs;
  final RxList<ServiceItemModel> services = <ServiceItemModel>[].obs;

  final RxBool isLoading = false.obs;
  final RxBool isSubmitting = false.obs;
  final Rx<IncomePeriodFilter> activePeriod = IncomePeriodFilter.esteMes.obs;
  final RxString searchQuery = ''.obs;
  final searchTextController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  List<ServiceItemModel> get activeServices =>
      services.where((s) => s.isActive).toList();

  Set<String> get reversedIds => incomes
      .where((i) => i.reversedEntryId != null)
      .map((i) => i.reversedEntryId!)
      .toSet();

  List<IncomeModel> get filteredIncomes {
    final today = DateFormatter.todayOnly();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
    final startOfMonth = DateTime(today.year, today.month, 1);
    final query = searchQuery.value.trim().toLowerCase();

    return incomes.where((item) {
      final matchesPeriod = switch (activePeriod.value) {
        IncomePeriodFilter.estaSemana => !item.receivedAt.isBefore(startOfWeek),
        IncomePeriodFilter.esteMes => !item.receivedAt.isBefore(startOfMonth),
        IncomePeriodFilter.todas => true,
      };
      if (!matchesPeriod) return false;
      if (query.isEmpty) return true;

      final client = (item.clientName ?? '').toLowerCase();
      final service = item.serviceNameSnapshot.toLowerCase();
      final desc = (item.description ?? '').toLowerCase();
      return client.contains(query) ||
          service.contains(query) ||
          desc.contains(query);
    }).toList();
  }

  /// Total líquido no filtro atual (entradas - estornos)
  int get filteredNetTotalCents {
    var total = 0;
    for (final i in filteredIncomes) {
      total += i.isReversal ? -i.amountCents : i.amountCents;
    }
    return total;
  }

  int get filteredValidCount =>
      filteredIncomes.where((i) => !i.isReversal && !reversedIds.contains(i.id)).length;

  void clearSearch() {
    searchTextController.clear();
    searchQuery.value = '';
  }

  Future<void> loadAll() async {
    if (!_connectivity.isOnline.value) return;
    try {
      isLoading.value = true;
      final results = await Future.wait([
        _repository.fetchIncomes(),
        _repository.fetchServices(),
      ]);
      incomes.value = results[0] as List<IncomeModel>;
      services.value = results[1] as List<ServiceItemModel>;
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

  Future<bool> createIncome({
    required ServiceItemModel service,
    required int amountCents,
    required String paymentMethod,
    required DateTime receivedAt,
    String? clientName,
    String? description,
  }) async {
    if (isSubmitting.value) return false;
    if (!_connectivity.isOnline.value) {
      Get.snackbar(
        'Sem internet',
        'Conecte-se à internet para salvar a entrada.',
        backgroundColor: AppColors.warningBg,
        colorText: AppColors.warning,
      );
      return false;
    }

    try {
      isSubmitting.value = true;
      await _repository.createIncome(
        service: service,
        amountCents: amountCents,
        paymentMethod: paymentMethod,
        receivedAt: receivedAt,
        clientName: clientName,
        description: description,
      );
      await loadAll();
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

  Future<bool> reverseIncome(String incomeId) async {
    if (isSubmitting.value || !_connectivity.isOnline.value) return false;
    try {
      isSubmitting.value = true;
      await _repository.reverseIncome(incomeId: incomeId);
      await loadAll();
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

  Future<bool> addService(String name) async {
    if (isSubmitting.value || !_connectivity.isOnline.value) return false;
    try {
      isSubmitting.value = true;
      await _repository.createService(name, services.length + 1);
      services.value = await _repository.fetchServices();
      return true;
    } catch (e) {
      Get.snackbar(
        'Atenção',
        'Não foi possível adicionar. Verifique se já existe um serviço com esse nome.',
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
      );
      return false;
    } finally {
      isSubmitting.value = false;
    }
  }

  Future<void> toggleService(ServiceItemModel service, bool active) async {
    if (!_connectivity.isOnline.value) return;
    try {
      await _repository.toggleServiceActive(service.id, active);
      services.value = await _repository.fetchServices();
    } catch (e) {
      Get.snackbar(
        'Erro',
        ErrorMapper.toUserMessage(e),
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
      );
    }
  }

  @override
  void onClose() {
    searchTextController.dispose();
    super.onClose();
  }
}
