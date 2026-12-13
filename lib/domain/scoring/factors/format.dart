/// Small, dependency-free number formatting for factor explanations.
/// (The domain layer avoids `intl` to stay pure Dart.)
abstract final class Fmt {
  /// 72500 -> "$72,500".
  static String dollars(double value) => '\$${thousands(value.round())}';

  /// 12500 -> "12,500".
  static String thousands(int value) {
    final digits = value.abs().toString();
    final buf = StringBuffer(value < 0 ? '-' : '');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write(',');
      buf.write(digits[i]);
    }
    return buf.toString();
  }

  /// 0.4567 -> "45.7%".
  static String percent(double fraction, {int decimals = 0}) =>
      '${(fraction * 100).toStringAsFixed(decimals)}%';
}
