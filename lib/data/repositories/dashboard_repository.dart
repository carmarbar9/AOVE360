import 'package:aove360/data/dao/admin_dashboard_dao.dart';
import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/network/base_result.dart';

class DashboardRepository {
  DashboardRepository({AdminDashboardDao? adminDashboardDao})
    : _adminDashboardDao = adminDashboardDao;

  AdminDashboardDao? _adminDashboardDao;

  AdminDashboardDao get _dashboard =>
      _adminDashboardDao ??= AdminDashboardDao();

  Future<BaseResult<List<AdminDashboardOrderModel>>> getOrders() {
    return _dashboard.getOrders();
  }

  Future<BaseResult<List<AdminDashboardExperienceReservationModel>>>
  getExperienceReservations() {
    return _dashboard.getExperienceReservations();
  }

  Future<BaseResult<AdminDashboardOrderModel>> markOrderAsShipped(
    String orderId,
  ) {
    return _dashboard.markOrderAsShipped(orderId);
  }

  Future<BaseResult<ProfileOrderDetailModel>> getOrderDetail(String orderId) {
    return _dashboard.getOrderDetail(orderId);
  }
}
