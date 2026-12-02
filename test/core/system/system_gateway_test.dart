import 'package:mac_clean/core/system/system_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses an app and drops a malformed one', () {
    const parse = MethodChannelSystemGateway.parseApp;
    final app = parse({
      'path': '/Applications/A.app',
      'bundleId': 'a.b',
      'name': 'A',
      'lastUsedMs': 1000,
    });
    expect(app?.bundleId, 'a.b');
    expect(app?.lastUsed, DateTime.fromMillisecondsSinceEpoch(1000));
    expect(parse({'path': 1}), isNull);
    expect(parse('x'), isNull);
  });

  test('finds no process with a name nobody uses', () async {
    const gateway = MethodChannelSystemGateway();
    expect(
      await gateway.isProcessRunning([
        'Mac'
            'CleanNoSuchProcess',
      ]),
      isFalse,
    );
  });
}
