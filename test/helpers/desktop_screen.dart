import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The smallest window macOS allows (`contentMinSize` in
/// macos/Runner/MainFlutterWindow.swift).
const minWindow = Size(640, 480);

/// What [minWindow] leaves for a page beside the icon-only sidebar.
const minPage = Size(564, 480);

/// Sizes the pages are checked on: smallest, sidebar breakpoints, default
/// and a large display.
const windowSizes = [
  minPage,
  minWindow,
  Size(800, 600),
  Size(899, 700),
  Size(900, 700),
  Size(1180, 760),
  Size(1920, 1080),
];

/// Lays the app out on a window of [size].
void useDesktopScreen(
  WidgetTester tester, [
  Size size = const Size(1180, 760),
]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
