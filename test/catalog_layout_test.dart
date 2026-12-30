import 'dart:ui' show Size;

import 'package:ecotur_app/screens/catalog_screen.dart';
import 'package:flutter_test/flutter_test.dart';

// Nothing is doubled here: which cards go wide is a pure function of how
// many packages the catalog shows, and which file of the cover photo is
// painted, of the size of the cover and the density of the screen.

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

  group('coverPhotoFor', () {
    test('picks the small file for a cover it fills without being '
        'stretched', () {
      expect(coverPhotoFor(const Size(1280, 672), 1), coverPhotoSmall);
    });

    test('picks the large file for a cover wider than the small one', () {
      expect(coverPhotoFor(const Size(2560, 1210), 1), coverPhotoLarge);
    });

    test('picks the large file for a phone whose dense screen makes the '
        'cover taller than the small one', () {
      // 375 × 560 logical pixels are 1125 × 1680 physical ones.
      expect(coverPhotoFor(const Size(375, 560), 3), coverPhotoLarge);
    });

    test('still picks the small file for a cover of exactly its size', () {
      // 800 × 534 logical pixels at density 2 are the 1600 × 1068 of the
      // file.
      expect(coverPhotoFor(const Size(800, 534), 2), coverPhotoSmall);
    });

    test('picks the large file one physical pixel past the small one', () {
      expect(coverPhotoFor(const Size(1601, 1068), 1), coverPhotoLarge);
      expect(coverPhotoFor(const Size(1600, 1069), 1), coverPhotoLarge);
    });
  });
}
