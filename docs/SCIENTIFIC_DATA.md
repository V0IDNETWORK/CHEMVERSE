# Scientific Data and Provenance Policy

## Atomic weights

Seed atomic weights use the CIAAW **Abridged Standard Atomic Weights 2024** table, which reports five-significant-figure values and uncertainties where applicable. The nominal value and uncertainty are stored as separate decimal strings. The calculator uses the nominal value and the interface must disclose that uncertainty/normal-material variability applies.

CIAAW does not assign a standard atomic weight for a number of radioactive elements. CHEMVERSE stores a representative mass number separately when one is shown by the IUPAC periodic table. Such a bracketed mass number is **not** a standard atomic weight and is not used by the current molar-mass calculator.

Sources:

- CIAAW, Abridged Standard Atomic Weights 2024: https://ciaaw.org/abridged-atomic-weights.htm
- CIAAW, Standard Atomic Weights 2024 and interpretation of intervals: https://ciaaw.org/atomic-weights.htm
- IUPAC, Periodic Table of the Elements, release dated 4 May 2022: https://iupac.org/what-we-do/periodic-table-of-elements/

The CIAAW page states that the 2024 revisions to gadolinium, lutetium, and zirconium are included. Do not reuse older values for those elements in a future refresh.

## Element metadata

Element names, symbols, ordering and conventional table placement are included as the offline identity dataset. The data seed does not pretend to include all physical, chemical, discovery, biological, environmental, or safety properties requested in the full product specification. These fields must be added only when their source and uncertainty semantics are documented.

## Spectroscopy

NIST Atomic Spectra Database (ASD), Standard Reference Database 78, is the reference for atomic line and energy-level data. The NIST contents page identifies version 5.12 and a November 2024 data-content update in the source snapshot reviewed for this project. Every imported spectral line must retain the query, spectrum/ionization stage, wavelength units, output format, retrieval time, and NIST version. Missing intensity, transition probability, or level designation stays null.

- NIST ASD: https://www.nist.gov/pml/atomic-spectra-database
- NIST ASD contents/version: https://www.nist.gov/pml/atomic-spectra-database-contents
- NIST ASD help / output fields: https://physics.nist.gov/PhysRefData/ASD/Html/help.html

## Compounds and remote updates

PubChem PUG REST provides a JSON Periodic Table endpoint and compound property queries. Remote values should be treated as a separate source observation, not as an automatic replacement for CIAAW or NIST values.

- PubChem PUG REST: https://pubchem.ncbi.nlm.nih.gov/docs/pug-rest
- Periodic table endpoint: https://pubchem.ncbi.nlm.nih.gov/rest/pug/periodictable/JSON

## Storage rules

Each value added to the scientific database should preserve:

- source organization and dataset name/version;
- source URL and query or record identifier;
- retrieval date/time;
- raw value string and original unit;
- normalized value and normalized unit;
- precision and uncertainty where available;
- classification (measured, evaluated, theoretical, or estimated);
- isotope/ionization/state context where relevant;
- license/attribution requirements.

Never map an unknown value to zero. Never infer spectral values, ionization energies, physical states, safety classifications, or reaction products from a language model.


## Calculation-model assumptions

The current weak-acid/base pH method is restricted to monoprotic aqueous equilibria at 25 °C. It uses analytical concentration and Ka/Kb in a charge-balance equation that includes water autoionization, solved numerically by monotonic bisection. Concentrations stand in for activities; non-ideal behavior, ionic strength, polyprotic dissociation, and temperature-dependent equilibrium constants are outside this model. The strong acid/base path assumes complete dissociation and includes water autoionization for very dilute inputs.

The unit converter contains exact-by-definition factors or conventional constants for the listed units. Conversion factors and units are explicit in `scientific_unit_converter.dart`; no online lookup or dynamic inference is performed.


## Periodic-table group-3 and block convention

CHEMVERSE uses a compact 18-group display in which La and Ac occupy group 3, with the detached continuation rows Ce–Lu and Th–Lr occupying columns 4–17. For the `block` field in this selected scheme, La and Ac are marked `d` (their listed ground-state outer configurations are `5d¹6s²` and `6d¹7s²`) while the detached continuation rows are marked `f`. The Royal Society of Chemistry's element records identify La and Ac as d-block and give those configurations. Group-3 membership remains a documented convention choice rather than a universal resolution; the app shows this note next to the dataset version.

- RSC, Lanthanum: https://periodic-table.rsc.org/element/57/
- RSC, Actinium: https://periodic-table.rsc.org/element/89/
