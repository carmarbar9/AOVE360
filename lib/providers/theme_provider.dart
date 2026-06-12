import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/models/aggregates/user_preferences_model.dart';
import 'package:aove360/data/repositories/user_preferences_repository.dart';
import 'package:aove360/data/shared_preferences/app_preferences.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:flutter/material.dart';

class ThemeProvider extends ChangeNotifier {
  ThemeProvider({UserPreferencesRepository? preferencesRepository})
    : _preferencesRepository =
          preferencesRepository ?? UserPreferencesRepository();

  static const Duration _remoteUpdateTimeout = Duration(seconds: 10);

  final UserPreferencesRepository _preferencesRepository;

  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  Future<void> loadTheme() async {
    final savedThemeMode = await AppPreferences.getThemeMode();
    final savedMode = _themeModeFromString(savedThemeMode);
    final shouldNotify = _themeMode != savedMode;

    _themeMode = savedMode;

    if (shouldNotify) {
      notifyListeners();
    }
  }

  Future<void> toggleTheme() async {
    final nextThemeMode = isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await setTheme(nextThemeMode);
  }

  Future<void> setThemeValue(String value, {bool syncRemote = true}) {
    return setTheme(_themeModeFromString(value), syncRemote: syncRemote);
  }

  void usePublicTheme() {
    if (_themeMode == ThemeMode.light) return;

    _themeMode = ThemeMode.light;
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode, {bool syncRemote = true}) async {
    final previousMode = _themeMode;
    final previousThemeValue = _themeModeToString(previousMode);
    final themeValue = _themeModeToString(mode);
    final shouldNotify = _themeMode != mode;

    _themeMode = mode;
    if (shouldNotify) {
      notifyListeners();
    }

    if (syncRemote) {
      final result = await _preferencesRepository
          .updateTheme(themeValue)
          .timeout(
            _remoteUpdateTimeout,
            onTimeout: () => const BaseResultError<UserPreferencesModel>(
              'No se pudo guardar la configuración',
            ),
          );

      switch (result) {
        case BaseResultSuccess():
          return;
        case BaseResultError(:final message):
          _themeMode = previousMode;
          await AppPreferences.setThemeMode(previousThemeValue);
          if (shouldNotify) {
            notifyListeners();
          }
          AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
          return;
      }
    } else {
      await AppPreferences.setThemeMode(themeValue);
    }
  }

  ThemeMode _themeModeFromString(String? value) {
    switch (value) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  String _themeModeToString(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
      case ThemeMode.light:
        return 'light';
    }
  }
}
