/// Deterministic, platform-stable hashing and random numbers.
///
/// `String.hashCode` differs between the Dart VM and the web, and web ints
/// are JavaScript doubles that lose precision above 2^53. Everything here
/// keeps intermediate values below 2^53 and avoids bit shifts, so native and
/// web builds produce identical sample data.
library;

/// 32-bit FNV-1a hash over UTF-16 code units.
abstract final class StableHash {
  static const _offsetBasis = 2166136261; // 0x811C9DC5
  static const _twoPow32 = 4294967296;
  static const _twoPow24 = 16777216;

  /// FNV-1a: `h = (h XOR unit) * 16777619 mod 2^32`.
  ///
  /// The multiply is split as `h * 2^24 + h * 403` (16777619 = 2^24 + 403)
  /// and `h * 2^24 mod 2^32` is computed as `(h mod 256) * 2^24`, so no
  /// product exceeds 2^41.
  static int fnv1a32(String input) {
    var h = _offsetBasis;
    for (final unit in input.codeUnits) {
      h = h ^ unit; // both < 2^32: same result on VM and web
      h = ((h % 256) * _twoPow24 + h * 403) % _twoPow32;
    }
    return h;
  }

  /// Hash of `parts` joined with `|`, e.g. `city|neighborhood|site|type`.
  static int ofParts(List<Object> parts) => fnv1a32(parts.join('|'));
}

/// Park-Miller "minimal standard" generator (Lehmer, multiplier 48271).
///
/// `state = state * 48271 mod (2^31 - 1)`. The product is below 2^47, safely
/// inside the 2^53 exact-integer range of JavaScript numbers.
class SeededRandom {
  SeededRandom(int seed) : _state = (seed % (_modulus - 1)) + 1 {
    // Discard a few outputs: nearby seeds start out correlated.
    for (var i = 0; i < 4; i++) {
      _next();
    }
  }

  /// Seeds from a key such as `houston|Montrose|2|coffee_shop`.
  factory SeededRandom.fromKey(String key) =>
      SeededRandom(StableHash.fnv1a32(key));

  static const _modulus = 2147483647; // 2^31 - 1
  static const _multiplier = 48271;

  int _state;

  int _next() {
    _state = (_state * _multiplier) % _modulus;
    return _state;
  }

  /// Uniform double in [0, 1).
  double nextDouble() => (_next() - 1) / (_modulus - 1);

  /// Uniform int in [0, max).
  int nextInt(int max) {
    if (max <= 0) throw ArgumentError.value(max, 'max', 'must be positive');
    return (nextDouble() * max).floor();
  }

  /// Uniform double in [min, max).
  double range(double min, double max) => min + (max - min) * nextDouble();

  /// Symmetric noise in [-amount, amount).
  double jitter(double amount) => range(-amount, amount);

  /// Picks one element of [items].
  T pick<T>(List<T> items) => items[nextInt(items.length)];

  /// Picks a key with probability proportional to its weight.
  T weighted<T>(Map<T, double> weights) {
    final total = weights.values.fold<double>(0, (s, w) => s + w);
    var roll = nextDouble() * total;
    for (final e in weights.entries) {
      roll -= e.value;
      if (roll < 0) return e.key;
    }
    return weights.keys.last;
  }
}
