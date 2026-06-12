import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/auth_repository.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/routes/app_routes.dart';
import 'package:flutter/material.dart';

class RegisterProvider extends ChangeNotifier {
  RegisterProvider({AuthRepository? repository})
      : _repository = repository ?? AuthRepository();

  final AuthRepository _repository;

  bool isLoading = false;
  String? error;

  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  Future<void> register() async {
    if (!(formKey.currentState?.validate() ?? false)) {
      return;
    }

    isLoading = true;
    error = null;
    notifyListeners();

    final email = emailController.text.trim();
    final result = await _repository.signUp(
      email,
      passwordController.text.trim(),
    );

    switch (result) {
      case BaseResultSuccess():
        await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.verify);
        return;
      case BaseResultError(:final message):
        isLoading = false;
        error = message;
        notifyListeners();
        return;
    }
  }

  Future<void> goToLogin() {
    return AppNavigator.pushNamedAndRemoveUntil(AppRoutes.login);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }
}
