import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/offline_status_banner.dart';
import '../auth/controllers/auth_controller.dart';
import '../cash_flow/presentation/pages/cash_flow_page.dart';
import '../dashboard/presentation/pages/dashboard_page.dart';
import '../debts/presentation/pages/debts_page.dart';
import '../incomes/presentation/pages/incomes_page.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      DashboardPage(),
      IncomesPage(),
      DebtsPage(),
      CashFlowPage(),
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
