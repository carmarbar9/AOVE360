import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/data/models/aggregates/profile_order_detail_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_data.dart';

void main() {
  group('ProfileOrderDetailModel', () {
    test('computes item totals and option summaries', () {
      final detail = orderDetail();
      final item = detail.items.single;

      expect(detail.finalPrice, 54);
      expect(item.totalPrice, 42);
      expect(item.optionsSummary, '1x Picual');
    });

    test(
      'keeps experience reservation metadata separate from shipping fields',
      () {
        final detail = orderDetail(type: ProfileOrderDetailItemType.experience);
        final item = detail.items.single;

        expect(item.type, ProfileOrderDetailItemType.experience);
        expect(item.reservedDate, dt(2026, 6, 1, 10));
        expect(detail.address, isEmpty);
        expect(detail.shippingCost, 12);
      },
    );
  });

  group('AdminDashboardOrderModel', () {
    test('derives status, short ids, item counts and shipping summary', () {
      final order = dashboardOrder(
        id: 'abcdef123456',
        status: AdminDashboardOrderModel.shippedStatus,
      );

      expect(order.isShipped, isTrue);
      expect(order.statusLabel, 'Enviado');
      expect(order.shortId, 'ABCDEF12');
      expect(order.itemCount, 2);
      expect(order.shippingSummary, contains('Calle Demo 1'));
      expect(order.shippingSummary, contains('10200'));
    });

    test(
      'experience reservation short id is stable for compact dashboard cards',
      () {
        final reservation = dashboardReservation();

        expect(reservation.shortId, 'EXPERIEN');
        expect(reservation.peopleCount, 6);
        expect(reservation.finalPrice, 108);
      },
    );
  });
}
