# CHEMVERSE Chemistry Assistant — 0.9.0

## What the assistant is

The current assistant is an **offline, deterministic, tool-driven chemistry assistant**. It does not call a generative AI service. Numerical outputs come from existing CHEMVERSE calculation engines; explanations come from a finite, reviewed Persian/English knowledge base. Unsupported questions are declined instead of being answered with invented values.

## Supported input examples

Commands are case-insensitive for English keywords. Persian and Arabic-Indic digits are normalized. Chemical formulas and symbols should keep conventional capitalization and are displayed left-to-right inside the Persian RTL interface.

| Capability | English input example | Persian-oriented example |
|---|---|---|
| Molar mass | `molar mass H2SO4` | `جرم مولی H2SO4` |
| Equation balancing | `balance H2 + O2 -> H2O` | `موازنه H2 + O2 -> H2O` |
| Molarity | `molarity n=0.5 mol V=250 mL` | `غلظت مولی n=۰٫۵ mol V=۲۵۰ mL` |
| Moles from mass | `moles H2O mass=36 g` | `مول H2O جرم=۳۶ g` |
| Mass from moles | `mass H2O n=2 mol` | `جرم H2O n=۲ mol` |
| Particle count | `particles n=1 mol` | `تعداد ذرات n=۱ mol` |
| Dilution | `dilution C1=2 M V1=25 mL V2=250 mL C2=?` | English variable labels are retained in the input syntax |
| Solution target mass | `prepare solution H2SO4 C=0.5 M V=250 mL` | `تهیه محلول H2SO4 C=۰٫۵ M V=۲۵۰ mL` |
| Ideal gas | `gas P=101.325 kPa V=22.4 L n=1 mol T=? K` | Persian digits are accepted in the numeric values |
| Strong/weak pH | `pH strong acid C=0.01`; `pH weak acid C=0.1 Ka=1.8e-5` | `pH` and `Ka` keep their conventional scientific tokens |
| Buffer | `buffer pKa=4.76 base=0.1 acid=0.1` | `بافر pKa=۴٫۷۶ باز=۰٫۱ اسید=۰٫۱` |
| Unit conversion | `convert 25 mL to L` | `تبدیل ۲۵ mL به L` |
| Photon energy | `photon wavelength=500 nm`; `photon wavelength=5000 angstrom` | `فوتون طول موج=۵۰۰۰ Å` |
| Calorimetry | `calorimetry m=100 g c=4.184 J/g/K deltaT=10 K` | `گرماسنجی m=۱۰۰ g c=۴٫۱۸۴ J/g/K ΔT=۱۰ K` |
| Beer–Lambert | `beer-lambert A=0.5 epsilon=1000 L/mol/cm path=1 cm concentration=?` | `قانون بیر–لامبرت A=۰٫۵ epsilon=۱۰۰۰ L/mol/cm path=۱ cm concentration=?` |
| Gibbs free energy | `gibbs free energy ΔH=-92.2 kJ/mol ΔS=-198 J/mol/K T=298.15 K` | `انرژی آزاد گیبس ΔH=-۹۲٫۲ kJ/mol ΔS=-۱۹۸ J/mol/K T=۲۹۸٫۱۵ K` |
| Electron count | `electron count Fe3+` | `تعداد الکترون Fe3+` |
| Mass composition | `percent composition H2O` | `درصد ترکیب H2O` |
| Empirical formula | `empirical formula C=40% H=6.7% O=53.3%` | `فرمول تجربی C=۴۰٪ H=۶٫۷٪ O=۵۳٫۳٪` |
| Molecular formula | `molecular formula empirical=CH2O M=180.16 g/mol` | `فرمول مولکولی empirical=CH2O M=۱۸۰٫۱۶ g/mol` |
| Element lookup | `tell me about iron`; `element 26` | `عنصر آهن`؛ `عنصر ۲۶` |

## Model notes and scientific limits

### Empirical formula

The user supplies mass percentages for each element. The assistant converts each percentage to a relative mole amount using the bundled standard atomic weights, divides by the smallest amount, then looks for the smallest integer multiplier up to 24. The absolute ratio error must be no more than 0.03. Input percentages must sum to 98.5–101.5%.

This is a constrained educational inference. Experimental uncertainty is not propagated, and ambiguous analytical ratios may not fit the supported rationalization rule. The assistant refuses to replace a missing CIAAW standard atomic weight with a representative nuclide mass number.

### Molecular formula

