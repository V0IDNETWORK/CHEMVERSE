# CHEMVERSE Engineering Review — 0.9.0

**Review date:** 5 December 2026  
**Baseline:** user-supplied `chemverse_source_v0.6.2(1).zip`  
**Primary framework:** Flutter / Dart  
**Application locales:** Persian (`fa`, RTL) and English (`en`, LTR)  
**Visual policy:** mobile-first, lightweight 2D; no 3D runtime added

## Executive result

Version 0.9.0 extends the supplied 0.6.2 source tree in place. The main functional addition is a deterministic, offline, bilingual chemistry assistant. It routes supported numerical requests to the project's domain calculators and uses a small reviewed knowledge base for explanatory content. The composition engine now supports mass-percent composition, empirical formula inference, molecular-formula inference from a supplied empirical formula plus molar mass, constant-specific-heat calorimetry, and Beer–Lambert forward/inverse spectrophotometry.

This is **not** a general-purpose generative AI model and is not a completed chemistry encyclopedia. Unsupported topics are explicitly declined rather than answered with invented facts. The Flutter runtime was not available in the authoring environment, so all Dart/Flutter test and build results remain unverified.

## Source review and engineering findings

The source tree was inspected after extracting the user-provided ZIP. The implementation preserves the current Flutter architecture, `flutter_riverpod`, standalone `material_ui`, offline element repository and existing calculation modules.

The following issues or risks were addressed during this increment:

1. **Cubic-centimetre volume conversion:** molarity and solution-preparation parsers accepted `cm3` / `cm³`, but the conversion path did not consistently map those units to litres. Both routes now convert 1 cm³ to 0.001 L.
2. **Concept versus calculation routing:** prompts such as “explain molecular formula” must reach the reviewed glossary, while a prompt with an empirical formula and a supplied molar mass should invoke the calculator. Explicit calculation-input guards now separate these paths.
3. **Molecular-formula factor validation:** the assistant calculates empirical-formula mass, divides the user-supplied molecular molar mass by it, and accepts only a near-integer factor (0.5% relative tolerance with a 0.01 absolute floor, factor 1–99). The response labels the result as an inference, not a measured formula.
4. **Empirical formula input validation:** elemental mass percentages must be positive, finite, unique by element and sum to 98.5–101.5%. Integer ratios use the documented 0.03 absolute ratio tolerance and multiplier up to 24. This is a constrained educational inference; experimental uncertainty is not propagated.
5. **Atomic-weight policy:** calculations continue to reject elements without a CIAAW standard atomic weight instead of substituting representative nuclide mass numbers.
6. **Persian numeric input:** Persian and Arabic-Indic digits and decimal separators are normalized for numeric parsing. Persian percent sign (`٪`) is accepted in the empirical-formula input path.
7. **Wavelength input:** the `angstrom` / `Å` route is covered without relying on ASCII word-boundary behavior around the Unicode Å character.
8. **Scientific assumptions in outputs:** photon-energy calculations state that they do not identify an observed atomic transition; solution-preparation output reports theoretical solute mass without prescribing handling or laboratory operations.
9. **Unsupported prompts:** conceptual prompts are routed to reviewed bilingual entries when available; unknown requests do not receive fabricated numerical/scientific claims.
10. **Thermodynamic consistency:** Gibbs free energy is calculated only from user-supplied ΔH/ΔS/T values. Units are normalized explicitly; standard-state ΔG° is not described as the actual-state reaction Gibbs energy, and sign interpretation is separated from kinetics.
11. **Responsive test coverage:** assistant widget test widths now include 320, 360, 375, 390, 414, 430, 600, 768, 1024 and 1280 logical pixels in Persian and English.

12. **Calorimetry model:** a separate domain calculator applies q=mcΔT with explicit mass and specific-heat unit normalization, signed ΔT, finite/range checks and clearly stated constant-c assumptions.
13. **Beer–Lambert model:** a separate domain calculator supports forward absorbance and inverse concentration using ε, optical path and concentration in explicit units. It declines ambiguous requests with both targets supplied and documents the linear-regime assumption.
14. **Assistant route safety:** conceptual prompts for calorimetry and Beer–Lambert law are routed to the reviewed bilingual knowledge base; incomplete numeric inputs request clarification rather than default units.

