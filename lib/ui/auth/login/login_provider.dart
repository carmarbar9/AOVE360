import 'dart:async';

import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/services/app_deep_link_service.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/data/repositories/auth_repository.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/routes/app_routes.dart';
import 'package:aove360/utils/validators.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginProvider extends ChangeNotifier {
  LoginProvider({AuthRepository? repository})
    : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;
  static const Duration _oauthSessionWaitTimeout = Duration(seconds: 6);
  static const Duration _oauthResumeWaitTimeout = Duration(seconds: 2);
  static const Duration _passwordRecoveryWaitTimeout = Duration(seconds: 2);
  static const Duration _loginRequestTimeout = Duration(seconds: 12);
  static const Duration _expiredVerificationLinkWaitTimeout = Duration(
    milliseconds: 900,
  );
  static const Duration _expiredVerificationLinkPollInterval = Duration(
    milliseconds: 75,
  );

  bool isLoading = false;
  bool isCheckingSession = true;
  String? error;
  bool _isDisposed = false;
  int _sessionCheckVersion = 0;
  SessionProvider? _sessionProvider;
  bool _isInitialized = false;
  bool _isNavigating = false;
  bool _isResolvingOAuthCallback = false;
  bool _hasExpiredVerificationLink = false;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  StreamSubscription<AuthState>? _authSubscription;
  StreamSubscription<Uri>? _deepLinkSubscription;

  void initialize(SessionProvider sessionProvider) {
    if (_isInitialized) return;

    _sessionProvider = sessionProvider;
    _isInitialized = true;

    listenToAuthChanges();
    listenToDeepLinks();
  }

  Future<void> checkInitialSession() async {
    final session = _sessionProvider;
    if (session == null) return;

    await _waitAndConsumeExpiredVerificationLinkMessage();

    final hasPendingPasswordRecovery = await _repository
        .isPasswordRecoveryInProgress();
    if (hasPendingPasswordRecovery && _repository.isLoggedIn()) {
      await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.resetPassword);
      return;
    }

    if (hasPendingPasswordRecovery) {
      final hasRecoverySession = await _waitForPasswordRecoverySession();
      if (hasRecoverySession) {
        await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.resetPassword);
        return;
      }
    }

    await _checkAccessAndNavigateHome(session);
  }

  Future<void> login() async {
    final session = _sessionProvider;
    if (session == null) return;

    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    await _consumeExpiredVerificationLinkMessage();

    ++_sessionCheckVersion;
    isLoading = true;
    error = null;
    _notifyIfAlive();

    final result = await _repository
        .signIn(emailController.text.trim(), passwordController.text.trim())
        .timeout(
          _loginRequestTimeout,
          onTimeout: () => const BaseResultError<User>(
            'No se pudo conectar. Revisa tu conexión',
          ),
        );

    isLoading = false;

    switch (result) {
      case BaseResultSuccess():
        _notifyIfAlive();
        await _checkAccessAndNavigateHome(session);
        return;
      case BaseResultError(:final message):
        error = await _messageForLoginError(message);
        _notifyIfAlive();
        return;
    }
  }

  Future<bool> _consumeExpiredVerificationLinkMessage() async {
    final hasExpiredLink = await _repository.consumeExpiredVerificationLink();
    if (!hasExpiredLink) return false;

    _hasExpiredVerificationLink = true;
    error = AuthRepository.expiredVerificationLinkMessage;
    isLoading = false;
    isCheckingSession = false;
    _notifyIfAlive();
    return true;
  }

  Future<bool> _waitAndConsumeExpiredVerificationLinkMessage() async {
    if (await _consumeExpiredVerificationLinkMessage()) return true;

    final hasPendingVerification = await _repository.isPendingVerification();
    if (!hasPendingVerification) return false;

    final timeoutAt = DateTime.now().add(_expiredVerificationLinkWaitTimeout);
    while (DateTime.now().isBefore(timeoutAt)) {
      await Future<void>.delayed(_expiredVerificationLinkPollInterval);
      if (await _consumeExpiredVerificationLinkMessage()) return true;
    }

    return false;
  }

  Future<String> _messageForLoginError(String message) async {
    if (message == "Debes confirmar tu email antes de iniciar sesión" &&
        _hasExpiredVerificationLink) {
      return AuthRepository.expiredVerificationLinkMessage;
    }

    return message;
  }

  Future<void> loginWithGoogle() async {
    ++_sessionCheckVersion;
    isLoading = true;
    isCheckingSession = true;
    error = null;
    _notifyIfAlive();

    final result = await _repository.signInWithGoogle().timeout(
      _loginRequestTimeout,
      onTimeout: () => const BaseResultError<void>(
        'No se pudo conectar. Revisa tu conexión',
      ),
    );

    switch (result) {
      case BaseResultSuccess():
        break;
      case BaseResultError(:final message):
        isLoading = false;
        isCheckingSession = false;
        error = message;
    }

    _notifyIfAlive();
  }

  Future<void> handleAppResume() async {
    final session = _sessionProvider;
    if (session == null) return;

    await _handlePendingAuthCallbackLink();

    if (_repository.isLoggedIn()) {
      await _clearExpiredVerificationLinkMessage(force: true);
      await _checkAccessAndNavigateHome(session);
      return;
    }

    final hasPendingOAuth = await _repository.isOAuthLoginInProgress();
    if (!hasPendingOAuth) return;

    final checkVersion = ++_sessionCheckVersion;
    _setCheckingSession(true);

    final canAccessHome = await _waitForOAuthAccess(
      session,
      timeout: _oauthResumeWaitTimeout,
    );

    if (canAccessHome) {
      await _goToHome();
      return;
    }

    if (checkVersion == _sessionCheckVersion) {
      await _clearPendingOAuth();
      isLoading = false;
      isCheckingSession = false;
      _notifyIfAlive();
    }
  }

  Future<void> sendPasswordResetEmail() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      const message =
          "Introduce tu email para enviarte el enlace de recuperación";
      error = message;
      _notifyIfAlive();
      AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
      return;
    }

    final emailError = Validator.validateEmail(email);

    if (emailError != null) {
      error = emailError;
      _notifyIfAlive();
      AppNavigator.showSnackBar(emailError, type: AppSnackBarType.error);
      return;
    }

    isLoading = true;
    error = null;
    _notifyIfAlive();

    final result = await _repository.sendPasswordResetEmail(email);

    isLoading = false;

    switch (result) {
      case BaseResultSuccess():
        _notifyIfAlive();
        AppNavigator.showSnackBar(
          "Te hemos enviado un correo para cambiar tu contraseña",
          type: AppSnackBarType.success,
        );
        return;
      case BaseResultError(:final message):
        error = message;
        _notifyIfAlive();
        AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
        return;
    }
  }

  Future<bool> _checkAccessAndNavigateHome(SessionProvider session) async {
    final canAccessHome = await _resolveHomeAccess(session);
    if (canAccessHome) {
      await _goToHome();
      return true;
    }

    _notifyIfAlive();
    return false;
  }

  Future<bool> _resolveHomeAccess(SessionProvider session) async {
    final checkVersion = ++_sessionCheckVersion;
    var canAccessHome = false;

    _setCheckingSession(true);

    try {
      canAccessHome = await _initializeSession(session);
      if (canAccessHome) {
        await _clearPendingOAuth();
        return true;
      }

      final shouldWaitForOAuthSession = await _repository
          .isOAuthLoginInProgress();

      if (!shouldWaitForOAuthSession) {
        return false;
      }

      canAccessHome = await _waitForOAuthAccess(session);
      if (!canAccessHome) {
        await _clearPendingOAuth();
      }

      return canAccessHome;
    } finally {
      if (checkVersion == _sessionCheckVersion && !canAccessHome) {
        isCheckingSession = false;
        _notifyIfAlive();
      }
    }
  }

  Future<bool> _waitForOAuthAccess(
    SessionProvider session, {
    Duration timeout = _oauthSessionWaitTimeout,
  }) async {
    final timeoutAt = DateTime.now().add(timeout);

    while (DateTime.now().isBefore(timeoutAt)) {
      if (_repository.isLoggedIn()) {
        final canAccessHome = await _initializeSession(session);
        if (canAccessHome) {
          await _clearPendingOAuth();
          return true;
        }
      }

      await Future<void>.delayed(const Duration(milliseconds: 250));
    }

    return false;
  }

  Future<bool> _waitForPasswordRecoverySession() async {
    final timeoutAt = DateTime.now().add(_passwordRecoveryWaitTimeout);

    while (DateTime.now().isBefore(timeoutAt)) {
      final isPasswordRecovery = await _repository
          .isPasswordRecoveryInProgress();
      if (isPasswordRecovery && _repository.isLoggedIn()) {
        return true;
      }

      await Future<void>.delayed(const Duration(milliseconds: 150));
    }

    return false;
  }

  void listenToAuthChanges() {
    final session = _sessionProvider;
    if (session == null || _authSubscription != null) return;

    _authSubscription = _repository.authStateChanges.listen((data) async {
      if (data.event == AuthChangeEvent.passwordRecovery) {
        await _repository.markPasswordRecoveryInProgress();
        if (data.session != null) {
          await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.resetPassword);
        }
        return;
      }

      if (data.session == null) return;

      await _clearExpiredVerificationLinkMessage(force: true);

      final checkVersion = ++_sessionCheckVersion;
      _setCheckingSession(true);

      final canAccessHome = await _initializeSession(session);

      if (!canAccessHome && checkVersion == _sessionCheckVersion) {
        isCheckingSession = false;
        _notifyIfAlive();
      }

      if (canAccessHome) {
        await _goToHome();
      }
    });
  }

  void listenToDeepLinks() {
    if (_deepLinkSubscription != null) return;

    _deepLinkSubscription = AppDeepLinkService.instance.links.listen((
      uri,
    ) async {
      await _handleAuthCallbackLink(uri);
    }, onError: (_) {});
  }

  Future<void> _handlePendingAuthCallbackLink() async {
    final link = AppDeepLinkService.instance.takePendingAuthCallbackLink();
    if (link == null) return;

    await _handleAuthCallbackLink(link);
  }

  Future<void> _handleAuthCallbackLink(Uri uri) async {
    if (!_isAuthCallbackLink(uri)) return;

    if (_isExpiredAuthCallbackLink(uri)) {
      return;
    }

    await _clearExpiredVerificationLinkMessage(force: true);
    await _resolveOAuthAccessFromCallback();
  }

  Future<void> _resolveOAuthAccessFromCallback() async {
    if (_isResolvingOAuthCallback) return;

    final session = _sessionProvider;
    if (session == null) return;

    final hasPendingOAuth = await _repository.isOAuthLoginInProgress();
    if (!hasPendingOAuth) return;

    _isResolvingOAuthCallback = true;
    final checkVersion = ++_sessionCheckVersion;
    _setCheckingSession(true);

    try {
      final canAccessHome = await _waitForOAuthAccess(session);
      if (canAccessHome) {
        await _goToHome();
        return;
      }

      if (checkVersion == _sessionCheckVersion && !_isNavigating) {
        await _clearPendingOAuth();
        isLoading = false;
        isCheckingSession = false;
        _notifyIfAlive();
      }
    } finally {
      _isResolvingOAuthCallback = false;
    }
  }

  bool _isAuthCallbackLink(Uri uri) {
    return uri.scheme == 'com.aove360.app' && uri.host == 'login-callback';
  }

  bool _isExpiredAuthCallbackLink(Uri uri) {
    final error = uri.queryParameters['error']?.toLowerCase();
    final code = uri.queryParameters['error_code']?.toLowerCase();
    final description = uri.queryParameters['error_description']?.toLowerCase();

    return code == 'otp_expired' ||
        error == 'access_denied' && (description?.contains('expired') ?? false);
  }

  void disposeListener() {
    _authSubscription?.cancel();
    _authSubscription = null;
    _deepLinkSubscription?.cancel();
    _deepLinkSubscription = null;
  }

  Future<bool> _initializeSession(SessionProvider session) {
    return session.initSession(notifyListenersOnStateChange: false);
  }

  Future<void> _goToHome() async {
    if (_isNavigating) return;

    _isNavigating = true;
    await _clearExpiredVerificationLinkMessage(force: true);
    await _clearPendingOAuth();
    await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.home);
  }

  Future<void> goToRegister() {
    return AppNavigator.pushNamed(AppRoutes.register);
  }

  Future<void> _clearPendingOAuth() {
    return _repository.clearOAuthLoginInProgress();
  }

  Future<void> _clearExpiredVerificationLinkMessage({
    bool force = false,
  }) async {
    if (!force && !_hasExpiredVerificationLink && error == null) return;

    _hasExpiredVerificationLink = false;
    await _repository.clearExpiredVerificationLink();

    if (force || error == AuthRepository.expiredVerificationLinkMessage) {
      error = null;
    }

    _notifyIfAlive();
  }

  void _setCheckingSession(bool value) {
    isCheckingSession = value;
    _notifyIfAlive();
  }

  @override
  void dispose() {
    _isDisposed = true;
    disposeListener();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
