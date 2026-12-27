import 'package:ecotur_app/screens/catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';

// Nothing is doubled here: which cards go wide is a pure function of how
// many packages the catalog shows.

void main() {
  group('wideCardIndexes', () {
    test('has no wide card in an empty catalog', () {
      expect(wideCardIndexes(0), isEmpty);
    });

    test('with one package only the first is wide', () {
      expect(wideCardIndexes(1), {0});
    });

    test('with two packages the first and the last are wide', () {
      expect(wideCardIndexes(2), {0, 1});
    });

    test('with three packages only the first is wide: the other two fill '
        'a row', () {
      expect(wideCardIndexes(3), {0});
    });

    test('with four packages the first and the last are wide', () {
      expect(wideCardIndexes(4), {0, 3});
    });

    test('with six packages the first and the last are wide', () {
      expect(wideCardIndexes(6), {0, 5});
    });

    test('with seven packages only the first is wide: the other six fill '
        'three rows', () {
      expect(wideCardIndexes(7), {0});
    });
  });
}
