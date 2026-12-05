import 'dart:ui' as ui;

import 'package:chemverse/features/learning/data/learning_progress_provider.dart';
import 'package:chemverse/features/learning/data/learning_progress_store.dart';
import 'package:chemverse/features/learning/presentation/learning_studio_screen.dart';
import 'package:chemverse/features/periodic_table/data/element_providers.dart';
import 'package:chemverse/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../test_elements.dart';

class _MemoryProgressStorage implements LearningProgressStorage {
  final Map<String, String> values = {};

  @override
  Future<String?> readString(String key) async => values[key];

  @override
  Future<void> writeString(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  Widget buildSubject({
    required bool isPersian,
    _MemoryProgressStorage? storage,
    VoidCallback? onToggleLocale,
    VoidCallback? onToggleTheme,
  }) => ProviderScope(
        overrides: [
          elementsProvider.overrideWith((ref) async => testElements),
          learningProgressStoreProvider.overrideWithValue(
            LearningProgressStore(storage ?? _MemoryProgressStorage()),
          ),
        ],
        child: MaterialApp(
          locale: Locale(isPersian ? 'fa' : 'en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          theme: ThemeData(useMaterial3: true),
          home: LearningStudioScreen(
            onToggleLocale: onToggleLocale,
            onToggleTheme: onToggleTheme,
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

  testWidgets('Persian learning home fits a compact phone', (tester) async {
    await setViewport(tester, 320, 640);
    await tester.pumpWidget(buildSubject(isPersian: true));
    await tester.pumpAndSettle();

    expect(find.text('آکادمی CHEMVERSE'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('آکادمی CHEMVERSE'))),
      TextDirection.rtl,
    );
    expect(find.text('آزمون عناصر'), findsOneWidget);
    expect(find.text('فلش‌کارت عناصر'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('English quiz can start and accept an answer on a phone', (
    tester,
  ) async {
    await setViewport(tester, 390, 844);
    await tester.pumpWidget(buildSubject(isPersian: false));
    await tester.pumpAndSettle();
    expect(
      Directionality.of(tester.element(find.text('CHEMVERSE Academy'))),
      TextDirection.ltr,
    );

    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Check answer'), findsOneWidget);

    await tester.tap(find.byType(InkWell).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Persian and English home layouts stay usable across widths', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    for (final width in <double>[
      320, 360, 375, 390, 414, 430, 600, 768, 1024, 1280,
    ]) {
      tester.view.physicalSize = ui.Size(width, 900);
      for (final isPersian in <bool>[true, false]) {
        await tester.pumpWidget(buildSubject(isPersian: isPersian));
        await tester.pumpAndSettle();
        expect(
          tester.takeException(),
          isNull,
          reason: 'Unexpected layout exception at width $width, fa=$isPersian',
        );
        expect(find.text(isPersian ? 'آزمون عناصر' : 'Element quiz'), findsOneWidget);
      }
    }
  });

  testWidgets('a five-question quiz reaches results and stores progress', (
    tester,
  ) async {
    await setViewport(tester, 390, 844);
    final storage = _MemoryProgressStorage();
    await tester.pumpWidget(
      buildSubject(isPersian: false, storage: storage),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start quiz'));
    await tester.pumpAndSettle();

    for (var index = 0; index < 5; index++) {
      await tester.tap(find.byType(InkWell).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Check answer'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(index == 4 ? 'View result' : 'Next question'),
      );
      await tester.pumpAndSettle();
    }

    expect(find.text('Quiz completed'), findsOneWidget);
    final progress = await LearningProgressStore(storage).read();
    expect(progress.completedQuizzes, 1);
    expect(progress.bestPercentage, inInclusiveRange(0, 100));
    expect(tester.takeException(), isNull);
  });


  testWidgets('Academy exposes localized language and theme controls', (
    tester,
  ) async {
    await setViewport(tester, 390, 844);
    var localeToggles = 0;
    var themeToggles = 0;
    await tester.pumpWidget(
      buildSubject(
        isPersian: true,
        onToggleLocale: () => localeToggles++,
        onToggleTheme: () => themeToggles++,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('تغییر زبان به انگلیسی'));
    await tester.tap(find.byTooltip('تغییر پوسته به حالت تاریک'));
    expect(localeToggles, 1);
    expect(themeToggles, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('flashcards reveal element position data', (tester) async {
    await setViewport(tester, 768, 1024);
    await tester.pumpWidget(buildSubject(isPersian: true));
    await tester.pumpAndSettle();

    await tester.tap(find.text('شروع مرور'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('برای نمایش جزئیات لمس کنید'));
    await tester.pumpAndSettle();

    expect(find.text('عدد اتمی'), findsOneWidget);
    expect(find.text('بلوک'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
