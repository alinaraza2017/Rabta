import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_flow.dart';

void main() {
  testWidgets('full user journey (headless)', (tester) async {
    tester.view
      ..physicalSize = const Size(411, 891)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await runAppFlow(tester);
  });
}
