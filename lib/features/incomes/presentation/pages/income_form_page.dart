import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/money_input_formatter.dart';
import '../../controllers/incomes_controller.dart';
import '../../models/service_item_model.dart';

class IncomeFormPage extends StatefulWidget {
  const IncomeFormPage({super.key});

  @override
  State<IncomeFormPage> createState() => _IncomeFormPageState();
}

class _IncomeFormPageState extends State<IncomeFormPage> {
  final _amountCtrl = TextEditingController();
  final _clientCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  ServiceItemModel? _selectedService;
  String _paymentMethod = 'pix';
  DateTime _receivedAt = DateFormatter.todayOnly();

  IncomesController get _controller => Get.find<IncomesController>();

  @override
  void initState() {
    super.initState();
    final active = _controller.activeServices;
    if (active.isNotEmpty) _selectedService = active.first;
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _clientCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _receivedAt,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null) setState(() => _receivedAt = picked);
  }

  Future<void> _save() async {
    final cents = CurrencyFormatter.parseToCents(_amountCtrl.text);
    if (_selectedService == null) {
      Get.snackbar(
        'Escolha o serviço',
        'Toque no serviço realizado antes de salvar.',
        backgroundColor: AppColors.warningBg,
        colorText: AppColors.warning,
      );
      return;
    }
    if (cents <= 0) {
      Get.snackbar(
        'Informe o valor',
        'Digite um valor maior que zero.',
        backgroundColor: AppColors.warningBg,
        colorText: AppColors.warning,
      );
      return;
    }

    final ok = await _controller.createIncome(
      service: _selectedService!,
      amountCents: cents,
      paymentMethod: _paymentMethod,
      receivedAt: _receivedAt,
      clientName: _clientCtrl.text,
      description: _notesCtrl.text,
    );

    if (ok && mounted) {
      Get.back();
      Get.snackbar(
        'Entrada registrada',
        '${_selectedService!.name} (${CurrencyFormatter.formatCents(cents)}) adicionado ao caixa.',
        backgroundColor: AppColors.positiveBg,
        colorText: AppColors.positive,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Entrada')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            '1. Qual serviço foi feito?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Obx(() {
            final list = _controller.activeServices;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: list.map((s) {
                final selected = _selectedService?.id == s.id;
                return ChoiceChip(
                  label: Text(
                    s.name,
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
                  onSelected: (_) => setState(() => _selectedService = s),
                );
              }).toList(),
            );
          }),
          const SizedBox(height: 22),
          const Text(
            '2. Quanto você recebeu?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [MoneyInputFormatter()],
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            decoration: const InputDecoration(
              hintText: 'R\$ 0,00',
              labelText: 'Valor recebido *',
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            '3. Como a cliente pagou?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              ('pix', 'Pix'),
              ('dinheiro', 'Dinheiro'),
              ('debito', 'Débito'),
              ('credito', 'Crédito'),
              ('outro', 'Outro'),
            ].map((item) {
              final selected = _paymentMethod == item.$1;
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
                backgroundColor: AppColors.surface,
                side: const BorderSide(color: AppColors.border),
                onSelected: (_) => setState(() => _paymentMethod = item.$1),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          ListTile(
            tileColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.border, width: 1.5),
            ),
            title: const Text('Data do recebimento', style: TextStyle(fontSize: 15)),
            subtitle: Text(
              DateFormatter.formatBr(_receivedAt),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            trailing: const Icon(Icons.calendar_today_rounded),
            onTap: _pickDate,
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _clientCtrl,
            textCapitalization: TextCapitalization.words,
            style: const TextStyle(fontSize: 17),
            decoration: const InputDecoration(
              labelText: 'Nome da cliente (opcional)',
              hintText: 'Ex.: Dona Ana',
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _notesCtrl,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 17),
            decoration: const InputDecoration(
              labelText: 'Observação (opcional)',
            ),
          ),
          const SizedBox(height: 28),
          Obx(
            () => ElevatedButton(
              onPressed: _controller.isSubmitting.value ? null : _save,
              child: _controller.isSubmitting.value
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Salvar Entrada'),
            ),
          ),
        ],
      ),
    );
  }
}
