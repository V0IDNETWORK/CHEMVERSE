# CHEMVERSE Engineering Review — 0.6.2

**Review date:** 5 December 2026  
**Scope:** Existing Flutter repository, all Dart source files, scientific seed-data validators, bilingual resources, Academy feature, responsive widget-test sources, standalone Material UI migration, CI workflow, and release prerequisites.

## Executive summary

Version **0.6.2** extends the existing CHEMVERSE Flutter codebase with an offline bilingual Chemistry Academy. The increment adds a deterministic element-question engine, multi-choice quiz flow, feedback/explanations, flashcards, local progress, responsive layouts, accessible card reveal semantics, and centralized Persian/English Academy copy. It preserves the existing periodic table, scientific calculators, equation balancer, lab tools, 2D molecule viewer and source-aware element data.

The implementation remains Flutter/Dart. No 3D engine, native graphics layer, chart package, downloaded image collection, or new heavy runtime dependency was added. Academy visuals use the standalone `material_ui` widget library and a small amount of Flutter-native animation.

This is a **source increment**, not a verified installable release: Flutter and Dart are unavailable in the authoring runtime, so compiler, formatter, analyzer, widget/unit test execution and release builds could not be run.

## Repository inspection and review method

- **64 Dart files**: 45 under `lib/` and 19 under `test/`.
- **9,475 lines** of Dart across application and test source at review time.
- The repository-wide structural audit scans every Dart file for delimiter/string/comment balance, checks relative `import`/`export`/`part` references, and verifies ordering of import directives. This is a source-hygiene scanner, not a Dart parser.
- Focused engineering review covered the question-generation invariants, quiz state transitions, progress persistence/failure behavior, localization usage, route callbacks, responsive widget composition and existing data validation paths.
- The largest current source files include `advanced_laboratory_screen.dart` (1,024 lines), `about_screen.dart` (537), `periodic_table_element_views.dart` (465), `periodic_table_screen.dart` (392), `learning_home_panel.dart` (388), `learning_quiz_panel.dart` (373), and `equation_balancer.dart` (361). The lab screen and About screen remain refactoring candidates.
- The Persian and English ARB files contain **81 matching localization keys each**. The structural audit checks key parity, placeholder declarations, placeholder parity and references to `localization.<key>` in application source. The new Academy copy, explanations, accessibility label, empty/error messages, and app-bar language/theme tooltips use generated localization getters. Older screens still contain some paired Persian/English literals; centralization across the entire legacy UI remains technical debt.
- No `pubspec.lock` or generated localization/Drift source is checked in. `flutter gen-l10n` and Drift code generation are part of CI, but a lockfile must be resolved and committed on a Flutter-enabled machine before a reproducible release build.
- Platform runner directories (`android/`, `ios/`, `windows/`, `linux/`, `macos/`, `web/`) are absent from this source package. Generate/configure those on an appropriate Flutter host before platform builds.

## Implemented in 0.6.2

### Standalone Material UI migration

- Replaced all 22 legacy `package:flutter/material.dart` imports in application and test code with `package:material_ui/material_ui.dart`.
- Added `material_ui: ^1.12.0`; CI uses Flutter 3.50.1 / Dart 3.14.0.
- Replaced legacy `flutter_localizations` Material/Widgets/Cupertino delegate references with `GlobalMaterialLocalizations.delegates` from `material_ui` in the app and Academy test host. This delegate bundle supplies the related Material, Widgets and Cupertino localization delegates.
- Added the Flutter 3.50 `gen-l10n` deprecation header documented by Flutter. No compatibility bridge was added because the app does not currently use third-party UI widgets or API signatures coupled to the legacy Material types. This must be revisited if such dependencies are introduced.

### CHEMVERSE Academy

