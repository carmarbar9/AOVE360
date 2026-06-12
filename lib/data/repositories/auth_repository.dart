import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/services/auth_service.dart';
import 'package:aove360/data/shared_preferences/app_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  static const String expiredVerificationLinkMessage =
      "El enlace de verificación ha caducado. Verifica tu cuenta desde el "
      "último email recibido.";

  AuthRepository({AuthService? authService}) : _authService = authService;

  AuthService? _authService;

  AuthService get _service => _authService ??= AuthService();

  Future<BaseResult<User>> signUp(String email, String password) async {
    await AppPreferences.clearPasswordRecoveryInProgress();

    final normalizedEmail = email.trim();
    final result = await _service.signUp(normalizedEmail, password.trim());

    switch (result) {
      case BaseResultSuccess():
        await AppPreferences.markPendingVerification(normalizedEmail);
        await setVerificationCooldownUntil(
          DateTime.now().add(const Duration(seconds: 60)),
        );
        return result;
      case BaseResultError():
        return result;
    }
  }

  Future<BaseResult<User>> signIn(String email, String password) async {
    await AppPreferences.clearPendingVerification();
    await AppPreferences.clearPasswordRecoveryInProgress();

    return _service.signIn(email.trim(), password.trim());
  }

  Future<BaseResult<void>> signInWithGoogle() async {
    await AppPreferences.clearPendingVerification();
    await AppPreferences.clearPasswordRecoveryInProgress();
    await AppPreferences.markOAuthLoginInProgress();

    final result = await _service.signInWithGoogle();

    switch (result) {
      case BaseResultSuccess():
        return result;
      case BaseResultError():
        await AppPreferences.clearOAuthLoginInProgress();
        return result;
    }
  }

  Future<BaseResult<void>> sendPasswordResetEmail(String email) async {
    await AppPreferences.clearOAuthLoginInProgress();
    await AppPreferences.clearPendingVerification();

    final result = await _service.sendPasswordResetEmail(email);

    switch (result) {
      case BaseResultSuccess():
        await AppPreferences.markPasswordRecoveryInProgress();
        return result;
      case BaseResultError():
        return result;
    }
  }

  Future<BaseResult<void>> resendPendingVerificationEmail() async {
    final email = await AppPreferences.getPendingVerificationEmail();

    if (email == null) {
      return const BaseResultError("No hay email pendiente de verificación");
    }

    await AppPreferences.clearExpiredVerificationLink();
    return _service.resendConfirmationEmail(email);
  }

  Future<BaseResult<void>> updatePassword(String password) {
    return _service.updatePassword(password.trim());
  }

  Future<void> closePasswordRecoverySession() async {
    await AppPreferences.clearPasswordRecoveryInProgress();
    await _service.signOut();
  }

  Future<void> signOut() async {
    await _service.signOut();
  }

  bool isLoggedIn() => _service.isLoggedIn();

  String? getEmail() => _service.getEmail();

  bool isCurrentSessionOAuth() => _service.isCurrentSessionOAuth();

  bool isCurrentSessionEmailPassword() {
    return _service.isCurrentSessionEmailPassword();
  }

  Session? getSession() => _service.getSession();

  Stream<AuthState> get authStateChanges => _service.authStateChanges;

  Future<bool> isOAuthLoginInProgress() {
    return AppPreferences.isOAuthLoginInProgress();
  }

  Future<void> clearOAuthLoginInProgress() {
    return AppPreferences.clearOAuthLoginInProgress();
  }

  Future<bool> isPasswordRecoveryInProgress() {
    return AppPreferences.isPasswordRecoveryInProgress();
  }

  Future<void> markPasswordRecoveryInProgress() {
    return AppPreferences.markPasswordRecoveryInProgress();
  }

  Future<void> markPasswordRecoveryScreenOpen() {
    return AppPreferences.markPasswordRecoveryScreenOpen();
  }

  Future<bool> wasPasswordRecoveryScreenOpen() {
    return AppPreferences.wasPasswordRecoveryScreenOpen();
  }

  Future<void> clearPasswordRecoveryInProgress() {
    return AppPreferences.clearPasswordRecoveryInProgress();
  }

  Future<void> clearPendingVerification() {
    return AppPreferences.clearPendingVerification();
  }

  Future<bool> consumeExpiredVerificationLink() {
    return AppPreferences.consumeExpiredVerificationLink();
  }

  Future<bool> hasExpiredVerificationLink() {
    return AppPreferences.hasExpiredVerificationLink();
  }

  Future<void> clearExpiredVerificationLink() {
    return AppPreferences.clearExpiredVerificationLink();
  }

  Future<bool> consumePendingVerificationForEmail(String? email) {
    return AppPreferences.consumePendingVerificationForEmail(email);
  }

  Future<bool> isPendingVerification() {
    return AppPreferences.isPendingVerification();
  }

  Future<DateTime?> getVerificationCooldownUntil() {
    return AppPreferences.getVerificationCooldownUntil();
  }

  Future<void> setVerificationCooldownUntil(DateTime dateTime) {
    return AppPreferences.setVerificationCooldownUntil(dateTime);
  }

  Future<void> clearVerificationCooldownUntil() {
    return AppPreferences.clearVerificationCooldownUntil();
  }
}
