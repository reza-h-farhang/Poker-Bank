import '../errors/domain_exception.dart';
import 'currency.dart';

/// An immutable monetary amount held as an integer number of [currency] units.
///
/// Negative values are allowed because results such as player net can be
/// negative. Rules that require positive amounts live in their validators.
final class Money implements Comparable<Money> {
  const Money(this.amount, {this.currency = Currency.defaultCurrency});

  const Money.zero({this.currency = Currency.defaultCurrency}) : amount = 0;

  final int amount;
  final Currency currency;

  bool get isZero => amount == 0;
  bool get isPositive => amount > 0;
  bool get isNegative => amount < 0;

  Money operator +(Money other) {
    ensureSameCurrency(other);
    return _checked(BigInt.from(amount) + BigInt.from(other.amount));
  }

  Money operator -(Money other) {
    ensureSameCurrency(other);
    return _checked(BigInt.from(amount) - BigInt.from(other.amount));
  }

  Money operator -() => _checked(-BigInt.from(amount));

  Money operator *(int factor) =>
      _checked(BigInt.from(amount) * BigInt.from(factor));

  bool operator <(Money other) => compareTo(other) < 0;
  bool operator <=(Money other) => compareTo(other) <= 0;
  bool operator >(Money other) => compareTo(other) > 0;
  bool operator >=(Money other) => compareTo(other) >= 0;

  Money abs() => isNegative ? -this : this;

  /// Sums [values]. An empty iterable yields zero in [currency].
  static Money sum(
    Iterable<Money> values, {
    Currency currency = Currency.defaultCurrency,
  }) => values.fold(Money.zero(currency: currency), (a, b) => a + b);

  void ensureSameCurrency(Money other) {
    if (currency != other.currency) {
      throw MoneyException(
        DomainErrorCode.currencyMismatch,
        'Cannot combine ${currency.code} with ${other.currency.code}',
      );
    }
  }

  @override
  int compareTo(Money other) {
    ensureSameCurrency(other);
    return amount.compareTo(other.amount);
  }

  @override
  bool operator ==(Object other) =>
      other is Money && other.amount == amount && other.currency == currency;

  @override
  int get hashCode => Object.hash(amount, currency);

  @override
  String toString() => 'Money($amount ${currency.code})';

  Money _checked(BigInt value) {
    if (!value.isValidInt) {
      throw const MoneyException(
        DomainErrorCode.moneyOverflow,
        'Monetary amount exceeds the supported integer range',
      );
    }
    return Money(value.toInt(), currency: currency);
  }
}
