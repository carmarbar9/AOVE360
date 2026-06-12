import 'dart:typed_data';

import 'package:aove360/data/models/entities/experience_image_upload_model.dart';
import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/ui/shop/shop_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_data.dart';

void main() {
  group('ShopProvider products and checkout', () {
    test(
      'sorts products by fixed type order, price desc and creation desc',
      () async {
        final repo = FakeShopRepository(
          products: [
            product(id: 'unknown-a', type: 'Z Especial', price: 5),
            product(id: 'latas', type: 'Latas', price: 6),
            product(id: 'botellas-cheap', type: 'Botellas', price: 10),
            product(
              id: 'botellas-expensive',
              type: 'Botellas',
              price: 20,
              createdAt: dt(2026, 5, 3),
            ),
            product(id: 'unknown-b', type: 'A Especial', price: 50),
          ],
        );
        final provider = ShopProvider(repository: repo)..role = 'cliente';

        await provider.loadProducts();

        expect(provider.products.map((item) => item.id), [
          'botellas-expensive',
          'botellas-cheap',
          'latas',
          'unknown-b',
          'unknown-a',
        ]);
        expect(provider.productTypes, [
          'Botellas',
          'Latas',
          'Estuches de botellas',
          'Estuches de latas',
          'A Especial',
          'Z Especial',
        ]);
      },
    );

    test('calculates shipping, discount bonus and points from cart state', () {
      final provider = ShopProvider()
        ..role = 'cliente'
        ..availableDiscountBonuses = 1
        ..productCartItems = [
          productCartItem(
            id: 'small-order',
            productModel: product(price: 80),
            quantity: 2,
          ),
        ];

      provider.setUseDiscountBonus(true);

      expect(provider.subtotal, 160);
      expect(provider.hasShippingCost, isTrue);
      expect(provider.currentShippingCost, 12);
      expect(provider.discountAmount, 16);
      expect(provider.finalPrice, 156);
      expect(provider.pointsToEarn, 156);

      provider.productCartItems = [
        productCartItem(
          id: 'free-shipping-order',
          productModel: product(price: 90),
          quantity: 2,
        ),
      ];

      expect(provider.currentShippingCost, 0);
      expect(provider.finalPrice, 162);
    });

    test(
      'blocks admin cart mutations and invalid configurable selections',
      () async {
        final configurable = product(
          isConfigurable: true,
          configurationSlots: 3,
          varieties: [
            variety(id: 'picual', name: 'Picual'),
            variety(id: 'arbequina', name: 'Arbequina'),
          ],
        );
        final repo = FakeShopRepository();
        final provider = ShopProvider(repository: repo)..role = 'cliente';

        final missingSlots = await provider.addProductToCart(
          configurable,
          selectedVarietyQuantities: {'picual': 1},
        );

        expect(missingSlots, isA<BaseResultError<void>>());
        expect(repo.addProductCalls, 0);

        provider.role = 'admin';
        final adminResult = await provider.addProductToCart(product());

        expect(adminResult, isA<BaseResultError<void>>());
        expect(repo.addProductCalls, 0);
      },
    );

    test(
      'creates order with refreshed cart totals and validated form data',
      () async {
        final cartItem = productCartItem(
          productModel: product(price: 90),
          quantity: 2,
        );
        final repo = FakeShopRepository(
          productCartItems: [cartItem],
          availableDiscountBonuses: 1,
        );
        final provider = ShopProvider(repository: repo)
          ..role = 'cliente'
          ..productCartItems = [cartItem]
          ..availableDiscountBonuses = 1;
        provider.setUseDiscountBonus(true);

        final result = await provider.createOrder(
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

        expect(result, isA<BaseResultSuccess>());
        expect(repo.lastOrderRequest, isNotNull);
        expect(repo.lastOrderRequest!.subtotal, 180);
        expect(repo.lastOrderRequest!.shippingCost, 0);
        expect(repo.lastOrderRequest!.discountAmount, 18);
        expect(repo.lastOrderRequest!.finalPrice, 162);
        expect(repo.lastOrderRequest!.useDiscountBonus, isTrue);
        expect(provider.isCreatingOrder, isFalse);
      },
    );

    test(
      'rejects checkout when refreshed cart contains unavailable product',
      () async {
        final repo = FakeShopRepository(
          productCartItems: [
            productCartItem(productModel: product(available: false)),
          ],
        );
        final provider = ShopProvider(repository: repo)
          ..role = 'cliente'
          ..productCartItems = [productCartItem()];

        final result = await provider.createOrder(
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

        expect(result, isA<BaseResultError>());
        expect(repo.lastOrderRequest, isNull);
        expect(provider.cartError, contains('no'));
      },
    );
  });

  group('ShopProvider experiences', () {
    test('enforces min, max, reserved people and in-cart people for dates', () {
      final exp = experience(
        minPeople: 3,
        maxPeople: 20,
        dates: [experienceDate(dateTime: dt(2035, 6, 1, 10))],
      );
      final provider = ShopProvider()
        ..role = 'cliente'
        ..reservedPeopleByExperienceDate = {'experience-date-id': 8}
        ..experienceCartItems = [
          experienceCartItem(
            id: 'existing-cart',
            experienceDateId: 'experience-date-id',
            peopleCount: 2,
            experienceModel: exp,
          ),
        ];

      expect(provider.effectiveExperienceMinPeople(exp), 3);
      expect(provider.effectiveExperienceMaxPeople(exp), 20);
      expect(
        provider.maxSelectablePeopleForDate(
          experience: exp,
          experienceDateId: 'experience-date-id',
        ),
        10,
      );
      expect(
        provider.selectablePeopleCounts(
          experience: exp,
          experienceDateId: 'experience-date-id',
        ),
        [3, 4, 5, 6, 7, 8, 9, 10],
      );
      expect(
        provider.validateExperienceSelection(
          experience: exp,
          experienceDateId: 'experience-date-id',
          peopleCount: 11,
        ),
        contains('Solo quedan 10'),
      );
    });

    test(
      'creates experience reservation without shipping and with bonus math',
      () async {
        final exp = experience(
          price: 20,
          dates: [experienceDate(dateTime: dt(2035, 6, 1, 10))],
        );
        final cartItem = experienceCartItem(
          experienceDateId: 'experience-date-id',
          peopleCount: 5,
          experienceModel: exp,
        );
        final repo = FakeShopRepository(
          experiences: [exp],
          experienceCartItems: [cartItem],
          availableDiscountBonuses: 1,
        );
        final provider = ShopProvider(repository: repo)
          ..role = 'cliente'
          ..experienceCartItems = [cartItem]
          ..availableDiscountBonuses = 1;
        provider.setUseDiscountBonus(true);

        final result = await provider.createExperienceReservation(
          const ShopExperienceCheckoutFormData(
            fullName: 'Cliente Demo',
            email: 'cliente@example.com',
            phoneNumber: '+34600000000',
            notes: 'Sin alergias',
          ),
        );

        expect(result, isA<BaseResultSuccess>());
        expect(repo.lastReservationRequest, isNotNull);
        expect(repo.lastReservationRequest!.subtotal, 100);
        expect(repo.lastReservationRequest!.discountAmount, 10);
        expect(repo.lastReservationRequest!.finalPrice, 90);
        expect(repo.lastReservationRequest!.pointsGiven, 90);
      },
    );

    test(
      'validates admin experience creation data before repository calls',
      () async {
        final repo = FakeShopRepository();
        final provider = ShopProvider(repository: repo)..role = 'admin';

        final invalidMaps = await provider.createExperience(
          name: 'Visita',
          description: 'Descripción',
          location: 'https://example.com/not-maps',
          durationMinutes: 60,
          price: 18,
          minPeople: 5,
          maxPeople: 15,
          images: [
            ExperienceImageUploadModel(
              bytes: Uint8List.fromList([1]),
              fileName: 'photo.jpg',
            ),
          ],
          dates: [dt(2026, 6, 1, 10)],
        );

        expect(invalidMaps, isA<BaseResultError<void>>());
        expect(repo.experiences, isEmpty);
      },
    );
  });
}
