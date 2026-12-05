import 'dart:ui' as ui;

import 'package:chemverse/features/periodic_table/data/element_providers.dart';
import 'package:chemverse/features/periodic_table/presentation/periodic_table_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_elements.dart';

void main() {
  Widget buildSubject({required bool isPersian}) => ProviderScope(
        overrides: [
          elementsProvider.overrideWith((ref) async => testElements),
        ],
        child: MaterialApp(
          home: Directionality(
            textDirection: isPersian ? TextDirection.rtl : TextDirection.ltr,
            child: PeriodicTableScreen(isPersian: isPersian),
          ),
        ),
      );

  Future<void> setViewport(
    WidgetTester tester,
    double width,
    double height,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = ui.Size(width, height);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  testWidgets('phone width starts in the accessible element-list mode', (
    tester,
  ) async {
    await setViewport(tester, 320, 640);
    await tester.pumpWidget(buildSubject(isPersian: true));
    await tester.pumpAndSettle();

    expect(find.text('فهرست'), findsOneWidget);
    expect(find.text('هیدروژن'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('phone can switch to bounded table mode without overflow', (
    tester,
  ) async {
    await setViewport(tester, 390, 844);
    await tester.pumpWidget(buildSubject(isPersian: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Table'));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('desktop starts with conventional periodic table geometry', (
    tester,
  ) async {
    await setViewport(tester, 1280, 800);
    await tester.pumpWidget(buildSubject(isPersian: false));
    await tester.pumpAndSettle();

    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(find.text('Standard table · groups 1–18'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
