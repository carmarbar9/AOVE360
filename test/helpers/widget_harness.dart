import 'package:aove360/l10n/app_localizations.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/utils/theme.dart';
import 'package:flutter/material.dart';

Widget testApp({
  required Widget child,
  Locale locale = const Locale('es'),
  Size? surfaceSize,
  Map<String, WidgetBuilder> routes = const {},
}) {
  return MaterialApp(
    navigatorKey: AppNavigator.key,
    scaffoldMessengerKey: AppNavigator.scaffoldMessengerKey,
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: AppTheme.lightTheme,
    routes: routes,
    home: MediaQuery(
      data: MediaQueryData(size: surfaceSize ?? const Size(390, 844)),
      child: child,
    ),
  );
}
