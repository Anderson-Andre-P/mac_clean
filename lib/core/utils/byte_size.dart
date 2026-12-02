import 'package:intl/intl.dart';

const _units = ['B', 'KB', 'MB', 'GB', 'TB'];

/// `9,8 GB` — decimal units, the same Finder shows.
String formatBytes(int bytes) {
  var value = bytes.toDouble();
  var unit = 0;
  while (value >= 999.5 && unit < _units.length - 1) {
    value /= 1000;
    unit++;
  }
  final separator = Intl.defaultLocale == 'en' ? '.' : ',';
  final digits = unit >= 3 && value < 99.95 ? 1 : 0;
  final text = value.toStringAsFixed(digits).replaceAll('.', separator);
  return '${text.endsWith('${separator}0') ? text.substring(0, text.length - 2) : text} '
      '${_units[unit]}';
}
