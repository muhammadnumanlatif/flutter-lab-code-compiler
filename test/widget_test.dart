import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_lab_code_compiler/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(Get.reset);

  testWidgets('renders Desktop 3-pane IDE workspace cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const FlutterLabCompilerApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Flutter Lab Code Compiler'), findsOneWidget);
    expect(find.text('Output'), findsOneWidget);
    expect(find.text('Run'), findsOneWidget);
  });

  testWidgets('renders Mobile tabbed IDE workspace cleanly', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const FlutterLabCompilerApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Editor'), findsOneWidget);
    expect(find.text('Console'), findsOneWidget);
    expect(find.text('Input/Flags'), findsOneWidget);
  });
}
