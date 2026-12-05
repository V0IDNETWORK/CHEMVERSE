# CHEMVERSE 0.5.1 — Element Intelligence and Mobile Table Review

Review date: 5 December 2026  
Scope: the existing CHEMVERSE Flutter repository, periodic-table data and generator, all Dart source and test files, localization resources, dependencies/configuration, and documentation. This is a source-level review, not a claim of a successful Flutter build.

## Repository snapshot

- 36 Dart files under `lib/` and 15 Dart files under `test/` (including the shared test fixture; 14 `*_test.dart` suites; 51 Dart files total, 7,296 lines at this review).
- The app remains Flutter/Dart with Riverpod, Drift/SQLite schema, Dio, SharedPreferences, Flutter localization/ARB, and Canvas-based 2D rendering.
- The seed contains 118 ordered element records and two source records (CIAAW and IUPAC).
- No `pubspec.lock` or platform runner directories (`android/`, `ios/`, `windows/`, `linux/`, `macos/`, `web/`) are present in this repository snapshot.
- Flutter and Dart executables are not installed in the authoring environment.

## Reference review: Zperiod

The public Zperiod experience was inspected for feature ideas: element profiles, category/phase presentation, ions, orbital exploration, emission spectra, calculators, and worksheet/practice workflows. Its current website explicitly labels the browser workspace “Desktop Experience Only”; it separately promotes an iPhone application. CHEMVERSE intentionally does not inherit the browser limitation: phone widths start in a searchable list mode, while the scientific 18-column grid is available in a bounded pan/zoom viewport. No Zperiod source code, text, branding, or visual assets were copied.

Reference URL: https://zperiod.app/?lang=fa

## Findings fixed in 0.5.1

1. **Lanthanoid and actinoid rows were shifted two columns left.** The detached rows previously occupied columns 2–15 despite La/Ac being in group 3. The generator now places Ce–Lu and Th–Lr in columns 4–17. Python and Dart validation/test sources assert the endpoint positions and La/Ac group-3 locations.
2. **Representative nuclide mass numbers were labelled as standard atomic weights.** The detail and comparison views now show `Aᵣ` as “Not assigned” when CIAAW does not assign a standard atomic weight, and show `[A]` under a separate “Representative nuclide mass number” field. This value is not used for molar-mass calculation.
3. **La/Ac block classification was not explicit.** The selected compact-table scheme places La and Ac in group 3 and marks them d-block; detached Ce–Lu and Th–Lr series are f-block. The convention is recorded and disclosed because group-3 placement is not uniform across periodic-table traditions.
4. **Per-value provenance was incomplete.** CIAAW weights now carry source name, URL and retrieval date; representative mass numbers carry IUPAC source name, URL and edition date. `ScientificValue<T>` supports both retrieval date and source edition date. Runtime validation checks each element-level source tuple against the versioned dataset source registry.
5. **Dataset loading did not expose a versioned root model.** `ElementRepository.loadDataset()` now returns an `ElementDataset` with version, updated date, sources, and classification note. `elementsProvider` is derived from the dataset provider.
6. **The periodic-table screen was too monolithic.** Table controls, grid, element details/list/comparison, and page state are separated into individual presentation files.
7. **The phone interaction needed a real alternative to the 18-column grid.** Phone widths default to the element-list mode; users can switch to the table in a bounded `InteractiveViewer` with pan, pinch zoom, zoom buttons and reset. Search normalizes Persian/Arabic character variants and Persian/Arabic digits, supports common monatomic-ion lookup, and supports `group:`, `period:`, and `block:` qualifiers.
8. **Missing spectra could be mistaken for omitted rendering.** Element profiles now say explicitly that no evaluated offline line dataset is bundled and link to the NIST ASD line-query page. No placeholder wavelength or intensity data is generated.
9. **2D educational features were not clearly separated from scientific computation.** A lightweight orbital-shape atlas and charge-to-electron-count helper are presented as educational/calculational aids with explicit limitations. The orbital drawing is not a computed wavefunction or element-specific electronic configuration; the ion helper does not assert stability or experimental existence.
10. **Import ordering was inconsistent with the repository lint rule.** Import directives were normalized; the structural audit checks order as well as relative-path resolution.
11. **Responsive and source-provenance regressions lacked direct test source.** Added dataset-loading and table-coordinate tests, plus phone/desktop responsive widget-test sources. These tests have not been run because the SDK is unavailable.

