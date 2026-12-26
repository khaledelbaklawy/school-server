/// Helpers to normalize Arabic-Indic digits (٠-٩) and Persian digits (۰-۹)
/// so search and keyboard grade entry work seamlessly with any keyboard layout.
String normalizeDigits(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final ch in input.runes) {
    final s = String.fromCharCode(ch);
    final aIdx = arabic.indexOf(s);
    if (aIdx >= 0) {
      buffer.write(aIdx);
      continue;
    }
    final pIdx = persian.indexOf(s);
    if (pIdx >= 0) {
      buffer.write(pIdx);
      continue;
    }
    buffer.write(s);
  }
  return buffer.toString();
}

String formatNum(num value, {int decimals = 0}) {
  if (decimals == 0 && value == value.roundToDouble()) {
    return value.round().toString();
  }
  return value.toStringAsFixed(decimals);
}

String formatArabicTime(DateTime dt) {
  final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final period = dt.hour < 12 ? 'ص' : 'م';
  final min = dt.minute.toString().padLeft(2, '0');
  return '$hour12:$min $period';
}

String formatArabicDate(DateTime dt) {
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '${dt.year}/$m/$d';
}

String studentInitials(String fullName) {
  final parts = fullName.trim().split(RegExp(r'\s+'));
  if (parts.isEmpty) return 'ط';
  final first = parts.first;
  if (first.length >= 2) return first.substring(0, 2);
  return first;
}
