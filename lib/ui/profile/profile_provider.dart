import 'package:aove360/data/models/aggregates/profile_history_item_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/profile_repository.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/routes/app_routes.dart';
import 'package:flutter/material.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider({ProfileRepository? repository})
    : _repository = repository ?? ProfileRepository();

  final ProfileRepository _repository;

  bool isLoading = false;
  bool isLoggingOut = false;
  String? error;
  String? email;
  int points = 0;
  int availableDiscountBonuses = 0;
  List<ProfileHistoryItemModel> purchasedProducts = const [];
  List<ProfileHistoryItemModel> reservedExperiences = const [];

  String? _loadedUserEmail;
  bool _needsRefresh = false;
  bool _refreshAgainWhenDone = false;
  bool _isDisposed = false;

  Future<void> initialize(
    SessionProvider sessionProvider, {
    bool forceRefresh = false,
  }) async {
    final sessionEmail = sessionProvider.email;
    if (sessionEmail == null) return;
    if (!forceRefresh &&
        _loadedUserEmail == sessionEmail &&
        !isLoading &&
        error == null &&
        !_needsRefresh) {
      return;
    }

    _loadedUserEmail = sessionEmail;
    email = sessionEmail;
    await refresh();
  }

  Future<void> refresh() async {
    if (email == null) {
      _needsRefresh = true;
      return;
    }

    if (isLoading) {
      _needsRefresh = true;
      _refreshAgainWhenDone = true;
      return;
    }

    isLoading = true;
    error = null;
    _needsRefresh = false;
    _notifyIfAlive();

    try {
      final result = await _repository.getCurrentOverview();

      switch (result) {
        case BaseResultSuccess(data: final overview):
          points = overview.points;
          availableDiscountBonuses = overview.availableDiscountBonuses;
          purchasedProducts = overview.purchasedProducts;
          reservedExperiences = overview.reservedExperiences;
          error = null;
        case BaseResultError(:final message):
          error = message;
      }
    } catch (_) {
      error = 'No se pudo cargar el perfil';
    } finally {
      isLoading = false;
      _notifyIfAlive();
    }

    if (_refreshAgainWhenDone && !_isDisposed) {
      _refreshAgainWhenDone = false;
      await refresh();
    }
  }

  Future<void> refreshForSession(SessionProvider sessionProvider) async {
    final sessionEmail = sessionProvider.email;
    if (sessionEmail != null) {
      _loadedUserEmail = sessionEmail;
      email = sessionEmail;
    }

    _needsRefresh = true;
    await refresh();
  }

  Future<BaseResult<ProfileOrderDetailModel>> loadOrderDetail(String orderId) {
    return _repository.getOrderDetail(orderId);
  }

  Future<void> logout({
    required SessionProvider sessionProvider,
    required UserPreferencesProvider preferencesProvider,
    required ThemeProvider themeProvider,
  }) async {
    if (isLoggingOut) return;

    isLoggingOut = true;
    _notifyIfAlive();

    try {
      await preferencesProvider.resetToPublicDefaults(themeProvider);
      await sessionProvider.logout();
      await AppNavigator.pushNamedAndRemoveUntil(AppRoutes.login);
    } finally {
      isLoggingOut = false;
      _notifyIfAlive();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }

  void _notifyIfAlive() {
    if (!_isDisposed) {
      notifyListeners();
    }
  }
}
