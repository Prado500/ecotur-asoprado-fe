import 'dart:async';

import 'package:ecotur_app/models/tourist_service_model.dart';
import 'package:ecotur_app/view_models/catalog_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';

import 'ui_render_test.mocks.dart';

/// A package as the catalog lists it, with the fields these tests care
/// about. Without [imageUrls] it has no photos; the first one is its main
/// photo.
TouristService packageWith({
  required int id,
  required String category,
  List<String> imageUrls = const [],
}) {
  return TouristService(
    id: id,
    name: 'Paquete $id',
    description: '',
    category: category,
    basePrice: 85000,
    partySize: 4,
    isAvailable: true,
    imageUrls: imageUrls,
  );
}

void main() {
  late MockCatalogService catalogService;
  late CatalogViewModel viewModel;

  /// A day the API could offer; which one does not matter.
  final someDay = DateTime(2027, 1, 15);

  setUp(() {
    catalogService = MockCatalogService();
    viewModel = CatalogViewModel(catalogService);
    // Unless a test says otherwise, every package has a day to book.
    when(
      catalogService.fetchAvailability(any, any, any),
    ).thenAnswer((_) async => [someDay]);
  });

  tearDown(() => viewModel.dispose());

  /// Makes the API list [services].
  void catalogHas(List<TouristService> services) {
    when(catalogService.fetchServices()).thenAnswer((_) async => services);
  }

  group('loadCatalog', () {
    test('shows the packages the API lists and stops loading', () async {
      catalogHas([
        packageWith(id: 1, category: 'agroturismo'),
        packageWith(id: 2, category: 'recreacional'),
      ]);

      await viewModel.loadCatalog();

      expect(viewModel.visibleServices.map((service) => service.id), [1, 2]);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      verify(catalogService.fetchServices()).called(1);
    });

    test('with an empty list it has no packages, no categories and no '
        'error', () async {
      catalogHas([]);

      await viewModel.loadCatalog();

      expect(viewModel.visibleServices, isEmpty);
      expect(viewModel.categories, isEmpty);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      verifyNever(catalogService.fetchAvailability(any, any, any));
    });

    test('when the API fails it exposes the message and stops '
        'loading', () async {
      when(
        catalogService.fetchServices(),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));

      await viewModel.loadCatalog();

      expect(viewModel.errorMessage, 'No pudimos cargar.');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.visibleServices, isEmpty);
    });

    test('trying again after a failure shows the packages and clears the '
        'message', () async {
      when(
        catalogService.fetchServices(),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));
      await viewModel.loadCatalog();
      catalogHas([packageWith(id: 1, category: 'agroturismo')]);

      await viewModel.loadCatalog();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.visibleServices, hasLength(1));
      verify(catalogService.fetchServices()).called(2);
    });
  });

  group('categories', () {
    test('lists only the categories that have a package, each one '
        'once', () async {
      catalogHas([
        packageWith(id: 1, category: 'recreacional'),
        packageWith(id: 2, category: 'agroturismo'),
        packageWith(id: 3, category: 'recreacional'),
      ]);

      await viewModel.loadCatalog();

      expect(viewModel.categories, ['recreacional', 'agroturismo']);
    });

    test('choosing one leaves only its packages, and clearing it brings '
        'them all back', () async {
      catalogHas([
        packageWith(id: 1, category: 'recreacional'),
        packageWith(id: 2, category: 'agroturismo'),
        packageWith(id: 3, category: 'recreacional'),
      ]);
      await viewModel.loadCatalog();
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      viewModel.selectCategory('recreacional');

      expect(viewModel.selectedCategory, 'recreacional');
      expect(viewModel.visibleServices.map((service) => service.id), [1, 3]);
      expect(notifications, 1);

      viewModel.selectCategory(null);

      expect(viewModel.selectedCategory, isNull);
      expect(viewModel.visibleServices, hasLength(3));
      expect(notifications, 2);
    });

    test('a chosen category that no package has any more shows '
        'nothing', () async {
      catalogHas([packageWith(id: 1, category: 'recreacional')]);
      await viewModel.loadCatalog();
      viewModel.selectCategory('recreacional');
      catalogHas([packageWith(id: 2, category: 'agroturismo')]);

      await viewModel.loadCatalog();

      expect(viewModel.visibleServices, isEmpty);
      expect(viewModel.categories, ['agroturismo']);
    });
  });

  group('availability', () {
    test('asks for each package from today to 365 days ahead', () async {
      catalogHas([
        packageWith(id: 1, category: 'agroturismo'),
        packageWith(id: 2, category: 'agroturismo'),
      ]);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      await viewModel.loadCatalog();

      final asked = verify(
        catalogService.fetchAvailability(captureAny, captureAny, captureAny),
      ).captured;
      expect(asked, [
        1,
        today,
        DateTime(today.year, today.month, today.day + 365),
        2,
        today,
        DateTime(today.year, today.month, today.day + 365),
      ]);
    });

    test('marks as coming soon a package whose answer is an empty '
        'list', () async {
      final package = packageWith(id: 1, category: 'agroturismo');
      catalogHas([package]);
      when(
        catalogService.fetchAvailability(1, any, any),
      ).thenAnswer((_) async => []);

      await viewModel.loadCatalog();

      expect(viewModel.isComingSoon(package), isTrue);
    });

    test('does not mark a package that has a day to book', () async {
      final package = packageWith(id: 1, category: 'agroturismo');
      catalogHas([package]);

      await viewModel.loadCatalog();

      expect(viewModel.isComingSoon(package), isFalse);
    });

    test('states nothing about a package whose request fails, and keeps '
        'the list', () async {
      final failing = packageWith(id: 1, category: 'agroturismo');
      final empty = packageWith(id: 2, category: 'agroturismo');
      catalogHas([failing, empty]);
      when(
        catalogService.fetchAvailability(1, any, any),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));
      when(
        catalogService.fetchAvailability(2, any, any),
      ).thenAnswer((_) async => []);

      await viewModel.loadCatalog();

      expect(viewModel.isComingSoon(failing), isFalse);
      expect(viewModel.isComingSoon(empty), isTrue);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.visibleServices, hasLength(2));
    });

    test('shows the list before the availability answers', () async {
      final package = packageWith(id: 1, category: 'agroturismo');
      catalogHas([package]);
      final answer = Completer<List<DateTime>>();
      when(
        catalogService.fetchAvailability(1, any, any),
      ).thenAnswer((_) => answer.future);

      // Completes when the ViewModel tells that it stopped loading.
      final listShown = Completer<void>();
      viewModel.addListener(() {
        if (!viewModel.isLoading && !listShown.isCompleted) {
          listShown.complete();
        }
      });

      final loading = viewModel.loadCatalog();
      await listShown.future;

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.visibleServices, hasLength(1));
      expect(viewModel.isComingSoon(package), isFalse);

      answer.complete([]);
      await loading;

      expect(viewModel.isComingSoon(package), isTrue);
    });

    test('forgets what it marked when the catalog is asked for '
        'again', () async {
      final package = packageWith(id: 1, category: 'agroturismo');
      catalogHas([package]);
      when(
        catalogService.fetchAvailability(1, any, any),
      ).thenAnswer((_) async => []);
      await viewModel.loadCatalog();
      when(
        catalogService.fetchAvailability(1, any, any),
      ).thenAnswer((_) async => [someDay]);

      await viewModel.loadCatalog();

      expect(viewModel.isComingSoon(package), isFalse);
    });
  });

  group('stripPhotoUrls', () {
    test('gives the main photo of each package, in the order of the '
        'API', () async {
      catalogHas([
        packageWith(
          id: 1,
          category: 'recreacional',
          imageUrls: [
            'https://fotos.test/1-a.jpg',
            'https://fotos.test/1-b.jpg',
          ],
        ),
        packageWith(
          id: 2,
          category: 'agroturismo',
          imageUrls: ['https://fotos.test/2-a.jpg'],
        ),
      ]);

      await viewModel.loadCatalog();

      expect(viewModel.stripPhotoUrls, [
        'https://fotos.test/1-a.jpg',
        'https://fotos.test/2-a.jpg',
      ]);
    });

    test('a package without photos adds none', () async {
      catalogHas([
        packageWith(id: 1, category: 'agroturismo'),
        packageWith(
          id: 2,
          category: 'agroturismo',
          imageUrls: ['https://fotos.test/2-a.jpg'],
        ),
        packageWith(id: 3, category: 'agroturismo'),
      ]);

      await viewModel.loadCatalog();

      expect(viewModel.stripPhotoUrls, ['https://fotos.test/2-a.jpg']);
    });

    test('choosing a category does not change them', () async {
      catalogHas([
        packageWith(
          id: 1,
          category: 'recreacional',
          imageUrls: ['https://fotos.test/1-a.jpg'],
        ),
        packageWith(
          id: 2,
          category: 'agroturismo',
          imageUrls: ['https://fotos.test/2-a.jpg'],
        ),
      ]);
      await viewModel.loadCatalog();

      viewModel.selectCategory('agroturismo');

      expect(viewModel.visibleServices.map((service) => service.id), [2]);
      expect(viewModel.stripPhotoUrls, [
        'https://fotos.test/1-a.jpg',
        'https://fotos.test/2-a.jpg',
      ]);
    });

    test('has none when the catalog is empty', () async {
      catalogHas([]);

      await viewModel.loadCatalog();

      expect(viewModel.stripPhotoUrls, isEmpty);
    });

    test('has none after the API fails, not even those of an earlier '
        'load', () async {
      catalogHas([
        packageWith(
          id: 1,
          category: 'agroturismo',
          imageUrls: ['https://fotos.test/1-a.jpg'],
        ),
      ]);
      await viewModel.loadCatalog();
      when(
        catalogService.fetchServices(),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));

      await viewModel.loadCatalog();

      expect(viewModel.stripPhotoUrls, isEmpty);
    });
  });
}
