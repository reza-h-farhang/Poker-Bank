import '../errors/domain_exception.dart';
import 'money.dart';

/// Validates initial buy-in and top-up amounts against a session buy-in unit.
abstract final class BuyInValidator {
  /// Throws a [DomainException] when [buyInUnit] cannot be used as a unit.
  static void validateUnit(Money buyInUnit) {
    if (!buyInUnit.isPositive) {
      throw ValidationException(
        DomainErrorCode.invalidBuyInUnit,
        'Buy-in unit must be greater than zero, got ${buyInUnit.amount}',
      );
    }
  }

  /// Returns the rule violation for [amount], or `null` when it is valid.
  static DomainException? check(Money amount, {required Money buyInUnit}) {
    try {
      validate(amount, buyInUnit: buyInUnit);
      return null;
    } on DomainException catch (error) {
      return error;
    }
  }

  static bool isValid(Money amount, {required Money buyInUnit}) =>
      check(amount, buyInUnit: buyInUnit) == null;

  /// Throws a [DomainException] unless [amount] is a positive multiple of
  /// [buyInUnit].
  static void validate(Money amount, {required Money buyInUnit}) {
    validateUnit(buyInUnit);
    amount.ensureSameCurrency(buyInUnit);
    if (!amount.isPositive) {
      throw ValidationException(
        DomainErrorCode.nonPositiveAmount,
        'Amount must be greater than zero, got ${amount.amount}',
      );
    }
    if (amount.amount % buyInUnit.amount != 0) {
      throw ValidationException(
        DomainErrorCode.notBuyInMultiple,
        '${amount.amount} is not a multiple of ${buyInUnit.amount}',
      );
    }
  }
}