- Offline four-option quizzes cover element symbol, atomic number, periodic group, period and block.
- UI offers 5, 10 and 20 questions; the pure-Dart engine accepts 1–30 questions.
- All prompts, options and explanations are built from the bundled element catalogue or explicitly declared group/period/block domains. The engine does not invent element properties.
- Atomic numbers and symbols must be unique before question generation. A malformed catalogue produces a localized failure message instead of ambiguous questions.
- Elements without group metadata are excluded from group prompts; other supported quiz topics remain usable and requested question count is preserved.
- Deterministic seeds allow repeatable engine tests; an interactive session uses a per-session seed.
- Answer selection locks after checking, reveals correctness and explanation, updates a progress bar, and leads to a result page.
- Flashcards expose element name, symbol, atomic number, group/f-block status, period and block. The reveal control has a localized semantics label and action for assistive technology.
- Best score and completed-quiz count are persisted together in one local `SharedPreferencesAsync` JSON record. This is aggregate local progress only, not an account, cloud sync, answer history or per-topic mastery model.
- The Academy is a separate route with its own `Scaffold` and `AppBar`. It derives locale from current Flutter `Localizations`, inherits the active theme and calls the root app callbacks for live language/theme changes.
- Academy home, quiz, result and flashcard copy use paired ARB resources; Persian digits are localized while chemical symbols and identifiers keep LTR presentation.

### Defects and robustness improvements addressed

1. **Progress write failure:** a write exception no longer hides the just-completed session's score. The current session displays the result; the code explicitly does not promise persistence after restart when storage fails.
2. **Corrupt progress data:** malformed JSON, invalid types, negative counts and percentages outside 0–100 now fall back to a clean empty progress state rather than being normalized into plausible values.
3. **Ambiguous quiz data:** duplicate atomic numbers or symbols are rejected before question generation.
4. **Absent group metadata:** group prompts are generated only from records with an actual group; no empty-pool index access is allowed.
5. **Empty or invalid catalogue paths:** quiz creation and flashcard entry show localized messages instead of throwing uncaught range/index errors.
6. **Empty result division:** result/progress rendering guards against a zero-question denominator and bounds the displayed correct count.
7. **Stale locale in pushed route:** the Academy reads the active locale from the localization tree, not only from the boolean captured at navigation time.
8. **Scattered Academy strings:** question prompts, explanations, block labels, accessibility copy, error messages and language/theme tooltips moved into ARB resources. The source audit now verifies ARB keys/placeholders and references.
9. **Narrow-screen cards:** study cards have more vertical room on phone widths; a responsive test matrix covers 320–1,280 logical pixels in both locales.
10. **Prior lab regressions remain addressed:** conversion rejects invalid negative mass/volume/pressure/amount inputs, custom unit scales are validated, and dilution output is described as nominal volume difference to the final mark—not exact solvent-addition volume.
11. **Prior scientific-data fixes remain:** period-6/7 f-series continuation rows occupy columns 4–17, La/Ac remain in group 3 under the documented CHEMVERSE convention, and representative nuclide mass numbers are distinct from standard atomic weights.

## Test sources added

The four Academy test files contain **20 test cases**:

- 7 engine tests: requested question count, four unique options, reproducible seeded generation, five-topic coverage, valid group target elements, graceful no-group catalogues, and duplicate/invalid source rejection.
- 5 persistence tests: completed quiz count, best-score preservation, corrupt JSON, write failure behavior and invalid percentages.
- 2 numeral-formatting tests: Persian numerals and Latin numerals.
- 6 widget tests: 320 px Persian home, English quiz interaction, localized Academy language/theme controls, bilingual width matrix (320, 360, 375, 390, 414, 430, 600, 768, 1024 and 1280), five-question completion with local progress storage, and flashcard reveal semantics/data.

These tests are **written but not executed** in this environment. In particular, the source has not yet been checked by the Dart analyzer or compiled by Flutter; widget-test source is not evidence that every responsive width has passed at runtime.

## Checks actually executed

After the Material migration, source audit reports zero `package:flutter/material.dart` and zero `package:flutter_localizations/flutter_localizations.dart` imports in application/test source. All 22 Material UI imports now target the standalone `material_ui` package. The generated localization code still requires the SDK `flutter_localizations` package; the app intentionally uses the new `material_ui` localization delegate bundle instead of the deprecated SDK Material delegates.

| Check | Result | What it establishes |
|---|---|---|
| `python3 tooling/audit_source.py` | PASS | 64 Dart source files scanned; 81 relative import/part paths resolve; import order checked; zero legacy Material/localization imports; standalone material_ui dependency/delegates and Flutter 3.50.1 CI pin checked; 81/81 ARB keys match; placeholders and source localization references checked; 118 element records detected |
| `python3 tooling/validate_seed_data.py` | PASS | 12 independent element dataset checks pass, including identity, classification, cell positions, f-series rows, weight semantics and source metadata |
| `python3 -m py_compile tooling/*.py` | PASS | Python tooling syntax is valid |
| JSON parse for element data and both ARB files | PASS | JSON syntax valid |
| TODO/FIXME/print source scan | PASS | No matching TODO/FIXME/HACK markers or `print()` calls in `lib/` or `test/` |
| `dart format` | NOT RUN | Dart SDK not installed |
| `flutter analyze` | NOT RUN | Flutter/Dart SDK not installed |
| `flutter test` | NOT RUN | Flutter/Dart SDK not installed |
| Android/Desktop/Web builds | NOT RUN | SDK unavailable and platform runner directories absent |

