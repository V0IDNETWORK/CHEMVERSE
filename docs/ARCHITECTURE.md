# CHEMVERSE Architecture

## Architectural principles

1. Scientific computation is independent of Flutter widgets and app state.
2. Feature-first modules own their domain models, repositories, and presentation.
3. Scientific values are stored as source strings/decimals; conversion to `double` is not used in exact balancing.
4. Missing values, uncertain standard atomic weights, isotope mass numbers, theoretical estimates, and measured values are distinct data states.
5. Offline capabilities are the baseline; remote services enrich rather than gate core calculation workflows.

## Current dependency decisions

| Concern | Current choice | Reason |
|---|---|---|
| Cross-platform UI | Flutter / Dart | One shared codebase for mobile, desktop, and Web |
| State | Riverpod 3 | Testable providers and async loading states |
| Local database | Drift / SQLite | Typed SQL, migrations, transactions, Web support with extra assets |
| HTTP | Dio | Timeouts, typed errors, interceptors, cancellation |
| Exact arithmetic | Project-owned `Rational` | Small audited surface for matrix balancing and decimal source values |
| Localization | Generated ARB + `material_ui` delegates | Persian RTL and English LTR resources, with Material/Widgets/Cupertino locale delegates from the standalone design package |
| Molecular visualization | Flutter Canvas / CustomPainter (2D) | Small atom/bond graph, no 3D renderer or native graphics dependency; optimized for mobile |

## Dependency versions selected for this seed

- Flutter 3.50.1 / Dart 3.14.0
- `material_ui: ^1.12.0` (standalone Material library; no legacy `package:flutter/material.dart` imports)
- `flutter_riverpod: ^3.5.0`
- `drift: ^2.35.4`
- `drift_flutter: ^0.3.1`
- `dio: ^5.11.1`
- `intl: ^0.20.2`
- `shared_preferences: ^2.5.6`
- `url_launcher: ^6.3.3`
- `drift_dev: ^2.35.3`

Version choices were checked on 5 December 2026. Upgrade only with changelog review, lockfile regeneration, tests, and platform verification.

## Data flow

```text
assets/data/elements.json
        │
        ▼
ElementRepository ── FutureProvider (Riverpod) ── UI
        │
        └── ChemicalElement model + provenance fields

ChemicalElement[]
        │
        ├── ChemicalFormulaParser
        │        └── ChemicalComposition (atom counts + charge)
        │
        ├── MolarMassCalculator
        │        └── Rational sum of CIAAW nominal weights
        │
        └── ChemicalEquationBalancer
                 └── signed conservation matrix
                      └── exact RREF / null-space search
                           └── integer coefficient normalization
                                └── post-balance conservation check
```

## Scientific domain contracts

### Element data

`ChemicalElement` contains the atomic number, symbol, English/Persian names, true period, optional group, block, display-table row/column, category, optional CIAAW standard atomic weight and uncertainty, and a separate optional representative nuclide mass number. The latter is not interchangeable with a standard atomic weight.

### Formula parser

Supported grammar:

- Element symbols with conventional capitalization.
- Positive integer subscripts.
- Nested `(...)` and `[...]` groups.
- Hydrate segments separated by `·`, `⋅`, or `.` with segment multipliers.
- Ionic charge suffixes `+`, `-`, `^2+`, `^3-`, and bracket-complex suffixes such as `]4-`.

Isotope label grammar (for example `^13C` or `[13C]`) is not yet implemented. Isotope-aware molar mass must be a separate feature before isotope labels are accepted.

### Equation balancing

The equation engine builds one conservation row for each element and an additional row when non-zero charges appear. Products are signed negatively. Rational row reduction determines a null-space vector; the vector is scaled by the least common multiple of denominators and reduced by the integer GCD. The engine verifies that every matrix row sums to zero after integer coefficients are applied. Any coefficient prefix supplied by the user is validated as a positive integer but intentionally removed before solving; all output coefficients are recomputed from conservation, not treated as fixed constraints. The current free-variable enumeration is bounded and is not a complete solver for every possible underdetermined reaction system.

No electron mass correction is applied in charge balancing; electrons are represented as a charge-only species with negligible chemical stoichiometric mass for this balancing task.

## Persistence

`AppDatabase` currently defines:

- `CalculationHistories`
- `FavoriteElements`
- `SavedCompounds`

Learning progress is separate from the Drift scientific-data schema: `LearningProgressStore` stores only aggregate best score and completed-quiz count in one `SharedPreferencesAsync` record. It is local-only and is intentionally not treated as an authenticated user profile.

Drift source generation is required before a build:

```bash
dart run build_runner build --delete-conflicting-outputs
```

Migrations, repositories, backup/export behavior, and conflict resolution remain planned work.

