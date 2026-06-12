import 'package:aove360/data/models/entities/experience_model.dart';
import 'package:aove360/data/models/entities/product_cart_item_model.dart';
import 'package:aove360/data/models/entities/product_model.dart';
import 'package:aove360/data/models/entities/story_media_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Product and cart models', () {
    test(
      'parses varieties, localizes dynamic fields and keeps only available varieties',
      () {
        final product = ProductModel.fromJson({
          'id': 'product-id',
          'created_at': '2026-05-13T09:00:00Z',
          'name': 'AOVE Premium',
          'description': 'Aceite intenso',
          'description_en': 'Intense oil',
          'price': '12.50',
          'image_url': 'https://example.com/aove.jpg',
          'type': 'Botellas',
          'type_en': 'Bottles',
          'available': true,
          'is_configurable': true,
          'configuration_slots': '3',
          'product_varieties': [
            {
              'id': 'arbequina',
              'product_id': 'product-id',
              'created_at': '2026-05-13T09:10:00Z',
              'name': 'Arbequina',
              'available': false,
              'sort_order': 2,
            },
            {
              'id': 'picual',
              'product_id': 'product-id',
              'created_at': '2026-05-13T09:10:00Z',
              'name': 'Picual',
              'available': true,
              'sort_order': 1,
            },
          ],
        });

        expect(product.price, 12.5);
        expect(product.configurationSlots, 3);
        expect(product.varieties.map((item) => item.id), [
          'picual',
          'arbequina',
        ]);
        expect(product.availableVarieties.single.name, 'Picual');
        expect(product.localizedDescription(true), 'Intense oil');
        expect(product.localizedType(true), 'Bottles');
      },
    );

    test('parses cart options and computes totals and summaries', () {
      final item = ProductCartItemModel.fromJson({
        'id': 'cart-item-id',
        'created_at': '2026-05-13T10:00:00Z',
        'user_id': 'user-id',
        'quantity': '2',
        'products': {
          'id': 'product-id',
          'created_at': '2026-05-13T09:00:00Z',
          'name': 'AOVE Premium',
          'description': 'Aceite',
          'price': 10,
          'image_url': 'https://example.com/aove.jpg',
          'type': 'Botellas',
        },
        'product_cart_item_options': [
          {
            'id': 'option-id',
            'product_cart_item_id': 'cart-item-id',
            'variety_id': 'picual',
            'variety_name': 'Picual',
            'quantity': '2',
          },
        ],
      });

      expect(item.totalPrice, 20);
      expect(item.options.single.quantity, 2);
      expect(item.configurationSummary, '2x Picual');
    });
  });

  group('Experience and story models', () {
    test('parses experience media and dates in deterministic order', () {
      final experience = ExperienceModel.fromJson({
        'id': 'experience-id',
        'created_at': '2026-05-01T09:00:00Z',
        'name': 'Almazara',
        'description': 'Visita',
        'description_en': 'Visit',
        'price': 18,
        'image_url': 'https://example.com/legacy.jpg',
        'location': 'https://maps.app.goo.gl/test',
        'min_people': '5',
        'max_people': '15',
        'duration_minutes': '90',
        'experience_media': [
          {
            'id': 'media-2',
            'experience_id': 'experience-id',
            'created_at': '2026-05-01T09:00:00Z',
            'url': 'https://example.com/2.jpg',
            'sort_order': 2,
          },
          {
            'id': 'media-1',
            'experience_id': 'experience-id',
            'created_at': '2026-05-01T09:00:00Z',
            'url': 'https://example.com/1.jpg',
            'sort_order': 1,
          },
        ],
        'experience_dates': [
          {
            'id': 'date-2',
            'experience_id': 'experience-id',
            'date_time': '2026-06-01T12:00:00',
          },
          {
            'id': 'date-1',
            'experience_id': 'experience-id',
            'date_time': '2026-06-01T10:00:00',
          },
        ],
      });

      expect(experience.durationMinutes, 90);
      expect(experience.imageUrls, [
        'https://example.com/1.jpg',
        'https://example.com/2.jpg',
      ]);
      expect(experience.dates.map((item) => item.id), ['date-1', 'date-2']);
      expect(experience.localizedDisplayTitle(true), 'Guided Tour Almazara');
    });

    test(
      'falls back to legacy image and maps unknown story media types safely',
      () {
        final experience = ExperienceModel.fromJson({
          'id': 'experience-id',
          'created_at': '2026-05-01T09:00:00Z',
          'name': 'Almazara',
          'description': 'Visita',
          'price': 18,
          'image_url': 'https://example.com/legacy.jpg',
          'location': 'https://maps.app.goo.gl/test',
        });

        final media = StoryMediaModel.fromJson({
          'id': 'media-id',
          'story_id': 'story-id',
          'url': 'https://example.com/file.bin',
          'type': 'document',
          'order': '3',
          'created_at': '2026-05-01T09:00:00Z',
        });

        expect(experience.media.single.id, startsWith('legacy-image'));
        expect(experience.imageUrls, ['https://example.com/legacy.jpg']);
        expect(media.type, StoryMediaType.unknown);
        expect(media.order, 3);
      },
    );
  });
}
