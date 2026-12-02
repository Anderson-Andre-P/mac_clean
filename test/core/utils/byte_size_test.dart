import 'package:flutter_app_template/core/utils/byte_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (bytes, text) in [
    (0, '0 B'),
    (999, '999 B'),
    (1000, '1 KB'),
    (840000000, '840 MB'),
    (999900000, '1 GB'),
    (9800000000, '9,8 GB'),
    (494000000000, '494 GB'),
    (2000000000000, '2 TB'),
  ]) {
    test('$bytes is $text', () => expect(formatBytes(bytes), text));
  }
}
