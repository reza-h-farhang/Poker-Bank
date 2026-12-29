import 'package:flutter_test/flutter_test.dart';
import 'package:poker_bank/core/errors/domain_exception.dart';
import 'package:poker_bank/core/money/buy_in_validator.dart';
import 'package:poker_bank/core/money/money.dart';

void main() {
  const unit = Money(500000);

  test('accepts positive multiples of the buy-in unit', () {
    for (final amount in [500000, 1000000, 1500000, 3000000]) {
      expect(BuyInValidator.isValid(Money(amount), buyInUnit: unit), isTrue);
    }
  });

  test('rejects non-multiples', () {
    expect(
      BuyInValidator.isValid(const Money(600000), buyInUnit: unit),
      isFalse,
    );
    expect(
      BuyInValidator.isValid(const Money(1250000), buyInUnit: unit),
      isFalse,
    );
    expect(
      () => BuyInValidator.validate(const Money(600000), buyInUnit: unit),
      throwsA(
        isA<ValidationException>().having(
          (error) => error.code,
          'code',
          DomainErrorCode.notBuyInMultiple,
        ),
      ),
    );
  });

  test('rejects zero and negative amounts', () {
    expect(BuyInValidator.isValid(const Money(0), buyInUnit: unit), isFalse);
    expect(
      BuyInValidator.isValid(const Money(-500000), buyInUnit: unit),
      isFalse,
    );
  });

  test('rejects a non-positive buy-in unit', () {
    expect(
      () => BuyInValidator.validateUnit(const Money(0)),
      throwsA(isA<ValidationException>()),
    );
  });
}
