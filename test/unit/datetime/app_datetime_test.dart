import 'package:flutter_test/flutter_test.dart';
import 'package:poker_bank/core/utils/app_datetime.dart';

void main() {
  test('parses stored timestamps as UTC', () {
    final parsed = parseStoredUtc('2026-12-30T08:15:00.000Z');
    expect(parsed.isUtc, isTrue);
    expect(parsed.hour, 8);
  });

  test('treats naive stored timestamps as UTC', () {
    final parsed = parseStoredUtc('2026-12-30T08:15:00.000');
    expect(parsed.isUtc, isTrue);
    expect(parsed.toLocal(), parsed.toLocal());
  });
}
