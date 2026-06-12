import 'package:aove360/data/dao/profile_overview_dao.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:aove360/data/models/aggregates/profile_overview_model.dart';
import 'package:aove360/data/network/base_result.dart';

class ProfileRepository {
  ProfileRepository({ProfileOverviewDao? profileOverviewDao})
    : _profileOverviewDao = profileOverviewDao;

  ProfileOverviewDao? _profileOverviewDao;

  ProfileOverviewDao get _overview =>
      _profileOverviewDao ??= ProfileOverviewDao();

  Future<BaseResult<ProfileOverviewModel>> getCurrentOverview() {
    return _overview.getCurrentOverview();
  }

  Future<BaseResult<ProfileOrderDetailModel>> getOrderDetail(String orderId) {
    return _overview.getOrderDetail(orderId);
  }
}
