import 'package:intl/intl.dart';

/// Parses a stored timestamp as UTC, then converts it for device-local display.
DateTime parseStoredUtc(String raw) {
  final parsed = DateTime.parse(raw);
  if (parsed.isUtc) return parsed;
  return DateTime.utc(
    parsed.year,
    parsed.month,
    parsed.day,
    parsed.hour,
    parsed.minute,
    parsed.second,
    parsed.millisecond,
    parsed.microsecond,
  );
}

String formatLocalDateTime(DateTime storedUtc, String locale) {
  return DateFormat.yMMMd(locale).add_Hms().format(storedUtc.toLocal());
}

String formatLocalDate(DateTime storedUtc, String locale) {
  return DateFormat.yMMMd(locale).format(storedUtc.toLocal());
}

String formatLocalTime(DateTime storedUtc, String locale) {
  return DateFormat.jm(locale).format(storedUtc.toLocal());
}

String formatLocalDayKey(DateTime storedUtc) {
  final local = storedUtc.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  return '${local.year}-$month-$day';
}

String formatElapsed(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  if (hours <= 0) return '${duration.inMinutes}m';
  if (minutes == 0) return '${hours}h';
  return '${hours}h ${minutes}m';
}