## Online data sources

### PubChem

`PubChemClient` wraps the PUG REST periodic table endpoint. Network data must be stored with retrieval timestamp, query, source URI, source payload version, and a deterministic field-level mapping. An online response must never silently overwrite a manually reviewed data field.

### NIST Atomic Spectra Database

The spectroscopy feature should use NIST ASD line and level query outputs. Each spectral record should include element/ion stage, wavelength and unit, intensity/transition metadata where available, source query, retrieval date, and source-version reference. Absence of an intensity or transition value must remain null, not zero.

## Visualization policy

CHEMVERSE is intentionally 2D-only. Molecular structures, spectra, charts and educational geometry views will use Flutter Canvas/CustomPainter or similarly lightweight 2D primitives. Do not add a 3D engine, shader pipeline, texture/model downloads, or native OpenGL/WebGL integration for the mobile app. Where a three-dimensional geometry is flattened onto the screen, mark it as a projection or schematic rather than presenting it as a spatially exact model.

## Security / AI

No API secret is present in the repository. AI is intentionally not part of the first vertical slice. When added, model providers should be selected server-side or through secure runtime configuration; AI may explain results but must not be the source of numerical or reference data.

## Mobile-first visualization decision (0.5.1)

CHEMVERSE now adopts a 2D-first visualization policy. Molecular drawings use Flutter `CustomPainter` and a compact atom/bond graph; they are painted on demand and do not require a 3D scene graph, texture assets, model downloads, shaders, or a third-party renderer. `InteractiveViewer` is limited to optional pinch zoom/pan for a single drawing. Future spectra and plots should use lightweight 2D Canvas/custom painter components with bounded point counts and decimation for large datasets. Any spatial geometry shown in 2D must be labelled as a projection/schematic when depth is not represented.

The laboratory calculation domain is kept independent of presentation: `solution_calculator`, `ideal_gas_calculator`, `acid_base_calculator`, `scientific_unit_converter`, and `stoichiometry_calculator` contain deterministic functions and are covered by unit-test sources. The weak-acid/base solver uses a monotonic charge-balance residual and bisection in log-concentration space to handle dilute and concentrated inputs robustly. UI result cards are invalidated as soon as their input fields change so a previous answer is not mistaken for a current one. UI code converts text fields to typed values and only formats results for display.


## Reliability and preferences update (0.4.1)

- Locale (`fa`/`en`) and theme (`dark`/`light`) are restored from `SharedPreferencesAsync` and persisted when toggled. These preferences are convenience settings, not critical user data.
- Formula parsing recognizes common monatomic charge notation (`Fe3+`, `Ca2+`, `O2-`) without consuming the charge magnitude as an atom count. Multi-atom ions with magnitude greater than one should use caret notation such as `SO4^2-`.
- The equation balancer rejects repeated species on the same side to avoid ambiguous formula-keyed stoichiometry input maps; it also guards integer coefficient conversion for Web-safe exact ranges. Its bounded free-variable search remains intentionally incomplete for some complex underdetermined systems.
- Numeric calculators reject non-finite/underflowed outputs instead of displaying Infinity or zero as a plausible result.
- The About screen uses only project identity details supplied by the project owner and does not claim certification or an unselected license.


## Periodic-table data and responsive interaction (0.5.1)

- `ElementDataset` is the versioned root for the bundled element JSON; `ElementRepository.loadDataset()` validates the records before returning them. `elementsProvider` is derived from this dataset provider so the table and its source/version panel share the same loaded dataset.
- `ScientificValue<T>` represents missing/recommended/evaluated/measured/calculated/predicted/estimated states with definition, unit, source URL, uncertainty, retrieval date, edition date, conditions and notes. This model is a foundation; only the CIAAW atomic-weight and IUPAC representative nuclide mass-number fields are currently mapped into it.
- Each CIAAW weight and each IUPAC bracketed representative mass number carries its own source name/URL and retrieval or edition metadata. A bracketed mass number is displayed separately from `Aᵣ` and is never substituted into the molar-mass path.
- The mobile table defaults to list mode under 600 logical pixels. Users can switch to the conventional 18-column grid in a fixed-height `InteractiveViewer` with bounded zoom and pan controls. The grid gets explicit LTR direction to preserve scientific group ordering in Persian UI. Group, period, block and category filters share the same `ElementCatalog` rules.
- Lanthanoid and actinoid continuation rows use columns 4–17; La and Ac remain in period 6/7, group 3. Both the Python seed validator and the Dart dataset validator assert these coordinates.
- The periodic table screen is decomposed into `periodic_table_screen.dart`, `periodic_table_controls.dart`, `periodic_table_grid.dart`, and `periodic_table_element_views.dart` to avoid returning to a monolithic widget file.
- The orbital atlas is a generic, simplified 2D angular-shape drawing. It does not use atom-specific configurations or numerically computed wavefunctions. The NIST spectrum panel does not create dummy lines; it exposes an explicit no-bundled-data state and external database link.


