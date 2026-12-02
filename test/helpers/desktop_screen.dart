import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lays the app out on the smallest window macOS allows (1080 × 700).
void useDesktopScreen(
  WidgetTester tester, [
  Size size = const Size(1080, 700),
]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
