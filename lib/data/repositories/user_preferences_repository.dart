import 'package:aove360/data/dao/user_settings_dao.dart';
import 'package:aove360/data/models/aggregates/user_preferences_model.dart';
import 'package:aove360/data/models/entities/user_settings_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/shared_preferences/app_preferences.dart';

class UserPreferencesLoadResult {
  const UserPreferencesLoadResult({
    required this.preferences,
    this.errorMessage,
  });

  final UserPreferencesModel preferences;
  final String? errorMessage;
}

class UserPreferencesRepository {
  UserPreferencesRepository({UserSettingsDao? userSettingsDao})
      : _userSettingsDao = userSettingsDao;

  UserSettingsDao? _userSettingsDao;

  UserSettingsDao get _settings => _userSettingsDao ??= UserSettingsDao();

  Future<UserPreferencesLoadResult> getCurrentPreferences() async {
    final result = await _settings.getCurrentSettings();

    switch (result) {
      case BaseResultSuccess(data: final settings):
        final preferences = _fromSettings(settings);
        await _saveLocalPreferences(preferences);
        return UserPreferencesLoadResult(preferences: preferences);
      case BaseResultError(:final message):
        return UserPreferencesLoadResult(
          preferences: await getLocalPreferences(),
          errorMessage: message,
        );
    }
  }

  Future<UserPreferencesModel> getLocalPreferences() async {
    final language = await AppPreferences.getLanguage();
    final theme = await AppPreferences.getThemeMode();

    return UserPreferencesModel(
      language: language ?? 'es',
      theme: theme ?? 'light',
    );
  }

  Future<BaseResult<UserPreferencesModel>> updateLanguage(
    String language,
  ) async {
    await AppPreferences.setLanguage(language);

    final result = await _settings.updateCurrentLanguage(language);
    return _mapSettingsResult(result);
  }

  Future<BaseResult<UserPreferencesModel>> updateTheme(String theme) async {
    await AppPreferences.setThemeMode(theme);

    final result = await _settings.updateCurrentTheme(theme);
    return _mapSettingsResult(result);
  }

  Future<void> restoreLanguage(String language) {
    return AppPreferences.setLanguage(language);
  }

  Future<BaseResult<UserPreferencesModel>> _mapSettingsResult(
    BaseResult<UserSettingsModel> result,
  ) async {
    switch (result) {
      case BaseResultSuccess(data: final settings):
        final preferences = _fromSettings(settings);
        await _saveLocalPreferences(preferences);
        return BaseResultSuccess(preferences);
      case BaseResultError(:final message):
        return BaseResultError(message);
    }
  }

  Future<void> _saveLocalPreferences(UserPreferencesModel preferences) async {
    await AppPreferences.setLanguage(preferences.language);
    await AppPreferences.setThemeMode(preferences.theme);
  }

  UserPreferencesModel _fromSettings(UserSettingsModel settings) {
    return UserPreferencesModel(
      language: settings.language,
      theme: settings.theme,
    );
  }
}