The Python structural audit is not a Dart parser, formatter, type checker, analyzer, compiler, or substitute for Flutter tests. No APK/AAB or cross-platform build is claimed.

## Toolchain and release prerequisites

The repository targets **Flutter 3.50.1 / Dart 3.14.0** (3.50.0 is the base stable release announced 11 November 2026; 3.50.1 is the subsequent stable hotfix). CI is pinned to 3.50.1. The official Flutter migration guide states that in-SDK Material/Cupertino libraries were formally deprecated in Flutter 3.50, so all app and test imports were moved to `package:material_ui/material_ui.dart` and `material_ui: ^1.12.0` was added. The root app and Academy widget tests use `GlobalMaterialLocalizations.delegates`, which also supplies Widgets and Cupertino delegates. `l10n.yaml` adds the documented generated-file deprecation header because Flutter 3.50 `gen-l10n` still references the legacy delegates. The `flutter_localizations` SDK dependency remains for generated localization code, but app source no longer imports its deprecated Material delegates. Sources: [Flutter 3.50.1 changelog](https://github.com/flutter/flutter/blob/master/CHANGELOG.md), [Flutter 3.50 Material UI migration guide](https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui), [material_ui 1.12.0](https://pub.dev/packages/material_ui/versions/1.12.0).

Before a release:

1. Install Flutter 3.50.1 (Dart 3.14.0) and run `flutter doctor -v`.
2. Generate the missing platform projects with `flutter create . --platforms=android,ios,windows,linux,macos,web`, preserving any platform customizations if those directories have since been created elsewhere.
3. Run `flutter pub get`; inspect and commit `pubspec.lock`.
4. Run `dart run build_runner build --delete-conflicting-outputs` and `flutter gen-l10n`.
5. Run `dart format .`, `flutter analyze`, and `flutter test --reporter expanded`; fix every analyzer/test failure and rerun the complete suite.
6. Build Android on a supported Android SDK host; build iOS/macOS on macOS/Xcode; build Windows on Windows; build Linux on a Linux desktop toolchain; build Web after adding the required Drift SQLite WASM/worker assets.
7. Run responsive/golden tests and accessibility/RTL/LTR checks on actual Flutter runners and at least one physical Android phone.

## Remaining engineering risks and next work

1. Split the 1,024-line `advanced_laboratory_screen.dart` into smaller, feature-owned panels without changing calculation domain APIs.
2. Continue moving older screen copy into generated ARB localization; the 81-key parity audit currently verifies only keys used through `localization.<key>` and does not prove every legacy string is externalized.
3. Extend the Academy with reviewed bilingual lessons, sourced explanations, topic-specific question banks, spaced repetition, and richer progress analytics. Present Academy learning content is limited to the bundled element properties (symbol, atomic number, group, period and block).
4. Complete source-backed 118-element profiles: electron configurations, orbital occupancy, isotope abundance/half-life, radii, ionization energies, physical/chemical properties, safety and discovery metadata all need field-level provenance before publication.
5. Import evaluated NIST ASD spectral lines/levels with query and dataset provenance, air/vacuum distinction and intensity semantics; then build the 2D spectrum plot. The existing spectrum surface must remain a no-data state until real data is available.
6. Add a 2D Lewis/VSEPR editor and source-grounded orbital density visualizations only where numerical data supports them; do not present schematic drawings as calculated wavefunctions.
7. Complete platform projects, Drift Web WASM/worker configuration, migrations, export workflows, offline sync, accessibility and native release builds.

## Release statement

**CHEMVERSE 0.6.2 is a source package prepared for Flutter-enabled verification, not an installable release proven by this environment.** Structural and scientific seed checks listed above passed. Dart formatting, code generation, Dart analyzer, Flutter unit/widget tests and platform builds remain unverified and are mandatory before distribution.
