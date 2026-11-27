import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_colors.dart';
import '../services/connectivity_service.dart';

class OfflineStatusBanner extends StatelessWidget {
  const OfflineStatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final connectivity = Get.find<ConnectivityService>();
    return Obx(() {
      if (connectivity.isOnline.value) return const SizedBox.shrink();
      return Container(
        width: double.infinity,
        color: AppColors.warningBg,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: const SafeArea(
          bottom: false,
          child: Row(
            children: [
              Icon(Icons.wifi_off_rounded, color: AppColors.warning, size: 22),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Sem internet. Conecte-se para salvar ou atualizar seus dados.',
                  style: TextStyle(
                    color: AppColors.warning,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
