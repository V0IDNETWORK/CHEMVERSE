import 'dart:ui' as ui;

import 'package:chemverse/features/assistant/presentation/chemistry_assistant_screen.dart';
import 'package:chemverse/features/periodic_table/data/element_providers.dart';
import 'package:chemverse/l10n/app_localizations.dart';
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
          locale: Locale(isPersian ? 'fa' : 'en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(useMaterial3: true),
          home: ChemistryAssistantScreen(
            onToggleLocale: () {},
            onToggleTheme: () {},
          ),
        ),
      );

  testWidgets('assistant welcome screen fits 320px Persian and English phones', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final width in <double>[320, 360, 375, 390, 414, 430, 600, 768, 1024, 1280]) {
      tester.view.physicalSize = ui.Size(width, width >= 768 ? 900 : 760);
      for (final isPersian in <bool>[true, false]) {
        await tester.pumpWidget(buildSubject(isPersian: isPersian));
        await tester.pumpAndSettle();
        expect(
          find.text(isPersian ? 'دستیار شیمی' : 'Chemistry Assistant'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull,
            reason: 'Assistant overflow at width=$width, fa=$isPersian');
      }
    }
  });
}
