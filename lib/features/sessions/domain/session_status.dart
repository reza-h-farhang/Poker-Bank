import '../../../core/errors/domain_exception.dart';

/// Lifecycle states defined by the product specification.
enum SessionStatus {
  draft('draft'),
  running('running'),
  review('review'),
  settled('settled'),
  archived('archived');

  const SessionStatus(this.storageValue);

  final String storageValue;

  static SessionStatus fromStorage(String value) {
    for (final status in values) {
      if (status.storageValue == value) return status;
    }
    throw ValidationException(
      DomainErrorCode.invalidSessionStatus,
      'Unknown session status: $value',
    );
  }
}
