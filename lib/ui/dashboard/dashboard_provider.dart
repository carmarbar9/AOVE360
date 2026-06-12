import 'dart:async';

import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/data/repositories/dashboard_repository.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/providers/theme_provider.dart';
import 'package:aove360/providers/user_preferences_provider.dart';
import 'package:aove360/routes/app_navigator.dart';
import 'package:aove360/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardProvider extends ChangeNotifier {
  DashboardProvider({DashboardRepository? repository})
    : _repository = repository ?? DashboardRepository();

  final DashboardRepository _repository;
  static const int dashboardPageSize = 10;

  bool isLoading = false;
  bool isLoggingOut = false;
  String? error;
  List<AdminDashboardOrderModel> orders = const [];
  List<AdminDashboardExperienceReservationModel> experienceReservations =
      const [];
  final Set<String> markingOrderIds = <String>{};
  int _productOrdersPage = 0;
  int _reservedExperiencesPage = 0;

  bool _hasLoaded = false;
  bool _hasCompletedInitialLoad = false;
  bool _hasPendingRealtimeRefresh = false;
  bool _isDisposed = false;
  RealtimeChannel? _dashboardRealtimeChannel;
  Timer? _dashboardRealtimeDebounce;

  static const Duration _realtimeRefreshDebounce = Duration(milliseconds: 350);

  List<AdminDashboardOrderModel> get productOrders => orders;

  List<AdminDashboardExperienceReservationModel> get reservedExperiences =>
      experienceReservations;

  int get productOrdersPage => _productOrdersPage;

  int get reservedExperiencesPage => _reservedExperiencesPage;

  int get productOrdersPageCount => _pageCount(productOrders.length);

  int get reservedExperiencesPageCount =>
      _pageCount(reservedExperiences.length);

  List<AdminDashboardOrderModel> get paginatedProductOrders =>
      _pageItems(productOrders, _productOrdersPage);

  List<AdminDashboardExperienceReservationModel>
  get paginatedReservedExperiences =>
      _pageItems(reservedExperiences, _reservedExperiencesPage);

  bool get isInitialLoading => isLoading && !_hasCompletedInitialLoad;

  void setProductOrdersPage(int page) {
    final nextPage = _clampPage(page, productOrders.length);
    if (_productOrdersPage == nextPage) return;

    _productOrdersPage = nextPage;
    _notifyIfAlive();
  }

  void setReservedExperiencesPage(int page) {
    final nextPage = _clampPage(page, reservedExperiences.length);
    if (_reservedExperiencesPage == nextPage) return;

    _reservedExperiencesPage = nextPage;
    _notifyIfAlive();
  }

  Future<void> initialize({bool forceRefresh = false}) async {
    _startRealtimeSubscriptions();
    if (_hasLoaded && !forceRefresh) return;
    if (isLoading) return;

    _hasLoaded = true;
    await refresh();
  }

  Future<void> refresh({bool queueIfLoading = false}) async {
    if (isLoading) {
      if (queueIfLoading) _hasPendingRealtimeRefresh = true;
      return;
    }

    isLoading = true;
    error = null;
    _notifyIfAlive();

    try {
      final result = await _repository.getOrders();
      switch (result) {
        case BaseResultSuccess(data: final loadedOrders):
          orders = loadedOrders;
          final experienceResult = await _repository
              .getExperienceReservations();
          switch (experienceResult) {
            case BaseResultSuccess(data: final loadedExperienceReservations):
              experienceReservations = loadedExperienceReservations;
              _clampPagination();
              error = null;
            case BaseResultError(:final message):
              _clampPagination();
              error = message;
          }
        case BaseResultError(:final message):
          _clampPagination();
          error = message;
      }
    } catch (_) {
      _clampPagination();
      error = 'No se pudieron cargar los pedidos';
    } finally {
      isLoading = false;
      _hasCompletedInitialLoad = true;
      _notifyIfAlive();

      if (_hasPendingRealtimeRefresh && !_isDisposed) {
        _hasPendingRealtimeRefresh = false;
        unawaited(refresh(queueIfLoading: true));
      }
    }
  }

  Future<void> markOrderAsShipped(
    String orderId, {
    required String successMessage,
  }) async {
    if (markingOrderIds.contains(orderId)) return;

    markingOrderIds.add(orderId);
    _notifyIfAlive();

    final result = await _repository.markOrderAsShipped(orderId);
    switch (result) {
      case BaseResultSuccess(data: final updatedOrder):
        orders = [
          for (final order in orders)
            if (order.id == updatedOrder.id) updatedOrder else order,
        ];
        AppNavigator.showSnackBar(
          successMessage,
          type: AppSnackBarType.success,
        );
      case BaseResultError(:final message):
        AppNavigator.showSnackBar(message, type: AppSnackBarType.error);
    }

    markingOrderIds.remove(orderId);
    _notifyIfAlive();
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
    _dashboardRealtimeDebounce?.cancel();
    _removeRealtimeSubscriptions();
    super.dispose();
  }

  void _startRealtimeSubscriptions() {
    if (_dashboardRealtimeChannel != null) return;

    _dashboardRealtimeChannel = Supabase.instance.client
        .channel('dashboard-orders-realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          callback: (_) => _scheduleDashboardRealtimeRefresh(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'experience_reservations',
          callback: (_) => _scheduleDashboardRealtimeRefresh(),
        )
        .subscribe();
  }

  void _removeRealtimeSubscriptions() {
    final channel = _dashboardRealtimeChannel;
    if (channel == null) return;

    _dashboardRealtimeChannel = null;
    unawaited(Supabase.instance.client.removeChannel(channel));
  }

  void _scheduleDashboardRealtimeRefresh() {
    if (_isDisposed || !_hasLoaded) return;

    _dashboardRealtimeDebounce?.cancel();
    _dashboardRealtimeDebounce = Timer(_realtimeRefreshDebounce, () {
      if (_isDisposed) return;

      unawaited(refresh(queueIfLoading: true));
    });
  }

  void _notifyIfAlive() {
    if (!_isDisposed) notifyListeners();
  }

  int _pageCount(int itemCount) {
    if (itemCount == 0) return 1;
    return ((itemCount - 1) ~/ dashboardPageSize) + 1;
  }

  int _clampPage(int page, int itemCount) {
    final maxPage = _pageCount(itemCount) - 1;
    return page.clamp(0, maxPage).toInt();
  }

  void _clampPagination() {
    _productOrdersPage = _clampPage(_productOrdersPage, productOrders.length);
    _reservedExperiencesPage = _clampPage(
      _reservedExperiencesPage,
      reservedExperiences.length,
    );
  }

  List<T> _pageItems<T>(List<T> items, int page) {
    if (items.isEmpty) return <T>[];

    final start = page * dashboardPageSize;
    final end = (start + dashboardPageSize).clamp(0, items.length).toInt();
    return items.sublist(start, end);
  }
}
