/// Formats a numeric area, keeping up to 2 decimal places and trimming trailing
/// zeros (e.g. 220.97, not 221).
String formatAreaNumber(double n) {
  var text = n.toStringAsFixed(2);
  if (text.contains('.')) {
    text = text.replaceFirst(RegExp(r'0+$'), '');
    text = text.replaceFirst(RegExp(r'\.$'), '');
  }
  return text;
}

/// Formats [area] with [areaUnit]. If unit is missing, [fallbackUnit] is appended.
String formatAreaWithUnit(
  double area,
  String? areaUnit, {
  String fallbackUnit = 'sq ft',
}) {
  final s = formatAreaNumber(area);
  final unit = (areaUnit ?? '').trim();
  if (unit.isEmpty) return '$s $fallbackUnit';
  return '$s $unit';
}
