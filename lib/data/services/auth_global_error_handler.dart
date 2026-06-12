import 'package:aove360/config/app_config.dart';
import 'package:aove360/data/shared_preferences/app_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

typedef SupabaseUrlProvider = String Function();

class AuthGlobalErrorHandler {
  const AuthGlobalErrorHandler({
    required SupabaseUrlProvider supabaseUrlProvider,
  }) : _supabaseUrlProvider = supabaseUrlProvider;

  factory AuthGlobalErrorHandler.fromLoadedConfig() {
    return AuthGlobalErrorHandler(
      supabaseUrlProvider: () => AppConfig.supabaseUrl,
    );
  }

  final SupabaseUrlProvider _supabaseUrlProvider;

  bool canHandle(Object error) {
    return _isInvalidRefreshTokenError(error) ||
        _isExpiredEmailLinkError(error);
  }

  Future<void> handle(Object error) async {
    if (_isInvalidRefreshTokenError(error)) {
      await AppPreferences.clearSupabaseAuthSession(_supabaseUrlProvider());
      return;
    }

    if (_isExpiredEmailLinkError(error)) {
      await _markExpiredVerificationLinkIfPending();
    }
  }

  Future<void> _markExpiredVerificationLinkIfPending() async {
    if (_hasActiveAuthSession()) return;

    if (await AppPreferences.isPendingVerification()) {
      await AppPreferences.markExpiredVerificationLink();
    }
  }

  bool _hasActiveAuthSession() {
    try {
      return Supabase.instance.client.auth.currentSession != null;
    } catch (_) {
      return false;
    }
  }

  bool _isInvalidRefreshTokenError(Object error) {
    if (error is AuthException) {
      return error.code == 'refresh_token_not_found' ||
          error.message.toLowerCase().contains('invalid refresh token');
    }

    final message = error.toString().toLowerCase();
    return message.contains('refresh_token_not_found') ||
        message.contains('invalid refresh token');
  }

  bool _isExpiredEmailLinkError(Object error) {
    if (error is AuthException) {
      final code = error.code?.toLowerCase();
      final statusCode = error.statusCode?.toLowerCase();
      final message = error.message.toLowerCase();

      return code == 'access_denied' &&
          (statusCode == 'otp_expired' ||
              message.contains('email link is invalid') ||
              message.contains('has expired'));
    }

    final message = error.toString().toLowerCase();
    return message.contains('otp_expired') &&
        message.contains('email link') &&
        message.contains('expired');
  }
}
