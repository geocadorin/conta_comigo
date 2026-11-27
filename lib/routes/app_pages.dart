import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../core/services/connectivity_service.dart';
import '../core/services/supabase_service.dart';
import '../features/auth/controllers/auth_controller.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/debts/controllers/debts_controller.dart';
import '../features/debts/data/debts_repository.dart';
import '../features/debts/presentation/pages/debt_detail_page.dart';
import '../features/debts/presentation/pages/debt_form_page.dart';
import '../features/shell/shell_page.dart';
import 'app_routes.dart';

class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = Get.find<AuthController>();
    if (!auth.isAuthenticated) {
      return const RouteSettings(name: AppRoutes.login);
    }
    return null;
  }
}

class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
    ),
    GetPage(
      name: AppRoutes.shell,
      middlewares: [AuthMiddleware()],
      binding: BindingsBuilder(() {
        Get.lazyPut(
          () => DebtsController(
            DebtsRepository(Get.find<SupabaseService>()),
            Get.find<ConnectivityService>(),
          ),
          fenix: true,
        );
      }),
      page: () => const ShellPage(),
    ),
    GetPage(
      name: AppRoutes.debtForm,
      middlewares: [AuthMiddleware()],
      page: () => const DebtFormPage(),
    ),
    GetPage(
      name: AppRoutes.debtDetail,
      middlewares: [AuthMiddleware()],
      page: () => const DebtDetailPage(),
    ),
  ];
}
