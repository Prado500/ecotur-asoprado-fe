import 'package:ecotur_app/theme/app_theme.dart';
import 'package:ecotur_app/widgets/common/app_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Height of the placeholder the tests mount.
const double _blockHeight = 48;

/// Mounts [child] at the centre of the window, with the theme of the
/// application and nothing else around it. With [reduceMotion] it is told
/// that the system asks for less motion.
///
/// A whole application asks for a frame of its own right after it is
/// mounted. Without one, a frame that is still pending belongs to [child].
Future<void> pumpInTheme(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
}) {
  return tester.pumpWidget(
    Theme(
      data: buildAppTheme(),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(disableAnimations: reduceMotion),
          child: Center(child: child),
        ),
      ),
    ),
  );
}

void main() {
  group('AppSkeleton', () {
    testWidgets('is moving right after it is mounted', (tester) async {
      await pumpInTheme(tester, const AppSkeleton(height: _blockHeight));

      expect(find.byType(AppSkeleton), findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isTrue);

      // And it goes on a moment later.
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('stays still when the system asks for less motion', (
      tester,
    ) async {
      await pumpInTheme(
        tester,
        const AppSkeleton(height: _blockHeight),
        reduceMotion: true,
      );

      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(
        tester.getSize(find.byType(AppSkeleton)).height,
        equals(_blockHeight),
      );
    });

    testWidgets('stops by itself after its passes and stays on screen', (
      tester,
    ) async {
      await pumpInTheme(tester, const AppSkeleton(height: _blockHeight));

      final frames = await tester.pumpAndSettle();

      expect(frames, greaterThan(1));
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(find.byType(AppSkeleton), findsOneWidget);
    });
  });
}
