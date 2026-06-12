import 'package:aove360/data/dao/profile_dao.dart';
import 'package:aove360/data/models/entities/profile_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/auth_repository.dart';

class SessionRepository {
  SessionRepository({AuthRepository? authRepository, ProfileDao? profileDao})
    : _authRepository = authRepository,
      _profileDao = profileDao;

  AuthRepository? _authRepository;
  ProfileDao? _profileDao;

  AuthRepository get _auth => _authRepository ??= AuthRepository();
  ProfileDao get _profiles => _profileDao ??= ProfileDao();

  static const int _profileMaxAttempts = 10;
  static const Duration _profileRetryDelay = Duration(milliseconds: 500);

  Future<BaseResult<ProfileModel?>> getCurrentSessionProfile() async {
    final hasAuthSession = _auth.isLoggedIn();

    if (!hasAuthSession) {
      return const BaseResultSuccess(null);
    }

    final isEmailPasswordSession = _auth.isCurrentSessionEmailPassword();
    final isOAuthSession = _auth.isCurrentSessionOAuth();
    var shouldBlockVerifiedAutoLogin = false;

    if (isEmailPasswordSession) {
      shouldBlockVerifiedAutoLogin = await _auth
          .consumePendingVerificationForEmail(_auth.getEmail());
    }

    if (shouldBlockVerifiedAutoLogin) {
      await _auth.clearExpiredVerificationLink();
      await _auth.signOut();
      return const BaseResultSuccess(null);
    }

    if (isOAuthSession) {
      await _auth.clearPendingVerification();
      await _auth.clearExpiredVerificationLink();
    }

    final profileResult = await _loadProfile(waitForProfileCreation: true);

    switch (profileResult) {
      case BaseResultSuccess(data: final profile):
        if (profile == null && !isOAuthSession) {
          await _auth.signOut();
        }

        return profileResult;

      case BaseResultError():
        return profileResult;
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    await _auth.clearPendingVerification();
    await _auth.clearOAuthLoginInProgress();
    await _auth.clearPasswordRecoveryInProgress();
  }

  Future<BaseResult<ProfileModel?>> _loadProfile({
    required bool waitForProfileCreation,
  }) async {
    final maxAttempts = waitForProfileCreation ? _profileMaxAttempts : 1;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      final result = await _profiles.getCurrentProfile();

      switch (result) {
        case BaseResultSuccess(data: final profile):
          if (profile != null) return result;

        case BaseResultError():
          return result;
      }

      if (attempt < maxAttempts) {
        await Future.delayed(_profileRetryDelay);
      }
    }

    return const BaseResultSuccess(null);
  }
}
