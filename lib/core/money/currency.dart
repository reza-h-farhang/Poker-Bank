import '../errors/domain_exception.dart';

/// The unit in which a monetary amount is entered and stored.
///
/// Provisional assumption: amounts are whole toman. See docs/DATA_MODEL.md.
/// The [code] is persisted alongside every amount so units are never mixed.
enum Currency {
  toman('TOMAN');

  const Currency(this.code);

  /// Locale-independent identifier stored in the database.
  final String code;

  static const Currency defaultCurrency = Currency.toman;

  static Currency fromCode(String code) {
    for (final currency in values) {
      if (currency.code == code) return currency;
    }
    throw MoneyException(
      DomainErrorCode.unknownCurrency,
      'Unknown currency code: $code',
    );
  }
}
