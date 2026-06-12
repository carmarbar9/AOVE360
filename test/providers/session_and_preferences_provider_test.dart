import 'package:aove360/data/models/aggregates/user_preferences_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/session_repository.dart';
import 'package:aove360/data/repositories/user_preferences_repository.dart';
import 'package:aove360/data/shared_preferences/app_preferences.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SessionRepository and SessionProvider', () {
    test(
      'waits for delayed profile creation after auth session exists',
      () async {
        final auth = FakeAuthRepository(loggedIn: true);
        final profileDao = FakeProfileDao([
          const BaseResultSuccess(null),
          const BaseResultSuccess(null),
          BaseResultSuccess(profile()),
        ]);
        final repository = SessionRepository(
          authRepository: auth,
          profileDao: profileDao,
        );

        final result = await repository.getCurrentSessionProfile();

        expect(result, isA<BaseResultSuccess>());
        expect((result as BaseResultSuccess).data, isNotNull);
        expect(profileDao.calls, 3);
        expect(auth.signOutCalls, 0);
      },
    );

    test(
      'blocks verified email/password auto-login after pending verification',
      () async {
        final auth = FakeAuthRepository(loggedIn: true)
          ..consumePendingVerification = true;
        final repository = SessionRepository(
          authRepository: auth,
          profileDao: FakeProfileDao([BaseResultSuccess(profile())]),
        );

        final result = await repository.getCurrentSessionProfile();

        expect((result as BaseResultSuccess).data, isNull);
        expect(auth.signOutCalls, 1);
      },
    );

    test(
      'exposes loading, success, failure and logout state transitions',
      () async {
        final repo = FakeSessionRepository(
          profileResult: BaseResultSuccess(profile()),
        );
        final provider = SessionProvider(repository: repo);

        final canAccess = await provider.initSession();

        expect(canAccess, isTrue);
        expect(provider.isLoggedIn, isTrue);
        expect(provider.email, 'cliente@example.com');
        expect(provider.role, 'cliente');

        repo.profileResult = const BaseResultError('sin sesion');
        final denied = await provider.initSession();

        expect(denied, isFalse);
        expect(provider.profile, isNull);

        await provider.logout();

        expect(repo.logoutCalls, 1);
        expect(provider.isLoggedIn, isFalse);
        expect(provider.isLoading, isFalse);
      },
    );
  });

  group('UserPreferencesProvider and ThemeProvider', () {
    test(
      'loads local defaults and authenticated preferences with theme',
      () async {
        final preferencesRepo = FakeUserPreferencesRepository()
          ..localPreferences = const UserPreferencesModel(
            language: 'en',
            theme: 'dark',
          )
          ..loadResult = const UserPreferencesLoadResult(
            preferences: UserPreferencesModel(language: 'en', theme: 'dark'),
          );
        final themeRepo = FakeUserPreferencesRepository();
        final provider = UserPreferencesProvider(repository: preferencesRepo);
        final themeProvider = ThemeProvider(preferencesRepository: themeRepo);
        final session = SessionProvider(
          repository: FakeSessionRepository(
            profileResult: BaseResultSuccess(profile()),
          ),
        );
        await session.initSession();

        await provider.initializeLocal();
        await provider.initialize(session, themeProvider);

        expect(provider.isEnglish, isTrue);
        expect(provider.hasLoadedFor('user-id'), isTrue);
        expect(themeProvider.themeMode, ThemeMode.dark);
        expect(provider.error, isNull);
      },
    );

    test('rolls language back when remote update fails', () async {
      final repo = FakeUserPreferencesRepository()
        ..localPreferences = const UserPreferencesModel(
          language: 'es',
          theme: 'light',
        )
        ..updateLanguageResult = const BaseResultError('fallo remoto');
      final provider = UserPreferencesProvider(repository: repo);

      await provider.toggleLanguage();

      expect(provider.isSpanish, isTrue);
      expect(provider.error, 'fallo remoto');
      expect(repo.restoredLanguage, 'es');
    });

    test(
      'marks language updates as pending and coalesces repeated taps',
      () async {
        final repo = FakeUserPreferencesRepository()
          ..updateLanguageDelay = const Duration(milliseconds: 20);
        final provider = UserPreferencesProvider(repository: repo);

        final firstUpdate = provider.toggleLanguage();
        final secondUpdate = provider.toggleLanguage();

        expect(provider.isUpdatingLanguage, isTrue);
        expect(provider.hasPendingPreferenceUpdate, isTrue);

        await Future.wait([firstUpdate, secondUpdate]);

        expect(repo.updateLanguageCalls, 1);
        expect(provider.isEnglish, isTrue);
        expect(provider.hasPendingPreferenceUpdate, isFalse);
      },
    );

    test('rolls theme back when remote update fails', () async {
      final repo = FakeUserPreferencesRepository()
        ..updateThemeResult = const BaseResultError('fallo remoto');
      final provider = ThemeProvider(preferencesRepository: repo);

      await provider.setTheme(ThemeMode.dark);

      expect(provider.themeMode, ThemeMode.light);
    });

    test('public reset does not overwrite cached user theme', () async {
      final provider = UserPreferencesProvider(
        repository: FakeUserPreferencesRepository(),
      );
      final themeProvider = ThemeProvider(
        preferencesRepository: FakeUserPreferencesRepository(),
      );
      await AppPreferences.setThemeMode('dark');
      await themeProvider.loadTheme();

      await provider.resetToPublicDefaults(themeProvider);

      expect(themeProvider.themeMode, ThemeMode.light);
      expect(await AppPreferences.getThemeMode(), 'dark');
    });
  });
}
