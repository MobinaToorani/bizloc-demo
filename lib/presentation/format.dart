import 'package:intl/intl.dart';

/// Display formatting for the UI layer.
abstract final class UiFormat {
  static final _money = NumberFormat.simpleCurrency(
    locale: 'en_US',
    decimalDigits: 0,
  );
  static final _number = NumberFormat.decimalPattern('en_US');
  static final _compactMoney = NumberFormat.compactSimpleCurrency(
    locale: 'en_US',
    decimalDigits: 0,
  );

  /// 6000 -> "$6,000".
  static String money(num value) => _money.format(value);

  /// 72500 -> "$73K".
  static String compactMoney(num value) => _compactMoney.format(value);

  /// 1800 -> "1,800".
  static String number(num value) => _number.format(value.round());

  /// 0.583 -> "58%".
  static String percent(double fraction) => '${(fraction * 100).round()}%';

  /// 3.0 -> "3.0", 0.5 -> "0.5".
  static String weight(double value) => value.toStringAsFixed(1);

  /// Signed percentage points: 4.2 -> "+4 pts".
  static String points(double value) {
    final r = value.round();
    return '${r >= 0 ? '+' : '−'}${r.abs()} pts';
  }
}
