import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_colors.dart';
import '../../controllers/incomes_controller.dart';

class ServicesManagePage extends StatefulWidget {
  const ServicesManagePage({super.key});

  @override
  State<ServicesManagePage> createState() => _ServicesManagePageState();
}

class _ServicesManagePageState extends State<ServicesManagePage> {
  final _nameCtrl = TextEditingController();
  IncomesController get _controller => Get.find<IncomesController>();

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final ok = await _controller.addService(name);
    if (ok) {
      _nameCtrl.clear();
      Get.snackbar(
        'Serviço adicionado',
        '"$name" já está disponível para novas entradas.',
        backgroundColor: AppColors.positiveBg,
        colorText: AppColors.positive,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Meus Serviços')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Adicione novos serviços ou oculte os que você não usa. Entradas antigas nunca são apagadas.',
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  style: const TextStyle(fontSize: 17),
                  decoration: const InputDecoration(
                    labelText: 'Novo serviço',
                    hintText: 'Ex.: Hidratação dos pés',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 58,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(110, 58),
                  ),
                  onPressed: _add,
                  child: const Text('Adicionar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Obx(
            () => Column(
              children: _controller.services.map((s) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: SwitchListTile(
                    title: Text(
                      s.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: s.isActive
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                    subtitle: Text(
                      s.isActive ? 'Visível para novos lançamentos' : 'Oculto',
                      style: const TextStyle(fontSize: 14),
                    ),
                    value: s.isActive,
                    activeColor: AppColors.primary,
                    onChanged: (v) => _controller.toggleService(s, v),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
