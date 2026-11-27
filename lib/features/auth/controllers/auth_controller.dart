import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/errors/error_mapper.dart';
import '../../../core/services/connectivity_service.dart';
import '../../../routes/app_routes.dart';
import '../data/auth_repository.dart';

class AuthController extends GetxController {
  AuthController(this._repository, this._connectivity);

  final AuthRepository _repository;
  final ConnectivityService _connectivity;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxString errorMessage = ''.obs;

  StreamSubscription<AuthState>? _authSub;

  bool get isAuthenticated => _repository.currentSession != null;

  @override
  void onInit() {
    super.onInit();
    _authSub = _repository.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedOut &&
          Get.currentRoute != AppRoutes.login) {
        Get.offAllNamed(AppRoutes.login);
      }
    });
  }

  void togglePasswordVisibility() => obscurePassword.toggle();

  Future<void> signIn() async {
    if (isLoading.value) return;
    errorMessage.value = '';

    if (!(formKey.currentState?.validate() ?? false)) return;

    if (!_connectivity.isOnline.value) {
      errorMessage.value =
          'Você está sem internet. Conecte-se para entrar na sua conta.';
      return;
    }

    try {
      isLoading.value = true;
      await _repository.signInWithEmail(
        email: emailController.text,
        password: passwordController.text,
      );
      passwordController.clear();
      Get.offAllNamed(AppRoutes.shell);
    } catch (e) {
      errorMessage.value = ErrorMapper.toUserMessage(e);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      Get.snackbar(
        'Atenção',
        ErrorMapper.toUserMessage(e),
        backgroundColor: AppColors.dangerBg,
        colorText: AppColors.danger,
      );
    }
  }

  @override
  void onClose() {
    _authSub?.cancel();
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
