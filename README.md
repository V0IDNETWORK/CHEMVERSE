# CHEMVERSE

**Cross-platform chemistry workspace · mobile-first scientific upgrade 0.9.0**

CHEMVERSE is a Flutter/Dart application scaffold built around scientific provenance and deterministic chemistry calculations. This repository contains implemented, testable application slices—not a claim that the full product brief is already complete. Platform runners and generated sources must be created on a Flutter-enabled host before the first native run, as documented below.

## Implemented in this foundation

- Responsive Flutter shell with dark/light themes and Persian RTL / English LTR switching.
- Offline seed dataset for all 118 recognized elements, with period/group/table position, block, category, Persian and English names, CIAAW 2024 abridged standard atomic weights and uncertainty where assigned, and a separate representative mass number where no standard atomic weight is assigned.
- Mobile-first periodic-table experience: phone list mode by default, an independently bounded 18-column zoom/pan table, group/period/block filters, accessible element selection, previous/next navigation, and 2–4 element comparison. The f-series is positioned beneath groups 4–17 while La/Ac remain in group 3.
- Chemical formula parser supporting nested `()` and `[]`, atom/group multipliers, hydrate dot notation, and common explicit ionic charge suffixes.
- Molar-mass calculation using exact rational arithmetic from the nominal CIAAW abridged values.
- Chemical equation balancing through rational row reduction, integer coefficient normalization, atom/charge conservation checking, and support for explicit electron species. Existing coefficients are validated but recalculated rather than trusted.
- Limiting-reactant and theoretical-yield calculations from a balanced reaction and user-entered reactant masses, including phase-label handling.
- Solution tools for molarity, dilution, and solute mass required for a target concentration.
- Ideal-gas solver for pressure, volume, amount, or temperature using explicitly labeled units.
- Thermodynamics tools: Gibbs free-energy change (ΔG = ΔH − TΔS) from user-supplied values, plus constant-specific-heat calorimetry (q = mcΔT). Units and model limits are explicit; no experimental or reaction data are invented.
- Acid/base pH for strong acid/base solutions (including water autoionization), monoprotic weak acid/base equilibria solved numerically with water autoionization, and buffer pH using Henderson–Hasselbalch. Model assumptions are surfaced in the UI.
- Lightweight 2D molecular structure viewer for water, carbon dioxide, ammonia, methane, ethene, and benzene. Structures are drawn with Flutter Canvas/CustomPainter; no 3D engine or external graphics package is used.
- Lightweight 2D orbital atlas for educational angular-shape schematics (s, p, d and projected f views). It is clearly labelled as a simplified illustration, not a computed wavefunction or a shape specific to the selected element.
- Charge-to-electron-count helper for selected element ions; it computes arithmetic electron count only and does not assert that a proposed ion is stable or commonly observed.
- NIST Atomic Spectra Database link and explicit empty state; no line positions or intensities are fabricated or bundled as completed spectra.
- Scientific unit converter for mass, volume, pressure, temperature, amount of substance, and energy; affine Celsius/Fahrenheit/Kelvin conversion rejects temperatures below absolute zero.
- Drift database schema for calculation history, favorites, and saved compounds.
- Dio/PubChem client foundation for optional online data refresh, with a corrected relative endpoint path.
- Persisted language and theme preferences through the platform shared-preferences plugin.
- Offline CHEMVERSE Chemistry Assistant: bilingual, deterministic, tool-driven chat that routes supported requests into verified domain calculators instead of fabricating numerical answers. Supports molar mass, balanced reactions, selected stoichiometry, pH / weak-acid-base / buffers, ideal gas, molarity, dilution, solution-preparation mass, moles/mass/particle count, unit conversion, photon energy, Gibbs free-energy change from supplied ΔH/ΔS/T, calorimetry q=mcΔT, Beer–Lambert absorbance/concentration, ionic electron counts, empirical and molecular formulas, mass composition, element lookup, and a reviewed bilingual glossary. It explicitly declines unsupported scientific claims.
- Offline CHEMVERSE Academy: seeded multiple-choice element quizzes (symbol, atomic number, group, period, block), localized question and answer explanations, interactive element flashcards with accessible reveal actions, and locally persisted best score / completed-quiz count. Academy copy is sourced from matching Persian/English ARB resources, with localized error and app-bar tooltips, Persian numerals, and live app-level language/theme controls.
- About screen with the supplied creator identity, GitHub link, project acknowledgments, and authoritative scientific source links.
- Element profile improvements: explicit standard atomic-weight status versus representative nuclide mass number, source URL and retrieval/edition metadata, a lightweight 2D orbital-shape atlas, an ion electron-count helper that does not imply ion stability, and a no-fabrication NIST spectrum reference state.
- Polished dark/light themes, responsive navigation, phone-friendly card proportions, and a mobile-width-aware molecular canvas.
- Mass-composition toolkit: theoretical percentage composition, empirical formula from complete mass percentages, and molecular formula from an empirical formula plus a user-supplied molar mass with explicit tolerance and assumptions.
- Basic spectrophotometry: Beer–Lambert forward/inverse calculations with explicit path-length and absorptivity units, and surfaced linearity limitations.
- Constant-specific-heat calorimetry: q=mcΔT using user-supplied mass, specific heat and temperature difference, with sign convention and model limitations.
- Regression-test source for formula parsing/ionic charges, equation balancing, numerical edge cases, solution/stoichiometry calculations, acid/base equilibria, unit conversion, rational arithmetic, dataset loading/provenance, responsive periodic-table layouts, bilingual assistant routing, molecular-formula inference, calorimetry, Beer–Lambert calculations, and assistant mobile/tablet/desktop viewports.

