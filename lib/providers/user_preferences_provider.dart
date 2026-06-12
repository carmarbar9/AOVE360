import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/models/aggregates/user_preferences_model.dart';
import 'package:aove360/data/repositories/user_preferences_repository.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:flutter/material.dart';

class UserPreferencesProvider extends ChangeNotifier {
  UserPreferencesProvider({UserPreferencesRepository? repository})
    : _repository = repository ?? UserPreferencesRepository();

  static const Duration _remoteLoadTimeout = Duration(seconds: 10);
  static const Duration _remoteUpdateTimeout = Duration(seconds: 10);

  final UserPreferencesRepository _repository;

  bool isSpanish = true;
  bool isLoading = false;
  bool isUpdatingLanguage = false;
  bool isUpdatingTheme = false;
  String? error;

  bool get isEnglish => !isSpanish;
  bool get hasPendingPreferenceUpdate => isUpdatingLanguage || isUpdatingTheme;

  String? _loadedUserId;
  Future<void>? _languageUpdate;
  Future<void>? _themeUpdate;
  bool _isDisposed = false;

  Future<void> initializeLocal() async {
    final preferences = await _repository.getLocalPreferences();
    isSpanish = preferences.isSpanish;
    _notifyIfAlive();
  }

  bool hasLoadedFor(String? userId) {
    return userId != null && _loadedUserId == userId && !isLoading;
  }

  Future<void> initialize(
    SessionProvider sessionProvider,
    ThemeProvider themeProvider, {
    bool forceRefresh = false,
  }) async {
    final userId = sessionProvider.profile?.id;
    if (userId == null) return;
    if (!forceRefresh && _loadedUserId == userId) return;

    _loadedUserId = userId;
    isLoading = true;
    error = null;
    _notifyIfAlive();

    try {
      final result = await _repository.getCurrentPreferences().timeout(
        _remoteLoadTimeout,
        onTimeout: _localPreferencesLoadFallback,
      );
      isSpanish = result.preferences.isSpanish;
      await themeProvider.setThemeValue(
        result.preferences.theme,
        syncRemote: false,
      );
      error = result.errorMessage;
    } catch (_) {
      final preferences = await _repository.getLocalPreferences();
      isSpanish = preferences.isSpanish;
      await themeProvider.setThemeValue(preferences.theme, syncRemote: false);
      error = 'No se pudo cargar la configuración';
    } finally {
      isLoading = false;
      _notifyIfAlive();
    }
  }

  Future<UserPreferencesLoadResult> _localPreferencesLoadFallback() async {
    return UserPreferencesLoadResult(
      preferences: await _repository.getLocalPreferences(),
      errorMessage: 'No se pudo cargar la configuración',
    );
  }

  Future<void> resetToPublicDefaults(ThemeProvider themeProvider) async {
    await waitForPendingUpdates();
    themeProvider.usePublicTheme();
    _loadedUserId = null;
    isSpanish = true;
    isLoading = false;
    error = null;
    _notifyIfAlive();
  }

  Future<void> toggleLanguage() async {
    if (isUpdatingLanguage) return _languageUpdate ?? Future.value();

    _languageUpdate = _toggleLanguage();
    return _languageUpdate!;
  }

  Future<void> _toggleLanguage() async {
    final previousValue = isSpanish;
    final previousLanguage = isSpanish ? 'es' : 'en';
    final nextLanguage = isSpanish ? 'en' : 'es';

    isUpdatingLanguage = true;
    isSpanish = nextLanguage == 'es';
    error = null;
    _notifyIfAlive();

    try {
      final result = await _repository
          .updateLanguage(nextLanguage)
          .timeout(
            _remoteUpdateTimeout,
            onTimeout: () => const BaseResultError<UserPreferencesModel>(
              'No se pudo guardar la configuración',
            ),
          );

      switch (result) {
        case BaseResultSuccess(data: final preferences):
          isSpanish = preferences.isSpanish;
          _notifyIfAlive();
          return;
        case BaseResultError(:final message):
          isSpanish = previousValue;
          error = message;
          await _repository.restoreLanguage(previousLanguage);
          _notifyIfAlive();
          AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
          return;
      }
    } finally {
      isUpdatingLanguage = false;
      _languageUpdate = null;
      _notifyIfAlive();
    }
  }

  Future<void> toggleTheme(ThemeProvider themeProvider) {
    if (isUpdatingTheme) return _themeUpdate ?? Future.value();

    _themeUpdate = _toggleTheme(themeProvider);
    return _themeUpdate!;
  }

  Future<void> _toggleTheme(ThemeProvider themeProvider) async {
    isUpdatingTheme = true;
    _notifyIfAlive();

    try {
      await themeProvider.toggleTheme();
    } finally {
      isUpdatingTheme = false;
      _themeUpdate = null;
      _notifyIfAlive();
    }
  }

  Future<void> waitForPendingUpdates() async {
    final pendingUpdates = [
      if (_languageUpdate != null) _languageUpdate!,
      if (_themeUpdate != null) _themeUpdate!,
    ];

    if (pendingUpdates.isEmpty) return;
    await Future.wait(pendingUpdates);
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
