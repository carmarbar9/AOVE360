import 'dart:typed_data';

import 'package:aove360/data/network/base_result.dart';
import 'package:aove360/ui/academy/academy_provider.dart';
import 'package:aove360/ui/home/home_provider.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_repositories.dart';
import '../helpers/test_data.dart';

void main() {
  group('HomeProvider', () {
    test('loads story and awards through isolated repositories', () async {
      final provider = HomeProvider(
        storyRepository: FakeStoryRepository(currentStory: story()),
        awardRepository: FakeAwardRepository(awards: [award(year: 2025)]),
      );

      await provider.loadStory();
      provider.setHomeTab(HomeTab.awards);
      await provider.loadAwards();

      expect(provider.story?.localizedContent(true), 'Story');
      expect(provider.awards.single.year, 2025);
      expect(provider.storyError, isNull);
      expect(provider.awardsError, isNull);
    });

    test(
      'blocks client story edits and validates empty admin content',
      () async {
        final provider =
            HomeProvider(
                storyRepository: FakeStoryRepository(currentStory: story()),
              )
              ..role = 'cliente'
              ..story = story();

        final clientResult = await provider.updateStoryContent(
          'Nueva historia',
        );

        expect(clientResult, isA<BaseResultError<void>>());

        provider.role = 'admin';
        final emptyResult = await provider.updateStoryContent('   ');

        expect(emptyResult, isA<BaseResultError<void>>());
      },
    );

    test('validates award year and image requirements before saving', () async {
      final provider = HomeProvider(awardRepository: FakeAwardRepository())
        ..role = 'admin';

      final invalidYear = await provider.createAward(
        title: 'Premio',
        description: 'Descripción',
        year: 1800,
        awardImageBytes: Uint8List.fromList([1]),
        awardImageFileName: 'award.jpg',
        productImageBytes: Uint8List.fromList([1]),
        productImageFileName: 'product.jpg',
      );

      final missingImages = await provider.createAward(
        title: 'Premio',
        description: 'Descripción',
        year: 2024,
        awardImageBytes: Uint8List(0),
        awardImageFileName: 'award.jpg',
        productImageBytes: Uint8List.fromList([1]),
        productImageFileName: 'product.jpg',
      );

      expect(invalidYear, isA<BaseResultError<void>>());
      expect(missingImages, isA<BaseResultError<void>>());
    });
  });

  group('AcademyProvider', () {
    test('loads recipes and sorts newly created recipes first', () async {
      final repo = FakeRecipeRepository(
        recipes: [recipe(id: 'old', createdAt: dt(2026, 1, 1))],
      );
      final provider = AcademyProvider(recipeRepository: repo)..role = 'admin';

      await provider.loadRecipes();
      final result = await provider.createRecipe(
        title: 'Nueva receta',
        description: 'Descripción',
        oilRecommendation: 'Picual',
        ingredients: 'Ingredientes',
        preparation: 'Preparación',
        imageBytes: Uint8List.fromList([1]),
        imageFileName: 'recipe.jpg',
      );

      expect(result, isA<BaseResultSuccess<void>>());
      expect(provider.recipes.first.id, 'created-recipe-id');
      expect(provider.recipes, hasLength(2));
    });

    test(
      'blocks client recipe CRUD and validates required recipe fields',
      () async {
        final provider = AcademyProvider(
          recipeRepository: FakeRecipeRepository(),
        )..role = 'cliente';

        final denied = await provider.createRecipe(
          title: 'Receta',
          description: 'Descripción',
          oilRecommendation: 'Picual',
          ingredients: 'Ingredientes',
          preparation: 'Preparación',
          imageBytes: Uint8List.fromList([1]),
          imageFileName: 'recipe.jpg',
        );

        provider.role = 'admin';
        final invalid = await provider.createRecipe(
          title: ' ',
          description: 'Descripción',
          oilRecommendation: 'Picual',
          ingredients: 'Ingredientes',
          preparation: 'Preparación',
          imageBytes: Uint8List.fromList([1]),
          imageFileName: 'recipe.jpg',
        );

        expect(denied, isA<BaseResultError<void>>());
        expect(invalid, isA<BaseResultError<void>>());
      },
    );
  });
}