## Implemented assistant tools

- Formula molar mass, using the existing parser and rational-mass engine.
- Equation balancing, with the existing exact-rational balancer.
- Selected stoichiometry: limiting reactant and theoretical product amount from a supported balanced reaction and supplied reactant masses.
- Molarity, amount/mass/particle count, dilution and theoretical solution-preparation mass.
- Strong acid/base pH, monoprotic weak acid/base pH with water autoionization and ideal buffer pH.
- Ideal-gas solving for one unknown from the other three variables in supported units.
- Unit conversion for supported dimensions.
- Constant-specific-heat calorimetry q=mcΔT with mass/specific-heat unit normalization and signed temperature changes.
- Beer–Lambert forward absorbance and inverse concentration calculations with explicit ε/path/concentration units.
- Photon frequency and energy from supplied wavelength, including nm, µm, Å/angstrom and m.
- Arithmetic electron-count calculation for monatomic ions; this does not establish stability or occurrence.
- Element lookup from the bundled 118-element dataset.
- Theoretical mass-percent composition, empirical formula from mass percentages, and molecular formula from empirical formula plus supplied molar mass.
- Gibbs free-energy change from supplied ΔH/ΔS/T.
- Reviewed bilingual explanations from the local knowledge base.

See [`CHEMISTRY_ASSISTANT_0.9.0.md`](CHEMISTRY_ASSISTANT_0.9.0.md) for supported input grammar and limitations.

## Source-level verification that actually ran

The following checks were executed in the authoring environment:

| Check | Result |
|---|---|
| `tooling/audit_source.py` | PASS |
| `tooling/validate_seed_data.py` | PASS, 12/12 tests |
| Python compilation of `tooling/*.py` | PASS |
| JSON parsing of both ARB files | PASS |
| Persian / English ARB key parity | PASS, 125 / 125 |
| Element dataset count | 118 records |
| Dart source + test files / lines | 79 files / 14,939 lines (source inventory, not compiler validation) |
| Dart/Flutter test declarations | 155 (written, not executed) |
| Legacy Flutter Material / localization imports | 0 / 0 |
| Relative import / part targets checked | 91 |
| ZIP integrity (`unzip -t`) | PASS; archive created and checked |

The structural source audit is a custom Python hygiene check, not a Dart parser and not a replacement for the Dart analyzer. The dataset validator is independent Python validation, not a Flutter test.

## Verification not performed

Flutter and Dart executables are not installed in this environment. Therefore the following were **not run** and are not claimed as passing:

- `dart format --output=none --set-exit-if-changed .`
- `flutter pub get`
- `dart run build_runner build --delete-conflicting-outputs`
- `flutter gen-l10n`
- `flutter analyze`
- `flutter test`
- `flutter build apk --release` or any other platform build

The repository's CI workflow is configured to run code generation, formatting, analysis and tests on Flutter 3.50.1 / Dart 3.14.0. The first Flutter-enabled CI run is required to confirm dependency resolution and compiler compatibility, particularly after the assistant changes.

## Remaining product limitations

- The assistant is rule-based and local; there is no LLM/provider integration, semantic retrieval, voice input, document upload or multi-turn chemistry context.
- The reviewed glossary is small and finite. It is not a full textbook or encyclopedia.
- Equilibrium ICE tables, polyprotic-acid equilibria, titration curves, extended thermochemistry (Hess/bond data and variable heat capacity), electrochemistry, reaction prediction/mechanisms and uncertainty propagation are not yet exposed through the assistant.
- The element dataset has 118 core identity/layout/atomic-weight records, not a complete sourced profile for every property of every element.
- The NIST spectrum page is a reference/no-data state until line datasets are imported, versioned and validated.
- Offline compound/reaction databases and scientific document search are not complete.

## Release gate

Do not distribute a binary based only on this source-level review. On a Flutter-enabled host, run the quick-start commands in `README.md`, fix every compiler/analyzer/test issue, confirm generated Drift/localization artifacts, then produce platform builds on supported operating systems. The final QA report must record the actual CI run and build artifact hashes.
