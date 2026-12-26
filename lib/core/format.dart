import '../data/model/work.dart';

const _months = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// "28 dic 2026", in local time.
String formatDate(DateTime date) {
  final d = date.toLocal();
  return '${d.day} ${_months[d.month - 1]} ${d.year}';
}

/// "28 dic 2026, 10:05", in local time.
String formatDateTime(DateTime date) {
  final d = date.toLocal();
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '${formatDate(d)}, $hh:$mm';
}

/// "7,5" or "8".
String formatRating(double rating) => rating == rating.roundToDouble()
    ? rating.toInt().toString()
    : rating.toString().replaceAll('.', ',');

/// "12 / 24 episodios", "3 capítulos".
String formatProgress(Progress p) {
  final unit = (p.total ?? p.current) == 1 ? p.unit.singular : p.unit.plural;
  return p.total == null
      ? '${p.current} $unit'
      : '${p.current} / ${p.total} $unit';
}
