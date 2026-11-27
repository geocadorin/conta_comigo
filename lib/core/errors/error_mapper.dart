import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorMapper {
  ErrorMapper._();

  static String toUserMessage(Object error) {
    if (error is SocketException) {
      return 'Sem conexão com a internet. Verifique seu Wi-Fi ou dados móveis.';
    }
    if (error is AuthException) {
      final msg = error.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return 'E-mail ou senha incorretos. Confira e tente novamente.';
      }
      if (msg.contains('network')) {
        return 'Não foi possível conectar. Verifique sua internet.';
      }
      return 'Não foi possível entrar na sua conta. Tente novamente.';
    }
    if (error is PostgrestException) {
      final msg = error.message;
      if (msg.contains('Valor acima do saldo devedor')) {
        return 'O valor digitado é maior do que o que ainda falta pagar.';
      }
      if (msg.contains('já foi estornado')) {
        return 'Este lançamento já foi estornado anteriormente.';
      }
      return 'Não foi possível salvar agora. Tente novamente em instantes.';
    }
    return 'Ocorreu um problema inesperado. Tente novamente.';
  }
}