## Implemented in this increment

- Mobile-first periodic table, list/table mode switch, category chips, group/period/block filters, derived category counts, 2–4 element comparison, previous/next navigation, phone bottom sheet, desktop detail panel, conventional LTR grid geometry inside Persian RTL pages.
- Versioned 118-element identity/placement dataset with English/Persian names, categories, group/period/block, standard atomic weights where assigned, separate representative nuclide mass numbers, and field-level source metadata for those mass fields.
- Runtime dataset validator covering count/order, unique identifiers/names, category/block metadata, valid coordinates, long-form f-series placement, source tuple matching, and atomic-weight versus representative-mass semantics.
- Generic 2D orbital-shape illustrations and arithmetic ion electron counts.
- Honest empty-state UI and external NIST ASD link; no offline spectrum viewer or curated spectral-line data yet.
- Tests added for catalog normalization/filtering, dataset loading/provenance, table coordinates, and responsive layout.

## Checks actually executed here

| Check | Result |
|---|---|
| `python tooling/validate_seed_data.py` | **12/12 passed** |
| `python tooling/audit_source.py` | **Passed** — 51 Dart files scanned; 64 relative imports/parts checked; import order checked; Persian/English ARB keys matched 20/20; 118 element records found |
| `python -m py_compile tooling/*.py` | **Passed** |
| JSON parse of element dataset | **Passed** |
| Python source-generator execution | **Passed** — generated 118 records, dataset version 1.2.0 |
| ZIP integrity | **Passed** — final archive passed `unzip -t` with no corrupt entries |
| `dart format` / `flutter analyze` / `flutter test` | **Not run** — no Dart/Flutter SDK installed |
| Android/Desktop/Web release builds | **Not run** — no Flutter SDK and no platform runner directories |

The structural audit is a custom source-hygiene check. It checks delimiter balance, relative imports, directive order and ARB parity; it is not a Dart parser and cannot certify type correctness or compilation.

## Important data and feature limitations

- The 118 records are not yet complete scientific profiles. They cover element identity, names, display position/classification and selected atomic-weight/representative-mass fields only. Electron configurations, orbital occupations, isotopes/half-lives, radii, ionization energies, physical/chemical properties, discovery history, uses and safety still need evaluated field-level datasets.
- The generic orbital atlas is an educational 2D schematic; it is not computed from atomic wavefunctions and does not derive from the selected element's electron configuration.
- The ion helper calculates `electron count = Z − charge` for a bounded charge range. It is not an authoritative ion database and does not infer common ions, stability, oxidation states or ionic radii.
- No NIST spectral lines are bundled. The UI is a no-data state plus an external link, not an implemented spectroscopy viewer.
- The selected nonmetal scheme counts 20 elements by combining the `Nonmetal`, `Halogen`, and `Noble gas` categories; metalloids remain separate. This is a declared teaching convention, not a universal count.
- The 2D table supports a phone-first list plus a separate panning/zooming grid. Actual device gesture behavior, keyboard navigation, screen-reader behavior, golden screenshots and performance have not been run on devices.

## Required release gate on a Flutter-enabled machine

```bash
flutter --version
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --reporter expanded
flutter build apk --release
```

Generate platform runners before target-specific builds if needed. Build Windows on Windows, iOS/macOS on macOS, and Linux with the required GTK/CMake toolchain. Do not treat this source increment as a verified release until the relevant commands have actually passed.
