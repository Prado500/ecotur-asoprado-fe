import 'dart:async';

import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/models/tourist_service_model.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/utils/labels.dart';
import 'package:ecotur_app/view_models/catalog_viewmodel.dart';
import 'package:ecotur_app/view_models/details_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_viewmodel_test.dart' show packageWith;
import 'session_service_test.dart' show tokenWith;
import 'ui_render_test.mocks.dart';

/// A package as the catalog lists it; these tests only care about its [id].
TouristService package(int id) => packageWith(id: id, category: 'agroturismo');

void main() {
  /// The id of the package the page is about.
  const packageId = 8;

  late MockCatalogService catalogService;

  /// Two days the API could offer, and one it does not.
  final offeredDay = DateTime(2027, 1, 15);
  final laterOfferedDay = DateTime(2027, 2, 3);
  final otherDay = DateTime(2027, 1, 16);

  setUp(() {
    catalogService = MockCatalogService();
    // Unless a test says otherwise, the package has two days to book.
    when(
      catalogService.fetchAvailability(any, any, any),
    ).thenAnswer((_) async => [offeredDay, laterOfferedDay]);
    when(catalogService.reportView(any)).thenAnswer((_) async {});
  });

  /// Makes the API list [services].
  void catalogHas(List<TouristService> services) {
    when(catalogService.fetchServices()).thenAnswer((_) async => services);
  }

  /// The ViewModel of a page opened by its address: nobody hands it the
  /// package.
  DetailsViewModel openedByAddress() {
    final viewModel = DetailsViewModel(catalogService, serviceId: packageId);
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  /// The ViewModel of a page opened from a card, which hands the package
  /// over.
  DetailsViewModel openedFromCard() {
    final viewModel = DetailsViewModel(
      catalogService,
      serviceId: packageId,
      service: package(packageId),
    );
    addTearDown(viewModel.dispose);
    return viewModel;
  }

  group('opened by its address', () {
    test('finds the package in the catalog and stops loading', () async {
      catalogHas([package(3), package(packageId)]);
      final viewModel = openedByAddress();

      await viewModel.load();

      expect(viewModel.service?.id, packageId);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.isUnavailable, isFalse);
      expect(viewModel.errorMessage, isNull);
      verify(catalogService.fetchServices()).called(1);
    });

    test('says the package is not available when the catalog does not '
        'list its id, and asks for no days', () async {
      catalogHas([package(3)]);
      final viewModel = openedByAddress();

      await viewModel.load();

      expect(viewModel.service, isNull);
      expect(viewModel.isUnavailable, isTrue);
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      verifyNever(catalogService.fetchAvailability(any, any, any));
    });

    test('says the package is not available when the catalog is '
        'empty', () async {
      catalogHas([]);
      final viewModel = openedByAddress();

      await viewModel.load();

      expect(viewModel.isUnavailable, isTrue);
      expect(viewModel.errorMessage, isNull);
    });

    test('when the API fails it exposes the message, stops loading and '
        'does not say the package is unavailable', () async {
      when(
        catalogService.fetchServices(),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));
      final viewModel = openedByAddress();

      await viewModel.load();

      expect(viewModel.errorMessage, 'No pudimos cargar.');
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.isUnavailable, isFalse);
      expect(viewModel.service, isNull);
    });

    test('trying again after a failure brings the package and clears the '
        'message', () async {
      when(
        catalogService.fetchServices(),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));
      final viewModel = openedByAddress();
      await viewModel.load();
      catalogHas([package(packageId)]);

      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.service?.id, packageId);
      expect(viewModel.availableDays, [offeredDay, laterOfferedDay]);
      verify(catalogService.fetchServices()).called(2);
    });
  });

  group('opened from a card', () {
    test('uses the package it is handed and does not ask for the '
        'catalog', () async {
      final viewModel = openedFromCard();

      await viewModel.load();

      expect(viewModel.service?.id, packageId);
      expect(viewModel.isUnavailable, isFalse);
      verifyNever(catalogService.fetchServices());
    });

    test('leaves out a package with another id and looks for its own in '
        'the catalog', () async {
      catalogHas([package(packageId)]);
      final viewModel = DetailsViewModel(
        catalogService,
        serviceId: packageId,
        service: package(3),
      );
      addTearDown(viewModel.dispose);

      expect(viewModel.service, isNull);

      await viewModel.load();

      expect(viewModel.service?.id, packageId);
      verify(catalogService.fetchServices()).called(1);
    });
  });

  group('availability', () {
    test('asks for the days of its package from today to as far as the '
        'API answers about', () async {
      final viewModel = openedFromCard();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final lastDay = DateTime(
        today.year,
        today.month,
        today.day + CatalogViewModel.availabilityHorizonDays,
      );

      await viewModel.load();

      verify(
        catalogService.fetchAvailability(packageId, today, lastDay),
      ).called(1);
      expect(viewModel.firstDay, today);
      expect(viewModel.lastDay, lastDay);
    });

    test('with days it offers them from the earliest and is not coming '
        'soon', () async {
      when(
        catalogService.fetchAvailability(any, any, any),
      ).thenAnswer((_) async => [laterOfferedDay, offeredDay]);
      final viewModel = openedFromCard();

      await viewModel.load();

      expect(viewModel.availableDays, [offeredDay, laterOfferedDay]);
      expect(viewModel.isBookable(offeredDay), isTrue);
      expect(viewModel.isBookable(otherDay), isFalse);
      expect(viewModel.isComingSoon, isFalse);
      expect(viewModel.isLoadingDays, isFalse);
      expect(viewModel.daysErrorMessage, isNull);
    });

    test('with an empty answer it is coming soon and nothing can be '
        'booked', () async {
      when(
        catalogService.fetchAvailability(any, any, any),
      ).thenAnswer((_) async => []);
      final viewModel = openedFromCard();

      await viewModel.load();

      expect(viewModel.isComingSoon, isTrue);
      expect(viewModel.availableDays, isEmpty);
      expect(viewModel.canBook, isFalse);
      expect(viewModel.daysErrorMessage, isNull);
    });

    test('when asking for the days fails it exposes the message, is not '
        'coming soon and keeps the package', () async {
      when(
        catalogService.fetchAvailability(any, any, any),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));
      final viewModel = openedFromCard();

      await viewModel.load();

      expect(viewModel.daysErrorMessage, 'No pudimos cargar.');
      expect(viewModel.isComingSoon, isFalse);
      expect(viewModel.isLoadingDays, isFalse);
      expect(viewModel.service?.id, packageId);
      expect(viewModel.errorMessage, isNull);
    });

    test('asking again after a failure brings the days and clears the '
        'message', () async {
      when(
        catalogService.fetchAvailability(any, any, any),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));
      final viewModel = openedFromCard();
      await viewModel.load();
      when(
        catalogService.fetchAvailability(any, any, any),
      ).thenAnswer((_) async => [offeredDay]);

      await viewModel.loadAvailability();

      expect(viewModel.daysErrorMessage, isNull);
      expect(viewModel.availableDays, [offeredDay]);
    });
  });

  group('selectDay', () {
    test('keeps a day the API offers, enables the booking and tells the '
        'page once', () async {
      final viewModel = openedFromCard();
      await viewModel.load();
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      viewModel.selectDay(offeredDay);

      expect(viewModel.selectedDay, offeredDay);
      expect(viewModel.canBook, isTrue);
      expect(notifications, 1);
    });

    test('changes nothing with a day the API does not offer', () async {
      final viewModel = openedFromCard();
      await viewModel.load();
      viewModel.selectDay(offeredDay);
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      viewModel.selectDay(otherDay);

      expect(viewModel.selectedDay, offeredDay);
      expect(notifications, 0);
    });

    test('chooses nothing with a day the API does not offer when none was '
        'chosen', () async {
      final viewModel = openedFromCard();
      await viewModel.load();

      viewModel.selectDay(otherDay);

      expect(viewModel.selectedDay, isNull);
      expect(viewModel.canBook, isFalse);
    });

    test('forgets the chosen day when the days are asked for '
        'again', () async {
      final viewModel = openedFromCard();
      await viewModel.load();
      viewModel.selectDay(offeredDay);

      await viewModel.loadAvailability();

      expect(viewModel.selectedDay, isNull);
      expect(viewModel.canBook, isFalse);
    });
  });

  // The session is not doubled: a double would not tell its listeners, and
  // passing its changes on is half of what is tested here. It is a real one
  // of its own, on the in-memory storage shared_preferences gives to tests.
  // The rule is the one the page hands over, a pure function.
  group('bookingAccess', () {
    late SessionService session;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      session = SessionService();
    });

    /// The ViewModel of the page that books: it is handed the session and
    /// the rule that guards the address of the confirmation.
    DetailsViewModel ofThePageThatBooks() {
      final viewModel = DetailsViewModel(
        catalogService,
        serviceId: packageId,
        service: package(packageId),
        session: session,
        allowsBooking: AppRoutes.allowsBooking,
      );
      addTearDown(viewModel.dispose);
      return viewModel;
    }

    test('a visitor has to sign in first', () {
      expect(ofThePageThatBooks().bookingAccess, BookingAccess.signInNeeded);
    });

    test('a signed-in tourist may book', () async {
      await session.establishSession(tokenWith({'role': 'tourist'}));

      expect(ofThePageThatBooks().bookingAccess, BookingAccess.granted);
    });

    test('an administrator may not book', () async {
      await session.establishSession(tokenWith({'role': 'admin'}));

      expect(ofThePageThatBooks().bookingAccess, BookingAccess.denied);
    });

    test('a superadministrator may not book', () async {
      await session.establishSession(tokenWith({'role': 'superadmin'}));

      expect(ofThePageThatBooks().bookingAccess, BookingAccess.denied);
    });

    test('when someone signs in on an open page it tells the page once and '
        'answers for the new session', () async {
      final viewModel = ofThePageThatBooks();
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      await session.establishSession(tokenWith({'role': 'admin'}));

      expect(viewModel.bookingAccess, BookingAccess.denied);
      expect(notifications, 1);
    });

    test('when the API stops accepting the session of a tourist it tells '
        'the page once and asks to sign in again', () async {
      await session.establishSession(tokenWith({'role': 'tourist'}));
      final viewModel = ofThePageThatBooks();
      var notifications = 0;
      viewModel.addListener(() => notifications++);

      await session.expire();

      expect(viewModel.bookingAccess, BookingAccess.signInNeeded);
      expect(notifications, 1);
    });

    // Here the session is a double: what is asserted is what the ViewModel
    // asks of it, which the real one does not let a test see.
    test('stops listening to the session when the page is closed', () {
      final watchedSession = MockSessionService();
      final viewModel = DetailsViewModel(
        catalogService,
        serviceId: packageId,
        session: watchedSession,
        allowsBooking: AppRoutes.allowsBooking,
      );
      final listener = verify(
        watchedSession.addListener(captureAny),
      ).captured.single;

      viewModel.dispose();

      verify(watchedSession.removeListener(listener)).called(1);
    });

    test('without the rule nobody may book, not even a signed-in '
        'tourist', () async {
      await session.establishSession(tokenWith({'role': 'tourist'}));
      final viewModel = DetailsViewModel(
        catalogService,
        serviceId: packageId,
        session: session,
      );
      addTearDown(viewModel.dispose);

      expect(viewModel.bookingAccess, BookingAccess.denied);
    });

    test('without a session nobody is known to be signed in', () {
      expect(openedFromCard().bookingAccess, BookingAccess.signInNeeded);
    });
  });

  // As in the group before, the session is a real one of its own.
  group('the view of the package', () {
    late SessionService session;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      session = SessionService();
    });

    /// The ViewModel of the page of the package, opened by its address by
    /// whoever [session] says is signed in.
    DetailsViewModel ofThePage() {
      final viewModel = DetailsViewModel(
        catalogService,
        serviceId: packageId,
        session: session,
        allowsBooking: AppRoutes.allowsBooking,
      );
      addTearDown(viewModel.dispose);
      return viewModel;
    }

    test('is told once for a visitor, also when the page loads '
        'again', () async {
      catalogHas([package(packageId)]);
      final viewModel = ofThePage();

      await viewModel.load();
      await viewModel.load();
      await viewModel.loadAvailability();

      verify(catalogService.reportView(packageId)).called(1);
    });

    test('is told once for a tourist who is signed in', () async {
      await session.establishSession(tokenWith({'role': 'tourist'}));
      catalogHas([package(packageId)]);

      await ofThePage().load();

      verify(catalogService.reportView(packageId)).called(1);
    });

    test('is told when the package is known, so a failure tells nothing and '
        'trying again tells it once', () async {
      when(
        catalogService.fetchServices(),
      ).thenAnswer((_) async => throw Exception('No pudimos cargar.'));
      final viewModel = ofThePage();

      await viewModel.load();
      verifyNever(catalogService.reportView(any));

      catalogHas([package(packageId)]);
      await viewModel.load();

      verify(catalogService.reportView(packageId)).called(1);
    });

    test('is not told when the package does not exist', () async {
      catalogHas([package(3)]);

      await ofThePage().load();

      verifyNever(catalogService.reportView(any));
    });

    for (final role in ['admin', 'superadmin']) {
      test('is not told for the role $role', () async {
        await session.establishSession(tokenWith({'role': role}));
        catalogHas([package(packageId)]);
        final viewModel = ofThePage();

        await viewModel.load();

        expect(viewModel.service?.id, packageId);
        verifyNever(catalogService.reportView(any));
      });
    }

    test('is not told by the pages that only ask for the package', () async {
      catalogHas([package(packageId)]);
      final viewModel = openedByAddress();

      await viewModel.loadPackage();

      expect(viewModel.service?.id, packageId);
      verifyNever(catalogService.reportView(any));
    });

    test('is not waited for: the days arrive while it has no '
        'answer', () async {
      final unanswered = Completer<void>();
      when(catalogService.reportView(any)).thenAnswer((_) => unanswered.future);
      catalogHas([package(packageId)]);
      final viewModel = ofThePage();

      await viewModel.load();

      expect(viewModel.availableDays, [offeredDay, laterOfferedDay]);
      expect(viewModel.isLoadingDays, isFalse);
      unanswered.complete();
    });

    test('that fails, even with an Error, leaves the page as it was and is '
        'not told again', () async {
      when(catalogService.reportView(any)).thenThrow(StateError('Roto.'));
      catalogHas([package(packageId)]);
      final viewModel = ofThePage();

      await viewModel.load();
      await viewModel.load();

      expect(viewModel.errorMessage, isNull);
      expect(viewModel.daysErrorMessage, isNull);
      expect(viewModel.availableDays, [offeredDay, laterOfferedDay]);
      verify(catalogService.reportView(packageId)).called(1);
    });
  });

  // Nothing is doubled from here on: these are pure functions.
  group('photoLayoutFor', () {
    test('asks for a state of its own without photos', () {
      expect(photoLayoutFor(0), PhotoLayout.none);
    });

    test('shows them all at once with one photo and with four', () {
      expect(photoLayoutFor(1), PhotoLayout.few);
      expect(photoLayoutFor(4), PhotoLayout.few);
    });

    test('asks for the mosaic with five photos and with ten', () {
      expect(photoLayoutFor(5), PhotoLayout.mosaic);
      expect(photoLayoutFor(10), PhotoLayout.mosaic);
    });
  });

  group('descriptionParagraphs', () {
    test('gives two paragraphs, in their order, for two separated by a '
        'line break', () {
      expect(descriptionParagraphs('Sales temprano.\nVuelves al atardecer.'), [
        'Sales temprano.',
        'Vuelves al atardecer.',
      ]);
    });

    test('gives no empty paragraph for the blank lines between two', () {
      expect(
        descriptionParagraphs('Sales temprano.\n\n  \r\nVuelves al atardecer.'),
        ['Sales temprano.', 'Vuelves al atardecer.'],
      );
    });

    test('gives one paragraph, whole, for a text without line breaks', () {
      const text = 'Un día en el río. Sales temprano y vuelves al atardecer.';

      expect(descriptionParagraphs(text), [text]);
    });

    test('gives no paragraph for an empty description', () {
      expect(descriptionParagraphs(''), isEmpty);
      expect(descriptionParagraphs(' \n '), isEmpty);
    });
  });

  // The labels are asserted letter by letter: cutting them out of the text
  // is all the function does.
  group('descriptionParts', () {
    test('turns a last paragraph that starts with "Incluye:" into its '
        'labels, without the full stop, and leaves it out of the text', () {
      final parts = descriptionParts(
        'Sales temprano.\nVuelves al atardecer.\n'
        'Incluye: guía, chaleco salvavidas, refrigerio.',
      );

      expect(parts.included, ['guía', 'chaleco salvavidas', 'refrigerio']);
      expect(parts.paragraphs, ['Sales temprano.', 'Vuelves al atardecer.']);
    });

    test('gives no labels and keeps every paragraph for a description '
        'without that paragraph', () {
      final parts = descriptionParts('Sales temprano.\nVuelves al atardecer.');

      expect(parts.included, isEmpty);
      expect(parts.paragraphs, ['Sales temprano.', 'Vuelves al atardecer.']);
    });

    test('leaves as text an "Incluye:" paragraph that is not the last '
        'one', () {
      final parts = descriptionParts(
        'Incluye: guía, refrigerio.\nVuelves al atardecer.',
      );

      expect(parts.included, isEmpty);
      expect(parts.paragraphs, [
        'Incluye: guía, refrigerio.',
        'Vuelves al atardecer.',
      ]);
    });

    test('takes "incluye:" whatever its capitals', () {
      expect(descriptionParts('Un día.\nincluye: guía, refrigerio').included, [
        'guía',
        'refrigerio',
      ]);
      expect(descriptionParts('INCLUYE: guía').included, ['guía']);
    });

    test('takes no empty piece for a label', () {
      final parts = descriptionParts('Un día.\nIncluye: guía, , refrigerio,.');

      expect(parts.included, ['guía', 'refrigerio']);
      expect(parts.paragraphs, ['Un día.']);
    });

    test('gives no labels and leaves the paragraph as text when nothing '
        'follows "Incluye:"', () {
      for (final ending in ['Incluye:', 'Incluye: .', 'Incluye: , ,']) {
        final parts = descriptionParts('Un día.\n$ending');

        expect(parts.included, isEmpty, reason: ending);
        expect(parts.paragraphs, ['Un día.', ending], reason: ending);
      }
    });
  });

  group('photoIndexFor', () {
    test('counts from 1: with five photos the 1 is the first and the 5 the '
        'last', () {
      expect(photoIndexFor(1, 5), 0);
      expect(photoIndexFor(3, 5), 2);
      expect(photoIndexFor(5, 5), 4);
    });

    test('finds no photo for the 0, for one past the last and for a '
        'negative number', () {
      expect(photoIndexFor(0, 5), isNull);
      expect(photoIndexFor(6, 5), isNull);
      expect(photoIndexFor(-1, 5), isNull);
    });

    test('finds no photo, whatever the number, in a package without '
        'photos', () {
      expect(photoIndexFor(0, 0), isNull);
      expect(photoIndexFor(1, 0), isNull);
    });
  });

  // The texts are asserted letter by letter because producing them is all
  // the functions do.
  group('minLeadDaysLabel', () {
    test('writes one day in the singular', () {
      expect(minLeadDaysLabel(1), 'Mínimo 1 día');
    });

    test('writes several days in the plural', () {
      expect(minLeadDaysLabel(3), 'Mínimo 3 días');
    });

    test('gives no text for a value below one', () {
      expect(minLeadDaysLabel(0), isNull);
      expect(minLeadDaysLabel(-2), isNull);
    });
  });

  group('partySizeLabel', () {
    test('writes one person in the singular', () {
      expect(partySizeLabel(1), '1 persona');
    });

    test('writes several people in the plural', () {
      expect(partySizeLabel(4), '4 personas');
    });

    test('gives no text when the API gave no number', () {
      expect(partySizeLabel(0), isNull);
    });
  });
}
