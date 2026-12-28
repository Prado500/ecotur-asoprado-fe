import 'package:ecotur_app/app_router.dart';
import 'package:ecotur_app/main.dart';
import 'package:ecotur_app/screens/catalog_screen.dart';
import 'package:ecotur_app/screens/details_screen.dart';
import 'package:ecotur_app/screens/photo_gallery_screen.dart';
import 'package:ecotur_app/screens/photo_viewer_screen.dart';
import 'package:ecotur_app/services/session_service.dart';
import 'package:ecotur_app/utils/date_formatter.dart';
import 'package:ecotur_app/widgets/catalog/photo_viewer.dart';
import 'package:ecotur_app/widgets/common/app_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog_service_test.dart'
    show HeldNetwork, availabilityPath, catalogPath, jsonAnswer, packageJson;

// The whole application is mounted by an address, as a reload or a link
// opens it: with its real route table, the real CatalogService that table
// builds and the real HTTP client. The network is the only thing doubled.

void main() {
  late HeldNetwork network;

  setUpAll(() {
    dotenv.loadFromString(envString: 'API_URL=http://localhost:8000');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    network = HeldNetwork();
  });

  /// Mounts the application at [address], on a desktop window, with a
  /// session of its own that nobody opened.
  Future<void> openAt(WidgetTester tester, String address) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.defaultRouteNameTestValue = address;
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    // A widget test answers 400 to every photo. A photo on a page that is
    // covered by another has nobody listening, so its failure is reported
    // as an error of the test. It is the only error left aside here: these
    // tests are about requests and addresses, not about photos.
    final reportError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exception is NetworkImageLoadException) return;
      reportError?.call(details);
    };
    addTearDown(() => FlutterError.onError = reportError);

    await tester.pumpWidget(
      EcoturApp(services: AppServices(session: SessionService())),
    );
    // Lets the requests of every page that was mounted reach the network.
    await tester.pump();
  }

  /// Makes the API answer the catalog with two packages of five photos,
  /// the 1 and the 2, and lets the pages take the answer in.
  Future<void> catalogArrives(WidgetTester tester) async {
    network.answer(
      catalogPath,
      jsonAnswer(200, [packageJson(1), packageJson(2)]),
    );
    await tester.pump();
  }

  /// Makes the API answer the days of the two packages, which the cover
  /// asks for, with one day ten days from now, and lets the pages come to
  /// rest.
  Future<void> daysArrive(WidgetTester tester) async {
    final day = formatApiDate(DateTime.now().add(const Duration(days: 10)));
    network.answer(availabilityPath(1), jsonAnswer(200, [day]));
    network.answer(availabilityPath(2), jsonAnswer(200, [day]));
    await tester.pumpAndSettle();
  }

  /// The address the router is at.
  String address(WidgetTester tester) => GoRouter.of(
    tester.element(find.byType(CatalogScreen, skipOffstage: false)),
  ).state.uri.toString();

  /// Address of the photo the viewer has on screen.
  String photoInViewer(WidgetTester tester) => tester
      .widget<AppPhoto>(
        find.descendant(
          of: find.byType(PhotoViewer),
          matching: find.byType(AppPhoto),
        ),
      )
      .url;

  /// Collects what the router tells the browser about its history from now
  /// on: each entry is whether the address replaced the one before it.
  List<bool> historyReplacements(WidgetTester tester) {
    final replacements = <bool>[];
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.navigation, (call) async {
      if (call.method == 'routeInformationUpdated') {
        final arguments = call.arguments as Map<Object?, Object?>;
        replacements.add(arguments['replace'] == true);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.navigation, null),
    );
    return replacements;
  }

  group('opened by its address', () {
    testWidgets('a package asks for the catalog once and, with it, for its '
        'days once', (tester) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1');
        expect(network.requestsTo(catalogPath), 1);

        await catalogArrives(tester);

        expect(network.requestsTo(availabilityPath(1)), 1);
        expect(network.requestsTo(catalogPath), 1);

        await daysArrive(tester);
        expect(find.byType(DetailsScreen), findsOneWidget);
        expect(find.byKey(const Key('details_name')), findsOneWidget);
        expect(network.requestsTo(availabilityPath(1)), 1);
        expect(network.requestsTo(catalogPath), 1);
      });
    });

    testWidgets('the photos of a package ask for the catalog once', (
      tester,
    ) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1/fotos');
        expect(network.requestsTo(catalogPath), 1);

        await catalogArrives(tester);
        await daysArrive(tester);

        expect(find.byType(PhotoGalleryScreen), findsOneWidget);
        expect(find.byKey(const Key('gallery_back')), findsOneWidget);
        expect(network.requestsTo(catalogPath), 1);
        expect(network.requestsTo(availabilityPath(1)), 1);
      });
    });

    testWidgets('the viewer asks for the catalog once and opens on the '
        'photo of its address; another photo changes the address without '
        'a request or a history entry, and closing leads to the photos', (
      tester,
    ) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1/fotos/2');
        expect(network.requestsTo(catalogPath), 1);

        await catalogArrives(tester);
        await daysArrive(tester);

        expect(network.requestsTo(catalogPath), 1);
        expect(photoInViewer(tester), 'https://fotos.test/1-2.jpg');
        expect(
          tester.widget<Text>(find.byKey(const Key('viewer_counter'))).data,
          '2 / 5',
        );

        final replacements = historyReplacements(tester);

        await tester.tap(find.byKey(const Key('viewer_next')));
        await tester.pumpAndSettle();
        expect(address(tester), '/paquetes/1/fotos/3');
        expect(photoInViewer(tester), 'https://fotos.test/1-3.jpg');

        // After a reload nobody has clicked inside: the keys still work.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(address(tester), '/paquetes/1/fotos/4');
        expect(photoInViewer(tester), 'https://fotos.test/1-4.jpg');

        // Each photo took the place of the one before it in the history.
        expect(replacements, [true, true]);
        expect(network.requestsTo(catalogPath), 1);

        await tester.tap(find.byKey(const Key('viewer_close')));
        await tester.pumpAndSettle();
        expect(address(tester), '/paquetes/1/fotos');
        expect(find.byType(PhotoViewerScreen), findsNothing);
        expect(find.byType(PhotoGalleryScreen), findsOneWidget);
        // Leaving the viewer is an entry of its own.
        expect(replacements, [true, true, false]);
        expect(network.requestsTo(catalogPath), 1);
      });
    });

    testWidgets('the viewer says that a photo no package has does not '
        'exist, and leads to the photos', (tester) async {
      await network.run(() async {
        await openAt(tester, '/paquetes/1/fotos/9');

        await catalogArrives(tester);
        await daysArrive(tester);

        expect(find.byKey(const Key('viewer_no_photo')), findsOneWidget);
        expect(find.byType(PhotoViewer), findsNothing);
        expect(address(tester), '/paquetes/1/fotos/9');

        await tester.tap(find.byKey(const Key('viewer_no_photo_gallery')));
        await tester.pumpAndSettle();

        expect(address(tester), '/paquetes/1/fotos');
        expect(find.byType(PhotoGalleryScreen), findsOneWidget);
        expect(network.requestsTo(catalogPath), 1);
      });
    });
  });
}
