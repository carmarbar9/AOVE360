import 'package:aove360/data/models/entities/user_settings_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserSettingsDao {
  UserSettingsDao({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<BaseResult<UserSettingsModel>> getCurrentSettings() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const BaseResultError("No hay usuario autenticado");
    }

    try {
      final data = await _client
          .from('user_settings')
          .select()
          .eq('user_id', user.id)
          .maybeSingle();

      if (data == null) {
        return _upsertCurrentSettings(
          userId: user.id,
          language: 'es',
          theme: 'light',
        );
      }

      return BaseResultSuccess(UserSettingsModel.fromJson(data));
    } catch (_) {
      return const BaseResultError("No se pudo cargar la configuración");
    }
  }

  Future<BaseResult<UserSettingsModel>> updateCurrentLanguage(
    String language,
  ) async {
    final currentSettings = await getCurrentSettings();

    switch (currentSettings) {
      case BaseResultSuccess(data: final settings):
        return _upsertCurrentSettings(
          userId: settings.userId,
          language: language,
          theme: settings.theme,
        );
      case BaseResultError(:final message):
        return BaseResultError(message);
    }
  }

  Future<BaseResult<UserSettingsModel>> updateCurrentTheme(String theme) async {
    final currentSettings = await getCurrentSettings();

    switch (currentSettings) {
      case BaseResultSuccess(data: final settings):
        return _upsertCurrentSettings(
          userId: settings.userId,
          language: settings.language,
          theme: theme,
        );
      case BaseResultError(:final message):
        return BaseResultError(message);
    }
  }

  Future<BaseResult<UserSettingsModel>> _upsertCurrentSettings({
    required String userId,
    required String language,
    required String theme,
  }) async {
    try {
      final data = await _client
          .from('user_settings')
          .upsert({
            'user_id': userId,
            'language': language,
            'theme': theme,
          }, onConflict: 'user_id')
          .select()
          .single();

      return BaseResultSuccess(UserSettingsModel.fromJson(data));
    } catch (_) {
      return const BaseResultError("No se pudo guardar la configuración");
    }
  }
}
