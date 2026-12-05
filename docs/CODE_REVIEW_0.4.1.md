# CHEMVERSE 0.4.1 — Source Review and Reliability Notes

Review date: 5 December 2026  
Scope: the complete checked-in Dart application and test source, localization resources, dependency/configuration files, scientific seed data, and project documentation.

## Review coverage

- 36 Dart files across `lib/` and `test/` (4,912 source lines at review time).
- Formula parsing, exact rational arithmetic, molar mass, reaction balancing, limiting reagent and theoretical yield, solution calculations, ideal-gas calculations, acid/base equilibria, unit conversion, and the 2D molecular catalogue/renderer.
- UI state invalidation, controller disposal, startup preference restoration, language switching, responsive navigation, user-facing errors, creator attribution, and external-link/copy behavior.
- Both ARB files, `pubspec.yaml`, `l10n.yaml`, analysis options, CI configuration, relative Dart imports, and element data.

The source was scanned with a Dart-aware lexer for balanced delimiters; relative source imports were checked, with Flutter-generated localization and Drift files excluded because they are created by the documented generation steps. Persian and English ARB resources have matching keys. These checks do not substitute for Dart analyzer/compiler diagnostics.

## Findings fixed in 0.4.1

1. **Premature decimal rounding in stoichiometry.** Molar mass was formatted to 12 decimal places and reparsed before calculating amount/yield. The calculation now converts the exact rational value directly to `double` at the numerical boundary. Display rounding remains a presentation-only operation.
2. **Unnecessary overflow in dilution.** The dilution expression now divides the aliquot by final volume before multiplying by stock concentration, avoiding an avoidable intermediate overflow for valid finite results.
3. **Mobile navigation label width.** The five-item bottom navigation now uses compact bilingual labels; the wider desktop rail retains full labels.
4. **Small-screen visual contrast.** The hydrogen marker in the 2D molecular legend now has a theme-aware outline so it remains visible on both light and dark surfaces.
5. **Clipboard failure handling.** The About screen now reports clipboard errors instead of allowing a platform exception to escape silently.
6. **Startup preference Future handling.** Preference restoration is explicitly marked unawaited; failures still fall back to the in-memory defaults without blocking the app indefinitely.
7. **Import ordering.** Leading import directives in the checked Dart sources have been normalized for the configured ordering lint.
8. **Documentation drift.** The roadmap now correctly reports monoprotic weak-acid/base equilibrium as implemented, while polyprotic equilibrium, titration curves, uncertainty propagation, and significant figures remain future work.
9. **Formula ambiguity documentation.** Common monatomic ion forms (`Fe3+`, `Ca2+`) are documented alongside caret notation. The ambiguous `H2+` token is explicitly documented; use `H2^+` when intending a molecular hydrogen cation.

## Earlier defects retained as regression coverage

- Charge suffix parsing distinguishes common monatomic ions from atom-count suffixes, while keeping group multipliers intact in forms such as `Al(OH)4-`.
- Compact reaction splitting guards leading/trailing plus signs and accepts spaced ionic separators.
- Repeated species on one reaction side are rejected instead of silently colliding in the mass-input map.
- Changing reaction/calculator inputs clears stale results; owned text controllers are disposed by their state objects.
- Weak monoprotic acid/base pH includes water autoionization and uses a bracketed logarithmic-space numerical solve.
- Unit conversion rejects incompatible dimensions and temperatures below absolute zero.
- Standard atomic-weight values remain separate from representative isotope mass numbers; unavailable standard weights are not silently replaced with bracketed values.

## Checks executed in this environment

| Check | Result |
|---|---|
| Independent periodic-table seed validation | 7/7 passed |
| Python unit-test discovery for seed validator | 7/7 passed |
| Python tooling bytecode compilation | Passed |
| Dart-aware delimiter scan | Passed for 36 Dart files |
| Relative source import check | Passed; generated files intentionally excluded |
| Persian/English ARB key parity | Passed; 20 shared localized keys |
| `pubspec.yaml` and localization configuration parse | Passed |
| Archive integrity | Passed (`unzip -t` after packaging) |

## Not verified / known limitations

- **Flutter and Dart SDKs are absent in the authoring environment.** Consequently, `flutter pub get`, `dart run build_runner`, `flutter gen-l10n`, `flutter analyze`, `flutter test`, and native/web builds could not be executed here. No claim is made that the Dart code compiles or that Dart tests pass.
- The generated files `lib/l10n/app_localizations.dart` and `lib/core/database/app_database.g.dart` are not source-controlled; the documented generation commands and CI workflow create them.
- Platform runner directories and platform-specific release signing/configuration are not included yet.
- Equation balancing deliberately limits underdetermined systems to at most three free variables and searches a bounded set of free coefficients. It reports failure outside this search rather than inventing a balance.
- Weak-acid/base pH assumes a monoprotic ideal aqueous system at 25 °C. Activity coefficients, ionic strength, polyprotic equilibria and temperature-dependent constants are not modeled.
- Molecular structures are lightweight 2D educational schematics. They are not optimized coordinates, 3D models, electron-density maps or quantum-chemistry output.
- The element seed is a source-backed identity/atomic-weight foundation, not the full 118-element encyclopedia requested in the product vision. Spectral values, detailed element properties, compound/reaction databases, exports, sync, lessons and AI are not claimed as completed.

## Required release gate on a Flutter-enabled machine

```bash
flutter --version
flutter create . --platforms=android,ios,windows,linux,macos,web
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze
flutter test --reporter expanded
```

Only after the analyzer, tests, and target-platform builds complete successfully should 0.4.1 be treated as a verified Flutter release.
