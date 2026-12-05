# CHEMVERSE 0.9.1 — Build and analyzer fixes

## Source changes

1. `lib/core/theme/chemverse_theme.dart`
   - Added `static const Color amber = Color(0xFFFFC66D)` to the existing shared design-token palette.
   - This keeps the assistant's warning/disclaimer surfaces and offline/error iconography on one shared, compile-time constant accent.

2. `lib/features/assistant/domain/chemistry_assistant_engine.dart`
   - Captures `result.multiplier` from `MolecularFormulaResult` and uses it in all molecular-formula explanation text.
   - Replaces the undefined `IonElectronCalculator.calculate` symbol with the actual existing API `IonElectronResult.calculate`.
   - The existing `ion_electron_calculator.dart` import already provides `IonElectronResult`; no duplicate calculator was introduced.

3. `lib/features/equation_balancer/domain/equation_balancer.dart`
   - After the recursive search, copies nullable `best` into a final local, checks it for null, and returns the promoted non-null local.
   - Search strategy, positive-integer constraints, minimal-sum selection, and the original exception message remain unchanged.

4. `test/features/assistant/chemistry_assistant_engine_test.dart`
   - Adds assertions that the molecular-formula explanation uses the actual multiplier (6 for CH2O → C6H12O6).
   - Existing tests already cover Fe3+ electron-count routing through the assistant and direct `IonElectronResult` charge behavior.

5. `test/core/chemverse_theme_test.dart`
   - Adds a regression test for the shared amber token.

6. `test/widget_test.dart`
   - Adds a smoke test for the current `ChemverseApp` shell. This replaces the stale `MyApp` target reported by the local analyzer log; the uploaded archive did not contain this file, so the replacement is included for copy/overwrite into the working project.

## Generated Drift source

`lib/core/database/app_database.dart` declares `part 'app_database.g.dart'`. The generated file is ignored by `.gitignore` intentionally. It must be produced from the Drift schema using:

```bash
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze
flutter test
flutter build apk --debug
```

Do not hand-write a placeholder `app_database.g.dart`. The existing CI workflow already runs the Drift generator and localization generator before analysis and tests.

## Verification performed in this environment

- `python3 -m py_compile tooling/*.py` — passed.
- `python3 tooling/audit_source.py` — passed; 81 Dart source/test files scanned, 91 relative imports/parts checked, Persian/English ARB parity 125/125, zero legacy Material imports, 118 element records checked.
- `python3 tooling/validate_seed_data.py` — all 12 dataset tests passed.
- Targeted source assertions for the amber token, real ion API, result multiplier, absence of stale `$k` interpolation, promoted non-null equation result, and `ChemverseApp` smoke test — all passed.
- ZIP integrity check — passed.

## Not executed

The environment has neither `flutter` nor `dart` on `PATH`. The following commands were attempted and each returned exit code 127 (`command not found`): `flutter pub get`, `dart run build_runner build --delete-conflicting-outputs`, `flutter gen-l10n`, `flutter analyze`, and `flutter build apk --debug`.

Consequently, this package is source-patched and structurally audited, but a successful Dart analyzer run, test run, and Android debug build are **not claimed**. Run the commands above on a Flutter 3.50.1 / Dart 3.14.0 machine with the Android SDK installed.
