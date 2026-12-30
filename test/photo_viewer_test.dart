import 'package:ecotur_app/theme/app_theme.dart';
import 'package:ecotur_app/widgets/catalog/photo_viewer.dart';
import 'package:ecotur_app/widgets/common/app_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

// Nothing is doubled here: the viewer receives its photos and calls
// nothing. A widget test has no network, so every photo paints its
// missing-photo panel; which photo is on screen is read from the address it
// was given.

/// Five photos, as a package would bring them.
const List<String> _fivePhotos = [
  'https://fotos.test/1.jpg',
  'https://fotos.test/2.jpg',
  'https://fotos.test/3.jpg',
  'https://fotos.test/4.jpg',
  'https://fotos.test/5.jpg',
];

/// What the person asked a viewer for: the positions of the photos, in the
/// order they were asked for, and how many times they closed it.
class ViewerRequests {
  final List<int> photos = [];
  int closes = 0;
}

/// Mounts a viewer over [photoUrls] on the photo at [index], inside an
/// application with the theme of the client, and returns what the person
/// asks it for. The viewer is not told to show another photo: each test
/// says which one it is on.
Future<ViewerRequests> pumpViewer(
  WidgetTester tester,
  List<String> photoUrls, {
  required int index,
}) async {
  final asked = ViewerRequests();
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: PhotoViewer(
        photoUrls: photoUrls,
        index: index,
        onIndexChanged: asked.photos.add,
        onClose: () => asked.closes++,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return asked;
}

/// Address of the photo on screen.
String shownPhoto(WidgetTester tester) =>
    tester.widget<AppPhoto>(find.byType(AppPhoto)).url;

void main() {
  final previousArrow = find.byKey(const Key('viewer_previous'));
  final nextArrow = find.byKey(const Key('viewer_next'));
  final counter = find.byKey(const Key('viewer_counter'));

  group('PhotoViewer', () {
    testWidgets('shows the photo it is asked for, with its counter', (
      tester,
    ) async {
      await pumpViewer(tester, _fivePhotos, index: 1);

      expect(shownPhoto(tester), _fivePhotos[1]);
      // The counter is the only text the viewer writes about its photos.
      expect(tester.widget<Text>(counter).data, '2 / 5');
    });

    testWidgets('its arrows and the arrow keys ask for the next photo and '
        'for the previous one, and never past the first or the last', (
      tester,
    ) async {
      // The keys are sent without tapping inside the viewer first.
      var asked = await pumpViewer(tester, _fivePhotos, index: 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.tap(nextArrow);
      await tester.tap(previousArrow);
      expect(asked.photos, [2, 0, 2, 0]);

      asked = await pumpViewer(tester, _fivePhotos, index: 0);
      expect(previousArrow, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(asked.photos, isEmpty);
      await tester.tap(nextArrow);
      expect(asked.photos, [1]);

      asked = await pumpViewer(tester, _fivePhotos, index: 4);
      expect(nextArrow, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(asked.photos, isEmpty);
      await tester.tap(previousArrow);
      expect(asked.photos, [3]);
    });

    testWidgets('"Cerrar" and the Escape key ask to close it', (tester) async {
      final asked = await pumpViewer(tester, _fivePhotos, index: 1);

      await tester.tap(find.byKey(const Key('viewer_close')));
      expect(asked.closes, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(asked.closes, 2);
      expect(asked.photos, isEmpty);
    });

    testWidgets('with a single photo has neither arrows nor counter, and '
        'the arrow keys ask for nothing', (tester) async {
      final asked = await pumpViewer(tester, [_fivePhotos[0]], index: 0);

      expect(shownPhoto(tester), _fivePhotos[0]);
      expect(previousArrow, findsNothing);
      expect(nextArrow, findsNothing);
      expect(counter, findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(asked.photos, isEmpty);
    });
  });
}
