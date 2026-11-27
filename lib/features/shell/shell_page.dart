import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/offline_status_banner.dart';
import '../auth/controllers/auth_controller.dart';
import '../debts/presentation/pages/debts_page.dart';
import '../incomes/presentation/pages/incomes_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _currentIndex = 1; // Inicia em Dívidas neste Bloco 2 para facilitar seu teste

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const _PlaceholderTab(title: 'Início (Painel) — Bloco 4'),
      const IncomesPage(),
      const DebtsPage(),
      const _PlaceholderTab(title: 'Meu Caixa e Mais — Bloco 4'),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Conta Comigo',
          style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Get.find<AuthController>().signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sair'),
          ),
        ],
      ),
      body: Column(
        children: [
          const OfflineStatusBanner(),
          Expanded(child: IndexedStack(index: _currentIndex, children: pages)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.primarySoft,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.primary),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings_rounded, color: AppColors.primary),
            label: 'Entradas',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded, color: AppColors.primary),
            label: 'Dívidas',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet_rounded, color: AppColors.primary),
            label: 'Caixa',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    );
  }
}
