import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/money_input_formatter.dart';
import '../../controllers/debts_controller.dart';

class DebtFormPage extends StatefulWidget {
  const DebtFormPage({super.key});

  @override
  State<DebtFormPage> createState() => _DebtFormPageState();
}

class _DebtFormPageState extends State<DebtFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _creditorCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  final _weeklyCtrl = TextEditingController();

  DateTime _debtDate = DateFormatter.todayOnly();
  DateTime? _nextDueDate;
  int? _agreedWeekday;

  DebtsController get _controller => Get.find<DebtsController>();

  @override
  void dispose() {
    _creditorCtrl.dispose();
    _descCtrl.dispose();
    _amountCtrl.dispose();
    _weeklyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDueDate}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isDueDate ? (_nextDueDate ?? DateTime.now()) : _debtDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null) {
      setState(() {
        if (isDueDate) {
          _nextDueDate = picked;
        } else {
          _debtDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final originalCents = CurrencyFormatter.parseToCents(_amountCtrl.text);
    final weeklyCents = CurrencyFormatter.parseToCents(_weeklyCtrl.text);

    final ok = await _controller.createDebt(
      creditorName: _creditorCtrl.text,
      description: _descCtrl.text,
      debtDate: _debtDate,
      originalAmountCents: originalCents,
      weeklyPlanCents: weeklyCents > 0 ? weeklyCents : null,
      agreedWeekday: _agreedWeekday,
      nextDueDate: _nextDueDate,
    );

    if (ok && mounted) {
      Get.back();
      Get.snackbar(
        'Dívida cadastrada',
        'A conta com ${_creditorCtrl.text.trim()} foi salva.',
        backgroundColor: AppColors.positiveBg,
        colorText: AppColors.positive,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nova Dívida')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _creditorCtrl,
              textCapitalization: TextCapitalization.words,
              style: const TextStyle(fontSize: 18),
              decoration: const InputDecoration(
                labelText: 'Para quem você deve? *',
                hintText: 'Ex.: Maria, Fornecedor de esmaltes',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o nome da pessoa.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descCtrl,
              textCapitalization: TextCapitalization.sentences,
              style: const TextStyle(fontSize: 18),
              decoration: const InputDecoration(
                labelText: 'Motivo / Descrição *',
                hintText: 'Ex.: Esmaltes em gel e insumos',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe o motivo da dívida.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [MoneyInputFormatter()],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              decoration: const InputDecoration(
                labelText: 'Valor total da dívida *',
                hintText: 'R\$ 0,00',
              ),
              validator: (v) {
                if (CurrencyFormatter.parseToCents(v ?? '') <= 0) {
                  return 'Digite um valor maior que zero.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              tileColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border, width: 1.5),
              ),
              title: const Text('Data da dívida', style: TextStyle(fontSize: 15)),
              subtitle: Text(
                DateFormatter.formatBr(_debtDate),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.calendar_today_rounded),
              onTap: () => _pickDate(isDueDate: false),
            ),
            const SizedBox(height: 24),
            const Text(
              'Planejamento semanal (opcional)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Apenas para te ajudar a lembrar. Não desconta do caixa até você pagar.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _weeklyCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [MoneyInputFormatter()],
              style: const TextStyle(fontSize: 18),
              decoration: const InputDecoration(
                labelText: 'Valor combinado por semana',
                hintText: 'R\$ 0,00',
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int?>(
              value: _agreedWeekday,
              decoration: const InputDecoration(labelText: 'Dia combinado'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Não definido')),
                for (var d = 1; d <= 7; d++)
                  DropdownMenuItem(
                    value: d,
                    child: Text(DateFormatter.weekdayLabel(d)),
                  ),
              ],
              onChanged: (v) => setState(() => _agreedWeekday = v),
            ),
            const SizedBox(height: 14),
            ListTile(
              tileColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppColors.border, width: 1.5),
              ),
              title: const Text('Próximo vencimento', style: TextStyle(fontSize: 15)),
              subtitle: Text(
                _nextDueDate != null
                    ? DateFormatter.formatBr(_nextDueDate!)
                    : 'Toque para escolher (opcional)',
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              trailing: const Icon(Icons.event_rounded),
              onTap: () => _pickDate(isDueDate: true),
            ),
            const SizedBox(height: 28),
            Obx(
              () => ElevatedButton(
                onPressed: _controller.isSubmitting.value ? null : _save,
                child: _controller.isSubmitting.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Salvar Dívida'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
