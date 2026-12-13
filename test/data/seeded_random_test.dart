import 'package:bizloc_demo/data/mock/seeded_random.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StableHash.fnv1a32', () {
    test('matches the published FNV-1a 32-bit test vectors', () {
      expect(StableHash.fnv1a32(''), 0x811C9DC5);
      expect(StableHash.fnv1a32('a'), 0xE40C292C);
      expect(StableHash.fnv1a32('foobar'), 0xBF9CF968);
    });

    test('stays within 32 bits and joins parts with |', () {
      final h = StableHash.ofParts(['houston', 'Montrose', 2, 'coffee_shop']);
      expect(h, StableHash.fnv1a32('houston|Montrose|2|coffee_shop'));
      expect(h, inInclusiveRange(0, 0xFFFFFFFF));
    });
  });

  group('SeededRandom', () {
    test('same key gives the same sequence', () {
      final a = SeededRandom.fromKey('houston|Montrose|0');
      final b = SeededRandom.fromKey('houston|Montrose|0');
      for (var i = 0; i < 100; i++) {
        expect(a.nextDouble(), b.nextDouble());
      }
    });

    test('different keys give different sequences', () {
      final a = SeededRandom.fromKey('a');
      final b = SeededRandom.fromKey('b');
      expect(
        List.generate(5, (_) => a.nextDouble()),
        isNot(List.generate(5, (_) => b.nextDouble())),
      );
    });

    test('produces values in range', () {
      final r = SeededRandom(42);
      for (var i = 0; i < 2000; i++) {
        expect(r.nextDouble(), inInclusiveRange(0, 1));
        expect(r.nextInt(7), inInclusiveRange(0, 6));
        expect(r.range(-3, 5), inInclusiveRange(-3, 5));
        expect(r.jitter(0.5), inInclusiveRange(-0.5, 0.5));
      }
    });

    test('a known seed produces a known first value (platform check)', () {
      // Value cross-checked with an independent Python implementation of
      // Park-Miller (multiplier 48271). Locks the sequence so any VM/web
      // difference fails CI.
      final r = SeededRandom(12345);
      expect(r.nextDouble(), 0.3810965156937917);
    });

    test('nextInt rejects a non-positive bound', () {
      expect(() => SeededRandom(1).nextInt(0), throwsArgumentError);
    });

    test('weighted picks keys roughly in proportion to their weights', () {
      final r = SeededRandom(7);
      final counts = <String, int>{'a': 0, 'b': 0};
      for (var i = 0; i < 4000; i++) {
        final k = r.weighted({'a': 3.0, 'b': 1.0});
        counts[k] = counts[k]! + 1;
      }
      expect(counts['a']! / 4000, closeTo(0.75, 0.04));
    });

    test('pick returns an element of the list', () {
      final r = SeededRandom(3);
      for (var i = 0; i < 50; i++) {
        expect(['x', 'y', 'z'], contains(r.pick(['x', 'y', 'z'])));
      }
    });
  });
}
