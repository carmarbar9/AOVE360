import 'package:aove360/data/models/entities/profile_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/session_repository.dart';
import 'package:flutter/material.dart';

class SessionProvider extends ChangeNotifier {
  SessionProvider({SessionRepository? repository})
    : _repository = repository ?? SessionRepository();

  static const Duration _sessionLoadTimeout = Duration(seconds: 12);

  final SessionRepository _repository;

  ProfileModel? profile;
  bool isLoading = true;
  bool isLoggingOut = false;

  Future<bool> initSession({bool notifyListenersOnStateChange = true}) async {
    isLoggingOut = false;
    isLoading = true;
    if (notifyListenersOnStateChange) {
      notifyListeners();
    }

    try {
      final profileResult = await _repository
          .getCurrentSessionProfile()
          .timeout(
            _sessionLoadTimeout,
            onTimeout: () => const BaseResultError<ProfileModel?>(
              'No se pudo conectar. Revisa tu conexión',
            ),
          );

      switch (profileResult) {
        case BaseResultSuccess(data: final result):
          profile = result;
          return result != null;

        case BaseResultError():
          profile = null;
          return false;
      }
    } finally {
      isLoading = false;
      if (notifyListenersOnStateChange) {
        notifyListeners();
      }
    }
  }

  Future<void> logout() async {
    isLoggingOut = true;
    isLoading = true;
    notifyListeners();

    await _repository.logout();

    profile = null;
    isLoading = false;
    notifyListeners();
  }

  bool get isLoggedIn => profile != null;

  String? get email => profile?.email;

  String? get role => profile?.role;
}
