import 'package:ecotur_app/widgets/common/app_photo.dart';
import 'package:ecotur_app/widgets/common/app_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_skeleton_test.dart' show pumpInTheme;

/// Side of the box the tests give the photo.
const double _boxSide = 200;

/// A photo for [url] in a box of its own.
Widget photoOf(String url) => SizedBox.square(
  dimension: _boxSide,
  child: AppPhoto(url: url),
);

void main() {
  group('AppPhoto', () {
    testWidgets('paints the missing-photo panel, and nothing that loads, '
        'without an address', (tester) async {
      await pumpInTheme(tester, photoOf(''));

      expect(find.byKey(const Key('photo_missing')), findsOneWidget);
      expect(find.byType(AppSkeleton), findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('paints the missing-photo panel, and nothing that loads, '
        'once the download fails', (tester) async {
      // A widget test has no network: every download fails.
      await pumpInTheme(tester, photoOf('https://example.invalid/photo.jpg'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('photo_missing')), findsOneWidget);
      expect(find.byType(AppSkeleton), findsNothing);
    });
  });
}
