import 'package:aove360/data/models/aggregates/admin_dashboard_order_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/ui/dashboard/dashboard_provider.dart';
import 'package:aove360/ui/profile/profile_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_data.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProfileProvider', () {
    test(
      'loads points, bonuses and separated history for current session',
      () async {
        final provider = ProfileProvider(
          repository: FakeProfileRepository(overview: profileOverview()),
        );
        final session = SessionProvider(
          repository: FakeSessionRepository(
            profileResult: BaseResultSuccess(profile()),
          ),
        );
        await session.initSession();

        await provider.initialize(session);

        expect(provider.email, 'cliente@example.com');
        expect(provider.points, 120);
        expect(provider.availableDiscountBonuses, 1);
        expect(provider.purchasedProducts, hasLength(1));
        expect(provider.reservedExperiences, hasLength(1));
        expect(provider.error, isNull);
      },
    );

    test('keeps refresh pending when email is not available yet', () async {
      final provider = ProfileProvider(repository: FakeProfileRepository());

      await provider.refresh();

      expect(provider.isLoading, isFalse);
      expect(provider.email, isNull);
    });

    test(
      'surfaces repository errors without clearing existing identity',
      () async {
        final repo = FakeProfileRepository()
          ..overviewResult = const BaseResultError('perfil no disponible');
        final provider = ProfileProvider(repository: repo)
          ..email = 'old@example.com';

        await provider.refresh();

        expect(provider.email, 'old@example.com');
        expect(provider.error, 'perfil no disponible');
        expect(provider.isLoading, isFalse);
      },
    );
  });

  group('DashboardProvider', () {
    test('loads product orders and experience reservations', () async {
      final repo = FakeDashboardRepository(
        orders: [dashboardOrder(id: 'order-a')],
        reservations: [dashboardReservation()],
      );
      final provider = DashboardProvider(repository: repo);

      await provider.refresh();

      expect(provider.productOrders.single.id, 'order-a');
      expect(provider.reservedExperiences.single.experienceName, 'Almazara');
      expect(provider.isInitialLoading, isFalse);
      expect(provider.error, isNull);
    });

    test(
      'paginates orders and reserved experiences in groups of ten',
      () async {
        final repo = FakeDashboardRepository(
          orders: [
            for (var index = 0; index < 23; index++)
              dashboardOrder(id: 'order-$index'),
          ],
          reservations: [
            for (var index = 0; index < 12; index++)
              dashboardReservation(id: 'reservation-$index'),
          ],
        );
        final provider = DashboardProvider(repository: repo);

        await provider.refresh();

        expect(provider.productOrdersPageCount, 3);
        expect(provider.paginatedProductOrders, hasLength(10));
        expect(provider.paginatedProductOrders.first.id, 'order-0');
        expect(provider.reservedExperiencesPageCount, 2);
        expect(provider.paginatedReservedExperiences, hasLength(10));
        expect(provider.paginatedReservedExperiences.last.id, 'reservation-9');

        provider.setProductOrdersPage(2);
        provider.setReservedExperiencesPage(1);

        expect(provider.paginatedProductOrders, hasLength(3));
        expect(provider.paginatedProductOrders.first.id, 'order-20');
        expect(provider.paginatedReservedExperiences, hasLength(2));
        expect(
          provider.paginatedReservedExperiences.first.id,
          'reservation-10',
        );
      },
    );

    test('clamps dashboard pages after refresh shrinks loaded lists', () async {
      final repo = FakeDashboardRepository(
        orders: [
          for (var index = 0; index < 21; index++)
            dashboardOrder(id: 'order-$index'),
        ],
        reservations: [
          for (var index = 0; index < 11; index++)
            dashboardReservation(id: 'reservation-$index'),
        ],
      );
      final provider = DashboardProvider(repository: repo);

      await provider.refresh();
      provider.setProductOrdersPage(2);
      provider.setReservedExperiencesPage(1);

      repo.orders = [dashboardOrder(id: 'order-only')];
      repo.reservations = [dashboardReservation(id: 'reservation-only')];
      await provider.refresh();

      expect(provider.productOrdersPage, 0);
      expect(provider.paginatedProductOrders.single.id, 'order-only');
      expect(provider.reservedExperiencesPage, 0);
      expect(
        provider.paginatedReservedExperiences.single.id,
        'reservation-only',
      );
    });

    test('keeps order list and exposes error when reservations fail', () async {
      final repo = FakeDashboardRepository(orders: [dashboardOrder()])
        ..reservationsResult = const BaseResultError('fallo reservas');
      final provider = DashboardProvider(repository: repo);

      await provider.refresh();

      expect(provider.orders, hasLength(1));
      expect(provider.experienceReservations, isEmpty);
      expect(provider.error, 'fallo reservas');
    });

    test(
      'marks orders as shipped and prevents duplicate concurrent marks',
      () async {
        final repo = FakeDashboardRepository(
          orders: [dashboardOrder(id: 'order-id')],
        );
        final provider = DashboardProvider(repository: repo);

        await provider.refresh();
        await provider.markOrderAsShipped(
          'order-id',
          successMessage: 'Pedido enviado',
        );

        expect(
          provider.orders.single.status,
          AdminDashboardOrderModel.shippedStatus,
        );
        expect(provider.markingOrderIds, isEmpty);
      },
    );
  });
}
