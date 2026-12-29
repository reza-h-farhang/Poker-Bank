import '../errors/domain_exception.dart';
import 'currency.dart';
import 'money.dart';

/// Formats and parses [Money] for display.
///
/// Formatting works on the decimal digits of the integer directly, so no
/// floating-point conversion is involved. Calculations never depend on locale.
final class MoneyFormatter {
  const MoneyFormatter(this.languageCode);

  final String languageCode;

  static const String _leftToRightIsolate = '\u2066';
  static const String _popDirectionalIsolate = '\u2069';

  /// Formats the number only, using locale digits and grouping.
  String formatNumber(int amount) {
    final persian = languageCode == 'fa';
    final digits = amount.toString().replaceFirst('-', '');
    final zero = persian ? 0x06F0 : 0x30;
    final group = persian ? '\u066C' : ',';
    final buffer = StringBuffer();
    if (amount < 0) buffer.write('-');
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        buffer.write(group);
      }
      buffer.writeCharCode(zero + (digits.codeUnitAt(i) - 0x30));
    }
    return buffer.toString();
  }

  /// Formats [money] followed by its [currencyLabel].
  ///
  /// Negative numbers are wrapped in a left-to-right isolate so the sign stays
  /// attached to the number in right-to-left layouts.
  String format(Money money, {required String currencyLabel}) {
    final number = formatNumber(money.amount);
    final isolated = money.isNegative
        ? '$_leftToRightIsolate$number$_popDirectionalIsolate'
        : number;
    return '$isolated $currencyLabel';
  }

  /// Parses user input written with ASCII, Persian, or Arabic-Indic digits.
  ///
  /// Grouping separators are ignored. Fractions and other characters are
  /// rejected.
  static Money parse(
    String input, {
    Currency currency = Currency.defaultCurrency,
  }) {
    final buffer = StringBuffer();
    for (final rune in input.trim().runes) {
      if (_ignoredRunes.contains(rune)) continue;
      if (rune == 0x2D || rune == 0x2212) {
        buffer.write('-');
        continue;
      }
      final digit = _digitValue(rune);
      if (digit == null) _invalidInput(input);
      buffer.write(digit);
    }
    final normalized = buffer.toString();
    if (!RegExp(r'^-?[0-9]+$').hasMatch(normalized)) _invalidInput(input);
    final value = BigInt.parse(normalized);
    if (!value.isValidInt) {
      throw const MoneyException(
        DomainErrorCode.moneyOverflow,
        'Monetary amount exceeds the supported integer range',
      );
    }
    return Money(value.toInt(), currency: currency);
  }

  static const Set<int> _ignoredRunes = {
    0x2C,
    0x066C,
    0x060C,
    0x20,
    0xA0,
    0x202F,
    0x200E,
    0x200F,
    0x061C,
    0x2066,
    0x2067,
    0x2068,
    0x2069,
  };

  static int? _digitValue(int rune) {
    if (rune >= 0x30 && rune <= 0x39) return rune - 0x30;
    if (rune >= 0x06F0 && rune <= 0x06F9) return rune - 0x06F0;
    if (rune >= 0x0660 && rune <= 0x0669) return rune - 0x0660;
    return null;
  }

  static Never _invalidInput(String input) => throw MoneyException(
    DomainErrorCode.invalidMoneyInput,
    'Invalid monetary input: $input',
  );
}
