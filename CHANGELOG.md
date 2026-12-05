# Changelog


## 0.9.1 — build and analyzer fixes

- Added the missing `ChemverseTheme.amber` design token using the existing warm warning accent palette.
- Fixed molecular-formula response generation to use `MolecularFormulaResult.multiplier` rather than an undefined local identifier.
- Replaced the nonexistent `IonElectronCalculator` call with the existing `IonElectronResult.calculate` API; reused the already imported domain implementation.
- Preserved equation-balancing search and exception behavior while making the nullable best solution safely promotable before return.
- Added explicit molecular-formula multiplier assertions and replaced the stale `MyApp` smoke-test target with the current `ChemverseApp` application shell.
- Documented the required Drift and localization code-generation steps before analysis/build.

Verification in the authoring environment: Python source audit passed; all 12 bundled element-data validation tests passed; Flutter/Dart commands could not run because neither SDK is installed in this environment.


## 0.9.0 — 5 December 2026

- Added a domain-layer calorimetry engine for constant-specific-heat q=mcΔT calculations, including signed heat flow and explicit model limitations.
- Added a Beer–Lambert engine for forward absorbance and inverse concentration calculations using explicit molar absorptivity, path length and concentration units.
- Integrated both tools into the bilingual offline chemistry assistant, with Persian/English quick prompts, localized explanations, unit normalization, clarification for incomplete or ambiguous inputs, and unsupported-model caveats.
- Added assistant and domain regression-test sources for calorimetry, Beer–Lambert calculations, invalid ranges, concept routing and unit conversions. These Dart tests are written but not executed in this environment.
- Expanded the bilingual reviewed knowledge base with a calorimetry concept entry and retained the existing Beer–Lambert explanation.
- Updated the engineering review and roadmap; Flutter analysis, Dart tests and platform builds remain unverified because the SDK is unavailable here.

## 0.8.0 — 5 December 2026

- Added Gibbs free-energy calculation from user-supplied ΔH, ΔS and temperature, with J/kJ and K/°C normalization and explicit standard-state/actual-state caveats.
- Added deterministic molecular-formula inference from an empirical formula and a supplied molecular molar mass. The inferred integer factor is constrained by an explicit tolerance, and the response distinguishes inference from measurement.
- Added theoretical elemental mass-percent composition and empirical-formula inference from complete elemental mass percentages, preserving CIAAW standard-weight availability rules and refusing representative-mass substitutions.
- Routed the bilingual offline chemistry assistant through the existing scientific engines for molar mass, equation balancing, selected stoichiometry, pH, buffers, ideal gas, Gibbs free energy, molarity, dilution, solution preparation, amount/mass/particle count, unit conversions, photon energy, ion electron count, element lookup and reviewed glossary explanations.
- Fixed a cubic-centimetre conversion defect in molarity and solution-preparation requests; `cm³` / `cm3` is now converted to litres as 1:1000.
- Fixed wavelength parsing for Å / angstrom and Persian numerals/percent signs; empirical and molecular formula paths now have explicit bilingual guidance and input validation.
- Expanded the assistant responsive widget test matrix to phone, tablet and desktop viewport widths.
- Updated application version labels, README, roadmap and technical documentation.
- Preserved the offline-first, bilingual Persian RTL / English LTR and lightweight 2D-only direction. No 3D engine or LLM dependency was added.
- Static source audit, 12 independent seed-data tests, Python tooling compilation, JSON/ARB parity, and ZIP integrity checks were run. Dart formatting, `flutter analyze`, `flutter test`, dependency resolution and platform builds remain unverified because this authoring environment has no Flutter/Dart SDK.

## 0.6.2 — 5 December 2026

- Added offline bilingual CHEMVERSE Academy with 5 knowledge categories, quizzes, element flashcards, answer feedback, and locally stored aggregate progress.
- Added 20 Academy unit/widget test cases, including responsive viewport coverage and localized language/theme action callbacks. These test sources are written but still require execution on a Flutter-enabled host.
- Migrated all 22 application/test Material imports to the standalone `material_ui` package.
- Updated localization delegates for Persian/English Material, Widgets, and Cupertino controls according to the Flutter 3.50 migration guide.
- Pinned CI to Flutter 3.50.1 / Dart 3.14.0 and strengthened source audit checks against deprecated Material imports.
- Preserved the 118-element offline seed, existing chemistry calculation tools, source-provenance rules, and lightweight 2D-only visualization direction.
- Build verification remains outstanding because the authoring environment has no Flutter/Dart SDK and the platform runner directories are not included.
