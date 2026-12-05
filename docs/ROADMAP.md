# CHEMVERSE Delivery Roadmap

This roadmap turns the product brief into independently testable increments. **Status reflects files present in this repository after the 0.9.0 update.**

| Phase | Scope | Status |
|---|---|---|
| 1. Research and architecture | Source selection, cross-platform framework, modular architecture, provenance rules | Foundation documented; product visualization decision is 2D-first, with no 3D engine planned |
| 2. Core foundation | Flutter shell, themes, RTL/LTR, feature navigation, local data access, database schema, networking shell | Partially implemented; platform runners, database migrations/repositories and search index remain |
| 3. Periodic table | 118 elements, responsive table, search, profile, isotope model | Mobile-first list/table modes, bounded pan/zoom grid, group/period/block filters, source-aware standard-weight display, previous/next navigation and 2–4 element comparison implemented. 2D orbital-shape atlas and arithmetic ion electron counter added. Full detailed profiles, isotope database, configuration/radii/physical/chemical/historical data remain |
| 4. Scientific calculation engine | Formula parser, molar mass, exact equation balancing, stoichiometry, solutions, gases, acid/base | Parser, mass calculation, constrained exact balancer, limiting reagent/theoretical yield, molarity/dilution/preparation mass, ideal gas, strong acid/base pH, monoprotic weak acid/base equilibrium, ideal buffer pH, Gibbs free-energy change from supplied ΔH/ΔS/T, constant-specific-heat calorimetry q=mcΔT and Beer–Lambert absorbance/concentration implemented; polyprotic equilibria, titration curves, Hess-law datasets, full uncertainty propagation and significant figures remain |
| 5. Advanced visualization | Molecular structures, periodic trends, spectra and chemistry plots | Lightweight 2D vector molecule viewer implemented for six examples; educational 2D orbital-shape atlas added. No NIST line data is bundled yet: the profile shows a clear no-data state and opens NIST ASD. 2D Lewis/VSEPR editor, offline spectrum line data, spectrum plot, trend chart interactions and export remain. 3D is intentionally out of scope for the mobile app. |
| 6. Scientific knowledge | Compounds, reactions, encyclopedia, history, laboratory reference | Not implemented |
| 7. AI and education | Tool-grounded chemistry assistant, lessons, quizzes, progress | Offline element quiz with five knowledge areas, 4-option questions, Persian/English feedback, element flashcards and locally persisted best score/completed-quiz count implemented. The deterministic offline chemistry assistant now routes supported calculations to domain engines and uses a reviewed bilingual glossary. Structured lesson paths, authored course content, a broader question bank, detailed per-topic progress and generative LLM/provider integration remain |
| 8. Export and offline sync | PDF/CSV/XLSX/JSON/PNG, offline content sync and conflict handling | Offline seed and calculation path present; exports/sync remain |
| 9. Quality assurance | Full unit/integration/UI/platform/scientific verification, performance and security | Test sources added for responsive layouts, data loading and provenance; Python seed validation and source/import checks run. Flutter/Dart tests and builds unable to execute without SDK |
| 10. Release | Android APK/AAB, Windows/Linux/macOS, iOS, Web | Not built; platform SDKs/runner projects unavailable in build environment |

## Next engineering increments

1. Install Flutter 3.50.1/Dart 3.14.0, generate platform runners and Drift code, and run `flutter analyze` plus all unit/widget tests. The toolchain was not present in the latest authoring environment. The 0.6.2 learning quiz, 0.8.0 composition/molecular-formula tests and 0.9.0 calorimetry/Beer–Lambert assistant tests are source-added but not executed here. The UI imports have been migrated to standalone `material_ui`; dependency resolution still needs to be performed on a Flutter-enabled host.
2. Run the full regression suite (including formula-charge, duplicate-species, weak-equilibrium, overflow, and unit-conversion cases) and resolve any analyzer/compiler findings before further module growth.
3. Expand the element schema with source-backed electron configurations, isotope abundances, radii, ionization values, physical properties, safety and discovery metadata. The current 118-record dataset covers identity, layout/classification and atomic-weight/representative-mass references only; every new field needs field-level provenance.
4. Extend the calculation engine with richer dimensional quantities, significant figures, uncertainty propagation, isotope selections, titration curves, full chemical equilibrium and electrochemistry.
5. Import NIST ASD line/level data with query/version provenance, normalize air/vacuum wavelengths and intensity semantics, then build an interactive 2D spectrum viewer. The current UI is only an honest no-data state plus external NIST link.
6. Extend 2D orbital/chemistry visualizations with wavefunction-sourced probability-density plots where feasible, clear model assumptions, Lewis structures, VSEPR projections, atom/bond editing, charge labels and SVG/PNG export; keep rendering Canvas-based and mobile-efficient.
7. Expand Academy into structured bilingual lesson paths, topic-specific quizzes, explanations with citations, spaced repetition and richer progress analytics; then add full compound/reaction/encyclopedia/lab modules with source and licensing reviews.
8. Build exports and synchronization only after data schemas and migration contracts are stable.
9. Run scientific reference tests, accessibility/RTL/LTR UI tests and native release builds on supported CI runners.

## Definition of done for a scientific feature

- Source, version, retrieval date, native unit, precision, uncertainty, and measured/theoretical classification are recorded where applicable.
- Null means unavailable; zero is a real value only when supported by source data.
- Core calculations are deterministic, independently unit-tested, and separated from UI/AI.
- User-visible equations, units, significant figures and assumptions are reproducible.
- Failure modes explain missing data or unsupported model constraints rather than returning plausible-looking numbers.
- Offline behavior is tested and no remote request is required for core local calculations.

## Assistant scope and limits (0.9.0)

The offline assistant is deterministic and tool-driven; it does not currently call a generative model. Its numerical answers are routed to domain calculators, now including mass composition/formula inference, Gibbs free energy, constant-specific-heat calorimetry and Beer–Lambert spectrophotometry. The bilingual glossary is curated but intentionally limited. Next work: uncertainty-aware analytical chemistry, titration curves, equilibrium ICE solving, extended thermochemistry (Hess/bond data and variable heat capacity), electrochemistry, organic reaction knowledge with citations, richer PubChem/NIST data adapters, and persistent user-controlled chat history. Do not present any of those as implemented until their data/models/tests exist.
