import 'package:aove360/data/network/base_result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  AuthService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<BaseResult<User>> signUp(String email, String password) async {
    try {
      final response = await _client.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: 'com.aove360.app://login-callback',
      );

      final user = response.user;
      final identities = user?.identities;

      if (identities != null && identities.isEmpty) {
        return const BaseResultError("Este email ya está registrado");
      }

      if (user == null) {
        return const BaseResultError("No se pudo crear el usuario");
      }

      return BaseResultSuccess(user);
    } on AuthException catch (e) {
      return BaseResultError(_mapAuthError(e));
    } catch (e) {
      return const BaseResultError("No se pudo completar el registro");
    }
  }

  Future<BaseResult<User>> signIn(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) {
        return const BaseResultError("Credenciales incorrectas");
      }

      return BaseResultSuccess(user);
    } on AuthException catch (e) {
      return BaseResultError(_mapAuthError(e));
    } catch (e) {
      return const BaseResultError("No se pudo iniciar sesión");
    }
  }

  Future<BaseResult<void>> signInWithGoogle() async {
    try {
      await _client.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'com.aove360.app://login-callback',
      );

      return const BaseResultSuccess(null);
    } on AuthException catch (e) {
      return BaseResultError(_mapAuthError(e));
    } catch (e) {
      return const BaseResultError("No se pudo iniciar sesión con Google");
    }
  }

  Future<BaseResult<void>> resendConfirmationEmail(String email) async {
    try {
      await _client.auth.resend(
        type: OtpType.signup,
        email: email.trim(),
        emailRedirectTo: 'com.aove360.app://login-callback',
      );

      return const BaseResultSuccess(null);
    } on AuthException catch (e) {
      return BaseResultError(_mapAuthError(e));
    } catch (e) {
      return const BaseResultError("No se pudo reenviar el correo");
    }
  }

  Future<BaseResult<void>> sendPasswordResetEmail(String email) async {
    try {
      await _client.auth.resetPasswordForEmail(
        email.trim().toLowerCase(),
        redirectTo: 'com.aove360.app://login-callback',
      );

      return const BaseResultSuccess(null);
    } on AuthException catch (e) {
      return BaseResultError(_mapAuthError(e));
    } catch (e) {
      return const BaseResultError(
        "No se pudo enviar el correo de recuperación",
      );
    }
  }

  Future<BaseResult<void>> updatePassword(String password) async {
    try {
      await _client.auth.updateUser(UserAttributes(password: password.trim()));

      return const BaseResultSuccess(null);
    } on AuthException catch (e) {
      return BaseResultError(_mapAuthError(e));
    } catch (e) {
      return const BaseResultError("No se pudo actualizar la contraseña");
    }
  }

  Future<BaseResult<void>> signOut() async {
    try {
      await _client.auth.signOut();
      return const BaseResultSuccess(null);
    } on AuthException catch (e) {
      return BaseResultError(_mapAuthError(e));
    } catch (e) {
      return const BaseResultError("No se pudo cerrar sesión");
    }
  }

  User? getCurrentAuthUser() {
    return _client.auth.currentUser;
  }

  Session? getSession() {
    return _client.auth.currentSession;
  }

  String? getEmail() {
    return _client.auth.currentUser?.email;
  }

  List<String> getCurrentAuthProviders() {
    final user = _client.auth.currentUser;
    if (user == null) return const [];

    final providers = <String>{};
    final appProvider = user.appMetadata['provider'];
    final appProviders = user.appMetadata['providers'];

    if (appProvider is String) {
      providers.add(appProvider.toLowerCase());
    }

    if (appProviders is List) {
      providers.addAll(
        appProviders.whereType<String>().map(
          (provider) => provider.toLowerCase(),
        ),
      );
    }

    final identities = user.identities;
    if (identities != null) {
      providers.addAll(
        identities.map((identity) => identity.provider.toLowerCase()),
      );
    }

    return providers.toList(growable: false);
  }

  bool isCurrentSessionOAuth() {
    return getCurrentAuthProviders().any(
      (provider) => provider != 'email' && provider != 'phone',
    );
  }

  bool isCurrentSessionEmailPassword() {
    final providers = getCurrentAuthProviders();
    if (providers.isEmpty) return false;

    return providers.every((provider) => provider == 'email');
  }

  bool isLoggedIn() => _client.auth.currentSession != null;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  String _mapAuthError(AuthException exception) {
    final message = exception.message.toLowerCase();
    final code = exception.code?.toLowerCase();

    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        message.contains('already registered') ||
        message.contains('already exists') ||
        message.contains('registered')) {
      return "Este email ya está registrado";
    }

    if (code == 'invalid_credentials' ||
        message.contains('invalid login credentials')) {
      return "Credenciales incorrectas";
    }

    if (code == 'email_not_confirmed' ||
        message.contains('email not confirmed')) {
      return "Debes confirmar tu email antes de iniciar sesión";
    }

    if (code == 'access_denied' &&
        (exception.statusCode?.toLowerCase() == 'otp_expired' ||
            message.contains('email link is invalid') ||
            message.contains('has expired'))) {
      return "El enlace de verificación ha caducado. Verifica tu cuenta desde el último email recibido.";
    }

    if (code == 'session_not_found' ||
        code == 'no_authorization' ||
        message.contains('session missing') ||
        message.contains('session not found') ||
        message.contains('not authorized')) {
      return "El enlace de recuperación no es válido o ha caducado";
    }

    if (code == 'same_password' ||
        message.contains('same password') ||
        message.contains('different from the old password') ||
        message.contains('different from old password')) {
      return "La nueva contraseña debe ser diferente a la anterior";
    }

    if (code == 'over_email_send_rate_limit' ||
        code == 'over_request_rate_limit' ||
        code == 'rate_limit_exceeded' ||
        message.contains('security purposes') ||
        message.contains('rate limit') ||
        message.contains('too many requests')) {
      return "Espera un minuto antes de solicitar otro correo";
    }

    if (code == 'validation_failed' ||
        code == 'email_address_invalid' ||
        message.contains('invalid email')) {
      return "Introduce un email válido";
    }

    if (code == 'weak_password' ||
        message.contains('password should') ||
        message.contains('password must') ||
        message.contains('password is too weak') ||
        message.contains('weak password')) {
      return "La contraseña no cumple los requisitos de seguridad";
    }

    if (message.contains('network') ||
        message.contains('socket') ||
        message.contains('failed host lookup')) {
      return "No se pudo conectar. Revisa tu conexión";
    }

    return "No se pudo completar la operación";
  }
}
