import 'package:aove360/routes/auth_guard.dart';
import 'package:aove360/ui/academy/academy_provider.dart';
import 'package:aove360/ui/auth/login/login_page.dart';
import 'package:aove360/ui/auth/login/login_provider.dart';
import 'package:aove360/ui/auth/register/register_page.dart';
import 'package:aove360/ui/auth/register/register_provider.dart';
import 'package:aove360/ui/auth/reset_password/reset_password_page.dart';
import 'package:aove360/ui/auth/reset_password/reset_password_provider.dart';
import 'package:aove360/ui/auth/verify/verify_page.dart';
import 'package:aove360/ui/auth/verify/verify_provider.dart';
import 'package:aove360/ui/base/app_public_theme.dart';
import 'package:aove360/ui/chatbot/chatbot_provider.dart';
import 'package:aove360/ui/dashboard/dashboard_provider.dart';
import 'package:aove360/ui/home/home_provider.dart';
import 'package:aove360/ui/main/authenticated_shell_bootstrap.dart';
import 'package:aove360/ui/main/app_main_shell.dart';
import 'package:aove360/ui/main/app_main_shell_provider.dart';
import 'package:aove360/ui/profile/profile_provider.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:aove360/ui/splash/splash_page.dart';
import 'package:aove360/ui/splash/splash_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = "/login";
  static const String register = "/register";
  static const String verify = "/verify";
  static const String resetPassword = "/reset-password";
  static const String home = "/home";
  static const String callback = "/login-callback";

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => SplashProvider(),
            child: const AppPublicTheme(child: SplashPage()),
          ),
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => LoginProvider(),
            child: const AppPublicTheme(child: LoginPage()),
          ),
        );

      case register:
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => RegisterProvider(),
            child: const AppPublicTheme(child: RegisterPage()),
          ),
        );

      case verify:
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => VerifyProvider(),
            child: const AppPublicTheme(child: VerifyPage()),
          ),
        );

      case resetPassword:
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => ResetPasswordProvider(),
            child: const AppPublicTheme(child: ResetPasswordPage()),
          ),
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => AuthGuard(
            redirectRouteName: login,
            builder: (_) => MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => AppMainShellProvider()),
                ChangeNotifierProvider(create: (_) => HomeProvider()),
                ChangeNotifierProvider(create: (_) => ShopProvider()),
                ChangeNotifierProvider(create: (_) => AcademyProvider()),
                ChangeNotifierProvider(create: (_) => ChatbotProvider()),
                ChangeNotifierProvider(create: (_) => ProfileProvider()),
                ChangeNotifierProvider(create: (_) => DashboardProvider()),
              ],
              child: const AuthenticatedShellBootstrap(child: AppMainShell()),
            ),
          ),
        );

      case callback:
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => SplashProvider(),
            child: const AppPublicTheme(
              child: SplashPage(waitForAuthCallback: true),
            ),
          ),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider(
            create: (_) => SplashProvider(),
            child: const AppPublicTheme(child: SplashPage()),
          ),
        );
    }
  }
}
