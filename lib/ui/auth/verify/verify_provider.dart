import 'dart:async';

import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/auth_repository.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:flutter/material.dart';

class VerifyProvider extends ChangeNotifier {
  VerifyProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  static const int _resendCooldownSeconds = 60;

  bool isLoading = false;
  String? error;
  int resendCooldown = 0;
  Timer? _resendCooldownTimer;
  bool _isInitialized = false;
  bool _isDisposed = false;

  bool get canResendEmail => !isLoading && resendCooldown == 0;

  Future<void> initialize() async {
    if (_isInitialized) return;

    _isInitialized = true;
    await _restoreCooldown();
  }

  Future<void> resendEmail() async {
    if (!canResendEmail) {
      error = resendCooldown > 0
          ? "Espera $resendCooldown segundos antes de reenviar el correo"
          : "Espera antes de volver a intentarlo";
      AppNavigator.showSnackBar(
        error!,
        type: AppSnackBarType.error,
      );
      return;
    }

    isLoading = true;
    error = null;
    _notifyIfAlive();

    final result = await _repository.resendPendingVerificationEmail();

    isLoading = false;

    switch (result) {
      case BaseResultSuccess():
        await _startResendCooldown();
        AppNavigator.showSnackBar(
          "Correo reenviado",
          type: AppSnackBarType.success,
        );
        return;
      case BaseResultError(:final message):
        error = message;
        _notifyIfAlive();
        AppNavigator.showSnackBar(
          message,
          type: AppSnackBarType.error,
        );
        return;
    }
  }

  Future<void> _restoreCooldown() async {
    final cooldownUntil = await _repository.getVerificationCooldownUntil();
    if (cooldownUntil == null) {
      resendCooldown = 0;
      _notifyIfAlive();
      return;
    }

    final remainingSeconds =
        cooldownUntil.difference(DateTime.now()).inSeconds;

    if (remainingSeconds <= 0) {
      await _repository.clearVerificationCooldownUntil();
      resendCooldown = 0;
      _notifyIfAlive();
      return;
    }

    _startCooldownTicker(remainingSeconds);
  }

  Future<void> _startResendCooldown() async {
    final cooldownUntil = DateTime.now().add(
      const Duration(seconds: _resendCooldownSeconds),
    );
    await _repository.setVerificationCooldownUntil(cooldownUntil);
    _startCooldownTicker(_resendCooldownSeconds);
  }

  void _startCooldownTicker(int initialSeconds) {
    _resendCooldownTimer?.cancel();
    resendCooldown = initialSeconds;
    _notifyIfAlive();

    _resendCooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (resendCooldown <= 1) {
        resendCooldown = 0;
        timer.cancel();
        unawaited(_repository.clearVerificationCooldownUntil());
      } else {
        resendCooldown--;
      }

      _notifyIfAlive();
    });
  }

  @override
  void dispose() {
    _isDisposed = true;
    _resendCooldownTimer?.cancel();
    super.dispose();
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