The user supplies an empirical formula plus a molecular molar mass. The assistant calculates the empirical formula mass, finds the nearest integer multiplier and multiplies each subscript. The factor must be 1–99 and within 0.5% relative tolerance (minimum absolute tolerance 0.01).

The supplied molecular molar mass must refer to the same chemical substance and form. The inferred formula is not an independent measurement. The molecular molar-mass unit is required (`g/mol` or `kg/mol`); omitted or unsupported units produce a clarification rather than an implicit conversion.

### pH and buffers

- Strong-acid/base pH uses complete dissociation and includes water autoionization in the implemented ideal aqueous model.
- Weak-acid/base pH currently supports monoprotic species and treats activities using concentration (ideal dilute-solution approximation).
- Buffer pH uses Henderson–Hasselbalch with positive conjugate-base/acid concentrations in the same unit.
- Polyprotic acids such as sulfuric acid are not silently treated as fully dissociated monoprotic acids; unsupported cases request a more complete equilibrium model.

### Stoichiometry

The current chat input accepts a supported reaction plus each reactant mass in grams, kilograms or milligrams, separated with semicolons. It reports the limiting reagent and theoretical product amount. This is not an experimental yield, does not calculate actual yield, and does not yet accept solution or gas reactant data in this command path.

### Calorimetry

The assistant calculates heat change from user-supplied sample mass, specific heat capacity and temperature difference: q = mcΔT. Supported mass units are mg, g and kg. Specific-heat units are J/g/K, J/g/°C, J/kg/K, J/kg/°C, kJ/kg/K and kJ/kg/°C; the parser normalizes these to J/(g·K). A temperature difference may be supplied in K or °C because their increments have equal magnitude. Positive q means heat enters the sample under the stated sign convention; negative q means heat leaves it.

This is a constant-specific-heat model. It does not account for phase transitions, heat losses, calorimeter heat capacity, or temperature-dependent specific heat. Use a value appropriate to the sample and interval.

### Beer–Lambert spectrophotometry

The assistant supports both directions of A = εlc. Enter ε in L/mol/cm (or L·mol⁻¹·cm⁻¹), path length in cm or mm, and either absorbance A or concentration c in mol/L or mmol/L. If A is supplied, concentration is calculated; if c is supplied, absorbance is calculated. Absorbance is dimensionless.

The calculation assumes a homogeneous sample in a suitable linear measurement regime. It does not correct for scattering, stray light, chemical equilibria, polychromatic radiation or instrument effects. It is not a substitute for instrument calibration or a measured spectrum.

### Gibbs free energy

The assistant normalizes supplied enthalpy changes to kJ/mol, entropy changes to kJ/(mol·K), and temperature to kelvin before applying ΔG = ΔH − TΔS. Units are required to prevent silent interpretation errors: accepted units are kJ/mol or J/mol for ΔH, kJ/mol/K or J/mol/K for ΔS, and K or °C for temperature. The result is only as reliable as the supplied ΔH/ΔS values; standard-state inputs produce ΔG°, not the actual-state Gibbs energy. The sign of ΔG does not determine reaction rate or mechanism.

### Photon energy

Photon calculations derive frequency and energy from an explicitly supplied wavelength using the exact defining SI values for the speed of light, Planck constant and elementary charge. The result is not a spectral-line identification and does not imply an observed transition. NIST ASD line data are not bundled by this feature.

### Atomic weights and ions

Molar-mass calculations rely on the bundled CIAAW abridged standard atomic weights. If a standard value is unavailable, the assistant stops. Electron-count arithmetic for an ion does not prove that the ion is stable, isolable or common under ordinary conditions.

## Non-goals in 0.9.0

- It is not a general conversational AI/LLM.
- It does not predict unknown reaction products or mechanisms.
- It does not give hazardous synthesis or laboratory operation procedures.
- It does not have full thermochemistry, electrochemistry, ICE tables, titration curves, polyprotic-equilibrium solving, organic nomenclature, spectroscopy line lookup, compound database retrieval or document understanding.
- It does not persist the complete conversation history across app restarts.

## Extension rules

1. Add every new calculation as a domain-layer method with an independently testable contract.
2. Keep parsing separate from scientific computation and UI rendering.
3. Require explicit units and validate dimensions; document any defaults.
4. Report model assumptions, uncertainty and data provenance in the answer.
5. Add Persian and English test cases for success, invalid input, boundary values and missing data.
6. Add a knowledge-base explanation only when its source and scope have been reviewed.
7. Never use a generative response as a substitute for a deterministic calculation or evaluated scientific dataset.
