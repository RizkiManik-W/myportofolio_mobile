/// Formats a date as dd/mm/yyyy in the phone's time zone, without needing
/// the intl package. Django sends UTC times, so they are converted first.
String formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

/// For example `01/06/2026 - 31/08/2026`, or `01/06/2026 - Sekarang`
/// when [end] is `null` (still ongoing).
String formatPeriod(DateTime start, DateTime? end) =>
    '${formatDate(start)} - ${end == null ? 'Sekarang' : formatDate(end)}';
