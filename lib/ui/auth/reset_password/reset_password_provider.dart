import 'dart:async';

import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/auth_repository.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ResetPasswordProvider extends ChangeNotifier {
  static const Duration _recoverySessionWaitTimeout = Duration(seconds: 6);

  ResetPasswordProvider({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool isLoading = true;
  bool isSubmitting = false;
  bool hasInvalidRecoveryLink = false;
  String? error;

  bool _isInitialized = false;
  bool _isDisposed = false;
  StreamSubscription<AuthState>? _authSubscription;

  final formKey = GlobalKey<FormState>();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool get canSubmit => !isLoading && !isSubmitting && !hasInvalidRecoveryLink;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _isInitialized = true;
    isLoading = true;
    hasInvalidRecoveryLink = false;
    error = null;
    await _repository.markPasswordRecoveryScreenOpen();

    final hasRecoverySession = await _waitForRecoverySession();

    isLoading = false;
    if (!hasRecoverySession) {
      hasInvalidRecoveryLink = true;
      error = "El enlace de recuperación no es válido o ha caducado";
    }

    _notifyIfAlive();
  }

  Future<void> updatePassword() async {
    if (!canSubmit) return;

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isSubmitting = true;
    error = null;
    _notifyIfAlive();

    if (!_repository.isLoggedIn()) {
      hasInvalidRecoveryLink = true;
      error = "El enlace de recuperación no es válido o ha caducado";
      isSubmitting = false;
      _notifyIfAlive();
      AppNavigator.showSnackBar(error!, type: AppSnackBarType.error);
      return;
    }

    final result = await _repository.updatePassword(
      passwordController.text.trim(),
    );

    switch (result) {
      case BaseResultSuccess():
        await _repository.closePasswordRecoverySession();
        isSubmitting = false;
        _notifyIfAlive();
        AppNavigator.showSnackBar(
          "Contraseña actualizada. Inicia sesión de nuevo",
          type: AppSnackBarType.success,
        );
        await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.login);
        return;
      case BaseResultError(:final message):
        error = message;
        if (message.contains('enlace de recuperación')) {
          hasInvalidRecoveryLink = true;
          await _repository.closePasswordRecoverySession();
        }
        isSubmitting = false;
        _notifyIfAlive();
        AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
        return;
    }
  }

  Future<void> goToLogin() async {
    await _repository.closePasswordRecoverySession();
    await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.login);
  }

  Future<bool> _waitForRecoverySession() async {
    if (_repository.isLoggedIn()) return true;

    final completer = Completer<bool>();

    _authSubscription = _repository.authStateChanges.listen((data) {
      if (data.session != null && !completer.isCompleted) {
        completer.complete(true);
      }
    });

    Timer(_recoverySessionWaitTimeout, () {
      if (!completer.isCompleted) {
        completer.complete(_repository.isLoggedIn());
      }
    });

    final hasRecoverySession = await completer.future;
    await _cancelAuthSubscription();

    return hasRecoverySession;
  }

  Future<void> _cancelAuthSubscription() async {
    await _authSubscription?.cancel();
    _authSubscription = null;
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_cancelAuthSubscription());
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
