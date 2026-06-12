import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/providers/session_provider.dart';
import 'package:aove360/ui/profile/profile_provider.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_data.dart';

void main() {
  group('Isolated critical flows', () {
    test(
      'client product checkout builds Stripe session request and profile refreshes',
      () async {
        final cartItem = productCartItem(
          productModel: product(id: 'aove', price: 50),
          quantity: 2,
        );
        final shopRepo = FakeShopRepository(productCartItems: [cartItem]);
        final shop = ShopProvider(repository: shopRepo)
          ..role = 'cliente'
          ..productCartItems = [cartItem];
        final profileRepo = FakeProfileRepository(
          overview: profileOverview(points: 220),
        );
        final profileProvider = ProfileProvider(repository: profileRepo);
        final session = SessionProvider(
          repository: FakeSessionRepository(
            profileResult: BaseResultSuccess(profile()),
          ),
        );
        await session.initSession();

        final checkout = await shop.createOrder(
          const ShopCheckoutFormData(
            fullName: 'Cliente Demo',
            email: 'cliente@example.com',
            address: 'Calle Demo 1',
            city: 'Caceres',
            postalCode: '10200',
            province: 'Caceres',
            country: 'Espana',
            phoneNumber: '+34600000000',
          ),
        );
        await profileProvider.refreshForSession(session);

        expect(checkout, isA<BaseResultSuccess>());
        expect(shopRepo.lastOrderRequest?.finalPrice, 112);
        expect(shopRepo.lastOrderRequest?.pointsGiven, 112);
        expect(profileProvider.points, 220);
        expect(profileRepo.overviewCalls, 1);
      },
    );

    test(
      'experience checkout respects capacity before creating payment session',
      () async {
        final exp = experience(
          price: 18,
          maxPeople: 8,
          dates: [experienceDate(dateTime: dt(2035, 6, 1, 10))],
        );
        final cartItem = experienceCartItem(
          peopleCount: 5,
          experienceDateId: 'experience-date-id',
          experienceModel: exp,
        );
        final repo = FakeShopRepository(
          experiences: [exp],
          experienceCartItems: [cartItem],
          reservedPeopleByExperienceDate: {'experience-date-id': 4},
        );
        final shop = ShopProvider(repository: repo)
          ..role = 'cliente'
          ..experienceCartItems = [cartItem];

        final checkout = await shop.createExperienceReservation(
          const ShopExperienceCheckoutFormData(
            fullName: 'Cliente Demo',
            email: 'cliente@example.com',
            phoneNumber: '+34600000000',
            notes: '',
          ),
        );

        expect(checkout, isA<BaseResultError>());
        expect(repo.lastReservationRequest, isNull);
        expect(shop.cartError, contains('No quedan plazas'));
      },
    );
  });
}
