import 'package:flutter_test/flutter_test.dart';
import 'package:poker_bank/core/errors/domain_exception.dart';
import 'package:poker_bank/core/money/currency.dart';
import 'package:poker_bank/core/money/money.dart';
import 'package:poker_bank/core/money/money_formatter.dart';

void main() {
  const toman = Currency.toman;

  test('adds and subtracts integer toman amounts', () {
    const left = Money(1500000, currency: toman);
    const right = Money(500000, currency: toman);
    expect((left + right).amount, 2000000);
    expect((left - right).amount, 1000000);
  });

  test('multiplies buy-in units without floating point', () {
    const unit = Money(500000, currency: toman);
    expect((unit * 3).amount, 1500000);
  });

  test('sums a list of amounts', () {
    final total = Money.sum(const [
      Money(500000),
      Money(1000000),
      Money(1500000),
    ]);
    expect(total.amount, 3000000);
  });

  test('rejects overflow instead of wrapping', () {
    const max = Money(9223372036854775807);
    expect(
      () => max + const Money(1),
      throwsA(
        isA<MoneyException>().having(
          (error) => error.code,
          'code',
          DomainErrorCode.moneyOverflow,
        ),
      ),
    );
  });

  test('formats English and Persian numbers from integers', () {
    expect(const MoneyFormatter('en').formatNumber(1500000), '1,500,000');
    expect(const MoneyFormatter('fa').formatNumber(1500000), '۱٬۵۰۰٬۰۰۰');
    expect(
      const MoneyFormatter('en')
          .format(const Money(500000), currencyLabel: 'toman'),
      '500,000 toman',
    );
  });

  test('parses Persian and grouped input back to integer toman', () {
    expect(MoneyFormatter.parse('۱٬۵۰۰٬۰۰۰').amount, 1500000);
    expect(MoneyFormatter.parse('1,500,000').amount, 1500000);
  });

  test('rejects fractional money input', () {
    expect(
      () => MoneyFormatter.parse('500000.5'),
      throwsA(isA<MoneyException>()),
    );
  });
}
