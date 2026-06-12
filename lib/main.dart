import 'dart:async';

import 'package:aove360/data/services/app_global_error_handler.dart';
import 'package:aove360/data/services/auth_global_error_handler.dart';
import 'package:aove360/data/services/app_deep_link_service.dart';
import 'package:aove360/providers/app_bootstrap_provider.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/routes/app_routes.dart';
import 'package:aove360/l10n/app_localizations.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

final AuthGlobalErrorHandler _authGlobalErrorHandler =
    AuthGlobalErrorHandler.fromLoadedConfig();
final AppGlobalErrorHandler _globalErrorHandler = AppGlobalErrorHandler(
  authErrorHandler: _authGlobalErrorHandler,
);

Future<void> main() async {
  await runZonedGuarded(_bootstrap, _globalErrorHandler.handleZoneError);
}

Future<void> _bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  _globalErrorHandler.installFlutterHandlers();
  AppDeepLinkService.instance.start();

  unawaited(
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]),
  );

  final themeProvider = ThemeProvider();
  final userPreferencesProvider = UserPreferencesProvider();
  unawaited(userPreferencesProvider.initializeLocal());
  final appBootstrapProvider = AppBootstrapProvider(
    themeProvider: themeProvider,
  );
  unawaited(appBootstrapProvider.initialize());

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appBootstrapProvider),
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: userPreferencesProvider),
      ],
      child: const MainApp(),
    ),
  );
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final preferencesProvider = context.watch<UserPreferencesProvider>();
    final sessionProvider = context.watch<SessionProvider>();
    final hasLoadedUserPreferences = preferencesProvider.hasLoadedFor(
      sessionProvider.profile?.id,
    );
    final useUserAppearance =
        sessionProvider.isLoggedIn && hasLoadedUserPreferences;
    final appLocale = useUserAppearance && preferencesProvider.isEnglish
        ? 'en'
        : 'es';
    final appThemeMode = useUserAppearance
        ? themeProvider.themeMode
        : ThemeMode.light;

    return MaterialApp(
      navigatorKey: AppNavigator.key,
      scaffoldMessengerKey: AppNavigator.scaffoldMessengerKey,
      title: 'AOVE360',
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: Locale(appLocale),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: appThemeMode,
      initialRoute: AppRoutes.splash,
      onGenerateRoute: AppRoutes.generateRoute,
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        final textScale = mediaQuery.textScaler.scale(1).clamp(0.9, 1.2);

        return MediaQuery(
          data: mediaQuery.copyWith(
            textScaler: TextScaler.linear(textScale.toDouble()),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