## Environment requirements

The repository was updated in an environment that had **no Flutter or Dart SDK installed** and no outbound DNS access. The Flutter app and Dart tests therefore could not be compiled or run in that environment. Source-level inspection and the independent Python dataset validator were run; these do not replace `flutter analyze` or `flutter test`. The SDK/package versions below were checked against public release/package pages on 5 December 2026.

- Flutter 3.50.1 (Dart 3.14.0) or newer compatible stable release
- `material_ui: ^1.12.0` for the standalone Material design system (the in-SDK Material library is deprecated from Flutter 3.50)
- Android Studio / Android SDK for Android builds
- Xcode 27 for iOS and macOS builds (macOS host required)
- Visual Studio with C++ desktop workload for Windows builds
- Clang/CMake/Ninja and GTK development packages for Linux desktop builds
- Chrome or another supported browser for Flutter Web

## Quick start

```bash
flutter --version
flutter create . --platforms=android,ios,windows,linux,macos,web
flutter pub get

dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter analyze
flutter test
flutter run
```

**Important:** `app_database.g.dart` and `app_localizations.dart` are generated files and are intentionally excluded from version control. On a fresh checkout, run `flutter pub get`, then both generators (`build_runner` and `gen-l10n`) before `flutter analyze` or any build. Running the analyzer before Drift code generation produces a missing-part error for `app_database.g.dart`; do not create that generated file by hand.

The `flutter create` command is needed once to generate the platform runner folders. Existing platform folders should be retained when creating a new project; do not overwrite custom platform configuration in a later phase.

For a specific target:

```bash
flutter run -d chrome
flutter run -d windows
flutter build apk --release
flutter build appbundle --release
flutter build web --release
```

The iOS/macOS and native desktop builds must be produced on their supported host operating systems. This environment could not produce any of those builds.

## Reliability review

The current engineering review for 0.9.0 is documented in [`docs/ENGINEERING_REVIEW_0.9.0.md`](docs/ENGINEERING_REVIEW_0.9.0.md). The offline assistant command grammar and scientific limitations are recorded in [`docs/CHEMISTRY_ASSISTANT_0.9.0.md`](docs/CHEMISTRY_ASSISTANT_0.9.0.md). Earlier code-review notes are available in [`docs/CODE_REVIEW_0.5.1.md`](docs/CODE_REVIEW_0.5.1.md) and [`docs/CODE_REVIEW_0.4.1.md`](docs/CODE_REVIEW_0.4.1.md). Reports distinguish checks that actually ran from Flutter/Dart tests and builds that still require a Flutter-enabled machine.

## Repository layout

```text
assets/data/elements.json
lib/
  app/                     app shell and screens
  core/
    database/              Drift schema
    networking/            PubChem client
    science/               exact rational arithmetic
    theme/                 design tokens and themes
    widgets/               shared UI primitives
  features/
    periodic_table/        element model, seed repository, table UI
    calculators/           formula parser, molar mass, and composition tools
    equation_balancer/     exact balancing engine
    laboratory/            stoichiometry, solutions, ideal gas, strong/weak acid-base, unit conversion, 2D molecules
    learning/              offline element quiz, flashcards and local progress
    assistant/             offline bilingual tool-driven chemistry assistant
  l10n/                    Persian and English ARB resources
test/                      Dart/Flutter unit and responsive widget tests (lab + Academy + assistant regression cases)
tooling/                   reproducible data-seed generator and validators
docs/                      architecture, provenance and roadmap
```

## Scientific behavior and limitations

