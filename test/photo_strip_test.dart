import 'dart:ui' show PointerDeviceKind;

import 'package:ecotur_app/theme/app_theme.dart';
import 'package:ecotur_app/widgets/catalog/photo_strip.dart';
import 'package:ecotur_app/widgets/common/app_photo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Nothing is doubled here: the strip receives its photos and calls nothing.
// A widget test has no network, so every photo paints its missing-photo
// panel; which photo is on screen is read from the address it was given.

/// Three photos, as the catalog would give them.
const List<String> _threePhotos = [
  'https://fotos.test/1.jpg',
  'https://fotos.test/2.jpg',
  'https://fotos.test/3.jpg',
];

/// A point of the test window below the strip.
const Offset _outsideTheStrip = Offset(400, 550);

/// Mounts a strip over [photoUrls] at the top of a page of the application,
/// with its theme. With [reduceMotion] the page is told that the system
/// asks for less motion.
Future<void> pumpStrip(
  WidgetTester tester,
  List<String> photoUrls, {
  bool reduceMotion = false,
}) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: child!,
      ),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topCenter,
          child: PhotoStrip(photoUrls: photoUrls),
        ),
      ),
    ),
  );
}

/// Address of the photo that fills the strip. The photos the strip keeps
/// ready outside the window are not on stage, so they do not count.
String shownPhoto(WidgetTester tester) =>
    tester.widget<AppPhoto>(find.byType(AppPhoto)).url;

/// Lets the time of one photo go by and the slide that follows it finish.
Future<void> waitOneInterval(WidgetTester tester) async {
  await tester.pump(PhotoStrip.interval);
  await tester.pumpAndSettle();
}

void main() {
  final pauseControl = find.byKey(const Key('photo_strip_pause'));

  group('PhotoStrip', () {
    testWidgets('shows the next photo after each interval and the first '
        'one again after the last', (tester) async {
      await pumpStrip(tester, _threePhotos);
      expect(shownPhoto(tester), _threePhotos[0]);

      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[1]);

      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[2]);

      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[0]);
    });

    testWidgets('does not change under the pointer, and goes on when the '
        'pointer leaves', (tester) async {
      await pumpStrip(tester, _threePhotos);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: _outsideTheStrip);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(find.byType(PhotoStrip)));
      await tester.pump();
      await waitOneInterval(tester);
      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[0]);

      await mouse.moveTo(_outsideTheStrip);
      await tester.pump();
      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[1]);
    });

    testWidgets('its control pauses it and resumes it', (tester) async {
      await pumpStrip(tester, _threePhotos);

      await tester.tap(pauseControl);
      await tester.pump();
      await waitOneInterval(tester);
      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[0]);

      await tester.tap(pauseControl);
      await tester.pump();
      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[1]);
    });

    testWidgets('does not change when the system asks for less motion', (
      tester,
    ) async {
      await pumpStrip(tester, _threePhotos, reduceMotion: true);

      await waitOneInterval(tester);
      await waitOneInterval(tester);

      expect(shownPhoto(tester), _threePhotos[0]);
    });

    testWidgets('with a single photo never changes and has no control', (
      tester,
    ) async {
      await pumpStrip(tester, [_threePhotos[0]]);

      await waitOneInterval(tester);
      await waitOneInterval(tester);

      expect(shownPhoto(tester), _threePhotos[0]);
      expect(pauseControl, findsNothing);
    });

    testWidgets('settles right after it is mounted and asks for no frame '
        'while a photo stays', (tester) async {
      await pumpStrip(tester, _threePhotos);

      // Would never return if the strip were driven by an animation that
      // repeats.
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);

      // Halfway to the next photo it is still at rest.
      await tester.pump(PhotoStrip.interval ~/ 2);
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(shownPhoto(tester), _threePhotos[0]);
    });

    testWidgets('does not change while another route is on top, and goes '
        'on when that route closes', (tester) async {
      await pumpStrip(tester, _threePhotos);
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));

      // A route that does not hide the page below, so the strip stays on
      // stage and can be read while it is covered.
      navigator.push(
        PageRouteBuilder<void>(
          opaque: false,
          pageBuilder: (_, _, _) => const SizedBox.expand(),
        ),
      );
      await tester.pumpAndSettle();
      await waitOneInterval(tester);
      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[0]);

      navigator.pop();
      await tester.pumpAndSettle();
      await waitOneInterval(tester);
      expect(shownPhoto(tester), _threePhotos[1]);
    });
  });
}