## Education and learning progress (0.6.0)

- `ElementQuizEngine` is a pure Dart domain service. It creates multiple-choice prompts only from the bundled `ChemicalElement` catalogue; the question kinds cover symbol, atomic number, group, period, and block. Distractors come from valid catalogue values or the declared group/period/block domains. Unique atomic numbers and symbols are required so that a source-data defect cannot create ambiguous questions. A deterministic seed is supported for tests; the UI uses a session-specific seed for varied practice.
- If the supplied subset has no elements with a group value, group questions are omitted rather than dereferencing a missing value. The number of requested questions is preserved by cycling the remaining supported topics.
- Flashcards show the element name, symbol, atomic number, group (or explicit f-block-series status), period, and block. They are simple Flutter widgets; no animation engine or image assets are downloaded.
- `LearningProgressStore` persists only aggregate best percentage and completed-quiz count in one `SharedPreferencesAsync` JSON record. It is not a profile, account, sync service, or detailed answer history. Invalid/corrupt records fall back to an empty state. If a write fails, the just-finished result remains visible in the current session but is not guaranteed to survive restart.
- The Academy route derives its language and direction from Flutter `Localizations`, inherits the app theme, exposes the app-level language/theme callbacks, and uses a separate `Scaffold`/`AppBar`. Persian numeric digits are formatted by a shared presentation helper while chemical symbols and element identifiers remain LTR.


## Learning localization and responsive verification (0.6.2)

- Academy prompts, explanations, option labels, accessibility text, empty/error states and language/theme tooltips are maintained in `app_en.arb` and `app_fa.arb`. The screen reads the current Flutter locale so a root-level language switch rebuilds the pushed route without relying on a stale navigation argument.
- `tooling/audit_source.py` verifies Persian/English key parity, placeholder parity and that every `localization.<key>` reference in application Dart source has a matching ARB entry. This is a source-level contract check; Flutter `gen-l10n` remains part of the Flutter CI job.
- The Academy now has responsive-widget test cases spanning 320, 360, 375, 390, 414, 430, 600, 768, 1024 and 1280 logical pixels in both languages, plus a five-question completion-and-local-persistence workflow. These tests are added but require Flutter SDK execution.
- If the data catalogue cannot safely generate quiz choices or is empty for flashcards, the user receives a localized message rather than an uncaught range/index error. Progress percentages are range-checked and the result view protects its progress calculation against an empty question count.

## Deterministic Chemistry Assistant and Composition Tools (0.8.0)

The assistant presentation layer (`features/assistant/presentation`) is a chat surface only; it does not calculate scientific values. Requests are routed by `ChemistryAssistantEngine` to domain services such as `MolarMassCalculator`, `ChemicalEquationBalancer`, `AcidBaseCalculator`, `IdealGasCalculator`, `SolutionCalculator`, `StoichiometryCalculator`, `ScientificUnitConverter`, `IonElectronCalculator`, and `CompositionCalculator`.

Explanatory answers come from `ChemistryKnowledgeBase`, a small reviewed bilingual glossary. Unknown facts are not generated. This is an offline deterministic assistant, not a generative AI model. No model endpoint, API key or remote chat provider is configured.

`CompositionCalculator` owns theoretical mass-percentage calculations and empirical/molecular formula inference. It uses the existing formula parser and molar-mass engine. A missing standard atomic weight is an error state, not a trigger to substitute a representative nuclide mass. Empirical-formula integer fitting and molecular-factor tolerance are explicit and documented in `CHEMISTRY_ASSISTANT_0.8.0.md`.

The assistant screen uses the app locale and theme, with Persian RTL / English LTR copy supplied through ARB. Chemical formulas, units, symbols, equations and numeric expressions are kept in conventional scientific LTR notation. The assistant widget regression matrix covers phone, tablet and desktop logical widths in both locales; source tests are authored but still require execution on a Flutter-enabled runner.


## Additional Chemistry Assistant Tools (0.9.0)

`CalorimetryCalculator` implements the constant-specific-heat q=mcΔT model with normalized mass and heat-capacity units; its contract explicitly excludes phase changes, heat loss and variable heat capacity. `BeerLambertCalculator` owns forward absorbance and inverse concentration calculations with ε in L·mol⁻¹·cm⁻¹ and optical path in cm. The assistant performs bilingual parsing and unit normalization before calling these domain services. Both engines are isolated from Flutter widgets and have unit-test sources. Neither tool fetches measured sample properties or substitutes theoretical model outputs for experimental data.