- Standard atomic weights are based on the CIAAW **Abridged Standard Atomic Weights 2024** table. Nominal values, listed uncertainties, per-value source URLs and retrieval dates are kept separately. The calculation uses the nominal value; it does not claim that a variable natural-isotopic composition has one universal exact mass.
- When CIAAW has no standard atomic weight (for example Tc and many radioactive elements), the data model keeps `standardAtomicWeight: null`. A representative IUPAC nuclide mass number is stored as a separate field with its own source and edition metadata; the element profile labels it separately and the molar-mass calculator refuses to silently use it.
- Chemical formula parsing supports `H2O`, `H2SO4`, `Ca(OH)2`, `Al2(SO4)3`, `CuSO4·5H2O`, and nested square-bracket groups such as `K4[Fe(CN)6]`.
- Use a caret for multi-charge notation, e.g. `Fe^3+`, `SO4^2-`. A simple trailing `+` or `-` is treated as a unit charge. For monatomic ions, conventional forms such as `Fe3+` and `Ca2+` are accepted. To avoid ambiguity for molecular ions, use caret notation such as `H2^+` rather than `H2+` (which is parsed as a doubly charged monatomic hydrogen token). For unambiguous ionic reaction splitting, put spaces around reaction separators: `Fe^3+ + e- -> Fe^2+`.
- The balancer searches positive integer solutions for small null spaces (up to three free variables, with bounded free-variable search). Existing input coefficients are not constraints; they are recomputed from conservation equations. For higher-dimensional systems or cases outside the search envelope it reports that it cannot safely determine a result.
- Spectral lines are not bundled as fabricated examples. The planned spectroscopy module must retrieve/curate actual NIST ASD line data with query parameters and provenance.
- The responsive periodic table defaults to searchable List mode on phone widths. The 18-column scientific grid remains available in its own bounded pan/zoom viewport; its geometry is deliberately LTR even inside Persian RTL pages.
- The lanthanoid/actinoid display rows occupy columns 4–17 beneath periods 6 and 7; La and Ac remain in the group-3 cells and are marked d-block in the declared CHEMVERSE scheme. Group-3 conventions are not universally settled. Dataset validation locks these positions to prevent two-column drift.
- Stoichiometry reports theoretical yield from the entered masses and assumes the balanced reaction proceeds to completion without side reactions; purity and percent yield are not inferred. Phase suffixes such as `(aq)` and `(g)` are ignored only for molar-mass lookup.
- The strong acid/base pH calculator assumes complete dissociation at 25 °C and uses pKw = 14.00, with water autoionization included for very dilute inputs. The weak acid/base solver is limited to monoprotic aqueous equilibria at 25 °C, assumes ideal concentration behavior, and numerically solves charge balance including water autoionization. Polyprotic equilibria, activity coefficients, ionic strength, and temperature-dependent Ka/Kb are not modeled. The buffer tool uses the ideal Henderson–Hasselbalch approximation and neglects activity coefficients.
- The ideal-gas solver assumes ideal behavior and uses R = 8.314462618 kPa·L·mol⁻¹·K⁻¹.
- The unit converter uses explicit factors and offsets for each unit. Volume is based on litres, pressure on kilopascals, mass on kilograms, energy on joules, and temperature on kelvin. Invalid custom unit scales are rejected; negative mass, volume, pressure, and amount-of-substance inputs are not accepted. Energy may be negative, and temperature may be below 0 °C but never below absolute zero.
- The dilution calculator reports `volumeDifferenceToFinalMarkLitres` (`V₂ − V₁`) as a nominal top-up difference. It is not an exact physical solvent-addition volume because solution and solvent volumes are not generally additive; laboratory preparation must use a calibrated vessel and fill to the final mark.
- Academy questions and flashcards use only the bundled element catalogue. Best percentage and completed-quiz count are stored locally in one preferences record. Question prompts, feedback, card semantics and Academy tooltips are maintained in the paired ARB resources; the source audit checks key and placeholder parity and verifies referenced localization keys. If local storage fails, the current-session result remains visible but cannot be guaranteed to survive restart. No account, cloud sync, or personal learning profile is implemented.
- 2D molecule illustrations are educational schematics. Some geometries are projected onto a plane; bond lengths/angles are not measured coordinates, and the viewer is not an electron-density or quantum-chemistry visualization.
- The included data is a seed/reference snapshot, not a fully populated element encyclopedia. Fields not in the dataset remain unavailable rather than being synthesized.

## Drift on Web

`drift_flutter` supports native platforms directly. Its Web implementation requires the SQLite WASM and worker assets described by the [Drift Web setup guide](https://drift.simonbinder.eu/platforms/web/). Those generated assets are not bundled in this foundation because the environment had no network access. Follow the guide and place the required files in `web/` before enabling the database on Web.

## Project credits

- Project creator: **Iliya Yousfvand**
- Developer identity: **ilianothing**
- GitHub: <https://github.com/V0IDNETWORK>
- chemverse <https://chemverse.novinyare.ir/>
- Organization / project identity: **V0IDNETWORK**

CHEMVERSE is not affiliated with or certified by IUPAC, NIST, CIAAW, or PubChem. These organizations are credited as scientific data sources only. The project license has not yet been selected; no open-source license is implied by this repository.
