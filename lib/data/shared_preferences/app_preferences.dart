import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const String _pendingVerificationKey = 'pendingVerification';
  static const String _pendingVerificationEmailKey = 'pendingVerificationEmail';
  static const String _themeModeKey = 'themeMode';
  static const String _languageKey = 'language';
  static const String _oauthLoginInProgressKey = 'oauthLoginInProgress';
  static const String _passwordRecoveryInProgressKey =
      'passwordRecoveryInProgress';
  static const String _passwordRecoveryScreenOpenKey =
      'passwordRecoveryScreenOpen';
  static const String _verificationCooldownUntilKey =
      'verificationCooldownUntil';
  static const String _expiredVerificationLinkKey = 'expiredVerificationLink';

  static Future<void> clearSupabaseAuthSession(String supabaseUrl) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_supabaseAuthTokenKey(supabaseUrl));
  }

  static Future<void> markPendingVerification(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _pendingVerificationEmailKey,
      email.trim().toLowerCase(),
    );
    await prefs.remove(_pendingVerificationKey);
  }

  static Future<bool> isPendingVerification() async {
    final prefs = await SharedPreferences.getInstance();
    final pendingEmail = prefs.getString(_pendingVerificationEmailKey);
    final hasLegacyPendingFlag =
        prefs.getBool(_pendingVerificationKey) ?? false;

    if (pendingEmail == null && hasLegacyPendingFlag) {
      await prefs.remove(_pendingVerificationKey);
    }

    return pendingEmail != null;
  }

  static Future<String?> getPendingVerificationEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pendingVerificationEmailKey);
  }

  static Future<bool> consumePendingVerificationForEmail(String? email) async {
    if (email == null) return false;

    final pendingEmail = await getPendingVerificationEmail();
    if (pendingEmail == null) return false;

    if (pendingEmail != email.trim().toLowerCase()) {
      await clearPendingVerification();
      return false;
    }

    await clearPendingVerification();
    return true;
  }

  static Future<void> clearPendingVerification() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingVerificationKey);
    await prefs.remove(_pendingVerificationEmailKey);
    await prefs.remove(_verificationCooldownUntilKey);
    await prefs.remove(_expiredVerificationLinkKey);
  }

  static Future<void> markExpiredVerificationLink() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_expiredVerificationLinkKey, true);
  }

  static Future<void> clearExpiredVerificationLink() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_expiredVerificationLinkKey);
  }

  static Future<bool> hasExpiredVerificationLink() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_expiredVerificationLinkKey) ?? false;
  }

  static Future<bool> consumeExpiredVerificationLink() async {
    final prefs = await SharedPreferences.getInstance();
    final hasExpiredLink = prefs.getBool(_expiredVerificationLinkKey) ?? false;
    if (hasExpiredLink) {
      await prefs.remove(_expiredVerificationLinkKey);
    }

    return hasExpiredLink;
  }

  static Future<void> setThemeMode(String themeMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, themeMode);
  }

  static Future<String?> getThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_themeModeKey);
  }

  static Future<void> setLanguage(String language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, language);
  }

  static Future<String?> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey);
  }

  static Future<void> markOAuthLoginInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_oauthLoginInProgressKey, true);
  }

  static Future<bool> isOAuthLoginInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_oauthLoginInProgressKey) ?? false;
  }

  static Future<void> clearOAuthLoginInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_oauthLoginInProgressKey);
  }

  static Future<void> markPasswordRecoveryInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_passwordRecoveryInProgressKey, true);
  }

  static Future<bool> isPasswordRecoveryInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_passwordRecoveryInProgressKey) ?? false;
  }

  static Future<void> clearPasswordRecoveryInProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_passwordRecoveryInProgressKey);
    await prefs.remove(_passwordRecoveryScreenOpenKey);
  }

  static Future<void> markPasswordRecoveryScreenOpen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_passwordRecoveryScreenOpenKey, true);
  }

  static Future<bool> wasPasswordRecoveryScreenOpen() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_passwordRecoveryScreenOpenKey) ?? false;
  }

  static Future<void> setVerificationCooldownUntil(DateTime dateTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _verificationCooldownUntilKey,
      dateTime.millisecondsSinceEpoch,
    );
  }

  static Future<DateTime?> getVerificationCooldownUntil() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt(_verificationCooldownUntilKey);
    if (timestamp == null) return null;

    return DateTime.fromMillisecondsSinceEpoch(timestamp);
  }

  static Future<void> clearVerificationCooldownUntil() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_verificationCooldownUntilKey);
  }

  static String _supabaseAuthTokenKey(String supabaseUrl) {
    final projectRef = Uri.parse(supabaseUrl).host.split('.').first;
    return 'sb-$projectRef-auth-token';
  }
}
