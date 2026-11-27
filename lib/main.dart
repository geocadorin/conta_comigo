import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'app.dart';
import 'core/services/connectivity_service.dart';
import 'core/services/supabase_service.dart';
import 'features/auth/controllers/auth_controller.dart';
import 'features/auth/data/auth_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');

  final supabaseService = await Get.putAsync(() => SupabaseService().init(), permanent: true);
  final connectivityService = await Get.putAsync(() => ConnectivityService().init(), permanent: true);

  Get.put(
    AuthController(AuthRepository(supabaseService), connectivityService),
    permanent: true,
  );

  runApp(const ContaComigoApp());
}
