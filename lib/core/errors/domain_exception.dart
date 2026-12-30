/// Stable identifiers for domain failures.
///
/// Presentation code maps these codes to localized messages. The domain layer
/// never produces user-facing text.
enum DomainErrorCode {
  currencyMismatch,
  unknownCurrency,
  moneyOverflow,
  invalidMoneyInput,
  invalidBuyInUnit,
  nonPositiveAmount,
  notBuyInMultiple,
  invalidSessionStatus,
  invalidTransition,
  sessionLocked,
  reasonRequired,
  duplicateOperation,
  notFound,
  collectionExceedsTarget,
  allocationMismatch,
  settlementBlocked,
  cashOutNotAllowed,
  alreadyReversed,
  invalidSplit,
  backupInvalid,
  missingCashOut,
  duplicatePlayer,
  invalidStage,
}

/// A violation of a domain rule.
sealed class DomainException implements Exception {
  const DomainException(this.code, this.message);

  final DomainErrorCode code;

  /// Developer-facing description. Do not show this to users.
  final String message;

  @override
  String toString() => '$runtimeType(${code.name}): $message';
}

final class MoneyException extends DomainException {
  const MoneyException(super.code, super.message);
}

final class ValidationException extends DomainException {
  const ValidationException(super.code, super.message);
}
