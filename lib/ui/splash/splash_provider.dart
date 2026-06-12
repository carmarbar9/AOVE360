import 'dart:async';

import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/data/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum SplashDestination { login, home, resetPassword }

class SplashProvider extends ChangeNotifier {
  static const Duration _authCallbackTimeout = Duration(seconds: 5);
  static const Duration _expiredVerificationLinkWaitTimeout = Duration(
    milliseconds: 900,
  );
  static const Duration _expiredVerificationLinkPollInterval = Duration(
    milliseconds: 75,
  );

  SplashProvider({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool _isLoading = true;
  bool _isInitializing = false;
  bool _isDisposed = false;
  SplashDestination? _destination;

  bool get isLoading => _isLoading;
  SplashDestination? get destination => _destination;

  Future<void> initialize({
    required SessionProvider sessionProvider,
    required bool waitForAuthCallback,
  }) async {
    if (_isInitializing || _destination != null) return;

    _isInitializing = true;
    _isLoading = true;
    _notifyIfAlive();

    try {
      final session = await _getInitialSession(
        waitForAuthCallback: waitForAuthCallback,
      );

      final didOpenExpiredVerificationLink =
          await _didOpenExpiredVerificationLink(
            session: session,
            waitForAuthCallback: waitForAuthCallback,
          );
      if (didOpenExpiredVerificationLink) {
        _destination = SplashDestination.login;
        return;
      }

      if (waitForAuthCallback && session != null) {
        await _repository.clearExpiredVerificationLink();
      }

      final didCancelStalePasswordRecovery =
          await _cancelStalePasswordRecoveryIfNeeded(
            session: session,
            waitForAuthCallback: waitForAuthCallback,
          );
      if (didCancelStalePasswordRecovery) {
        _destination = SplashDestination.login;
        return;
      }

      final mustGoToResetPassword = await _mustRedirectToResetPassword(
        session,
        waitForAuthCallback: waitForAuthCallback,
      );
      if (mustGoToResetPassword) {
        await _repository.clearOAuthLoginInProgress();
        _destination = SplashDestination.resetPassword;
        return;
      }

      final mustGoToLogin = await _mustRedirectToLogin(session);
      if (mustGoToLogin) {
        await _repository.clearOAuthLoginInProgress();
        _destination = SplashDestination.login;
        return;
      }

      final canAccessHome = await sessionProvider.initSession();
      await _repository.clearOAuthLoginInProgress();

      _destination = canAccessHome
          ? SplashDestination.home
          : SplashDestination.login;
    } catch (_) {
      await _repository.clearOAuthLoginInProgress();
      _destination = SplashDestination.login;
    } finally {
      _isInitializing = false;
      _isLoading = false;
      _notifyIfAlive();
    }
  }

  Future<Session?> _getInitialSession({
    required bool waitForAuthCallback,
  }) async {
    final currentSession = _repository.getSession();
    final isOAuthLoginInProgress = await _repository.isOAuthLoginInProgress();
    final isPasswordRecoveryInProgress = await _repository
        .isPasswordRecoveryInProgress();
    final isPendingVerification = await _repository.isPendingVerification();

    if (currentSession != null ||
        (!waitForAuthCallback &&
            !isOAuthLoginInProgress &&
            !isPasswordRecoveryInProgress &&
            !isPendingVerification)) {
      return currentSession;
    }

    return _waitForAuthCallbackSession();
  }

  Future<Session?> _waitForAuthCallbackSession() async {
    try {
      final authState = await _repository.authStateChanges
          .firstWhere((authState) => authState.session != null)
          .timeout(
            _authCallbackTimeout,
            onTimeout: () => AuthState(
              AuthChangeEvent.initialSession,
              _repository.getSession(),
            ),
          );

      if (authState.event == AuthChangeEvent.passwordRecovery) {
        await _repository.markPasswordRecoveryInProgress();
      }

      return authState.session;
    } catch (_) {
      return _repository.getSession();
    }
  }

  Future<bool> _mustRedirectToLogin(Session? session) async {
    final isPendingVerification = await _repository.isPendingVerification();
    return isPendingVerification && session == null;
  }

  Future<bool> _didOpenExpiredVerificationLink({
    required Session? session,
    required bool waitForAuthCallback,
  }) async {
    if (!waitForAuthCallback || session != null) return false;

    final timeoutAt = DateTime.now().add(_expiredVerificationLinkWaitTimeout);
    while (DateTime.now().isBefore(timeoutAt)) {
      if (await _repository.hasExpiredVerificationLink()) return true;

      await Future<void>.delayed(_expiredVerificationLinkPollInterval);
    }

    return _repository.hasExpiredVerificationLink();
  }

  Future<bool> _mustRedirectToResetPassword(
    Session? session, {
    required bool waitForAuthCallback,
  }) async {
    final isPasswordRecovery = await _repository.isPasswordRecoveryInProgress();
    return isPasswordRecovery && session != null;
  }

  Future<bool> _cancelStalePasswordRecoveryIfNeeded({
    required Session? session,
    required bool waitForAuthCallback,
  }) async {
    if (waitForAuthCallback) return false;

    final isPasswordRecovery = await _repository.isPasswordRecoveryInProgress();
    final wasPasswordRecoveryScreenOpen = await _repository
        .wasPasswordRecoveryScreenOpen();
    if (!isPasswordRecovery && !wasPasswordRecoveryScreenOpen) return false;
    if (session != null && !wasPasswordRecoveryScreenOpen) return false;

    await _repository.clearPasswordRecoveryInProgress();
    await _repository.signOut();
    await _repository.clearOAuthLoginInProgress();
    return true;
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
