import 'package:chemverse/features/assistant/domain/assistant_models.dart';
import 'package:chemverse/features/assistant/domain/chemistry_assistant_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_elements.dart';

void main() {
  late ChemistryAssistantEngine assistant;

  setUp(() {
    assistant = ChemistryAssistantEngine(testElements);
  });

  test('calculates molar mass through the existing rational calculator', () {
    final reply = assistant.answer('molar mass H2O');

    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('18.015'));
    expect(reply.steps.any((step) => step.formula?.contains('H2O') ?? false),
        isTrue);
  });

  test('balances a reaction and reports atom conservation', () {
    final reply = assistant.answer('balance H2 + O2 -> H2O');

    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, '2H2 + O2 → 2H2O');
    expect(reply.steps.where((step) => step.formula != null), isNotEmpty);
  });

  test('calculates strong monoprotic acid pH only when strength is explicit', () {
    final reply = assistant.answer('pH strong acid C=0.01');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, 'pH = 2.0000');

    final ambiguous = assistant.answer('pH acid C=0.01');
    expect(ambiguous.kind, AssistantReplyKind.clarification);
    expect(ambiguous.summaryEn, contains('strong or weak'));
  });

  test('calculates weak acid pH using Ka and states its assumptions', () {
    final reply = assistant.answer('pH weak acid C=0.1 Ka=1.8e-5');

    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, startsWith('pH = '));
    expect(reply.notesEn.join(' '), contains('activities'));
  });

  test('refuses to approximate diprotic sulfuric acid as a strong monoprotic acid', () {
    final reply = assistant.answer('pH H2SO4 C=0.01');
    expect(reply.kind, AssistantReplyKind.clarification);
    expect(reply.summaryEn, contains('diprotic'));
  });

  test('solves the ideal gas law in the documented canonical units', () {
    final reply = assistant.answer(
      'gas P=831.4462618 kPa V=10 L n=1 mol T=? K',
    );

    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('T = 1000.000'));
    expect(reply.steps.any((step) => step.formula == 'PV = nRT'), isTrue);
  });

  test('supports Persian element lookup', () {
    final reply = assistant.answer('عنصر آهن');

    expect(reply.kind, AssistantReplyKind.element);
    expect(reply.titleEn, 'Iron (Fe)');
    expect(reply.titleFa, 'آهن (Fe)');
  });

  test('calculates electron count without claiming ionic stability', () {
    final reply = assistant.answer('electron count Fe3+');

    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('23 electron'));
    expect(reply.notesEn.join(' '), contains('does not establish'));
  });

  test('explains reviewed bilingual concepts', () {
    final reply = assistant.answer('استوکیومتری');

    expect(reply.kind, AssistantReplyKind.explanation);
    expect(reply.titleFa, 'استوکیومتری و واکنش‌دهندهٔ محدودکننده');
    expect(reply.steps.length, greaterThanOrEqualTo(3));
    expect(reply.sources, isNotEmpty);
  });

  test('routes educational questions to the reviewed knowledge base', () {
    expect(assistant.answer('What is pH').kind, AssistantReplyKind.explanation);
    expect(assistant.answer('molarity').kind, AssistantReplyKind.explanation);
    expect(assistant.answer('explain stoichiometry').kind, AssistantReplyKind.explanation);
    expect(assistant.answer('photon energy').kind, AssistantReplyKind.explanation);
    expect(assistant.answer('explain dilution').kind, AssistantReplyKind.explanation);
    expect(assistant.answer('what is VSEPR').kind, AssistantReplyKind.explanation);
    expect(assistant.answer('explain molecular formula').kind, AssistantReplyKind.explanation);
  });

  test('balances equations written with an equals sign without misrouting parameter assignments', () {
    final equation = assistant.answer('balance H2 + O2 = H2O');
    expect(equation.kind, AssistantReplyKind.calculation);
    expect(equation.summaryEn, '2H2 + O2 → 2H2O');

    expect(assistant.answer('molarity n=0.5 mol V=250 mL').kind,
        AssistantReplyKind.calculation);
    expect(assistant.answer('moles H2O mass=36 g').kind,
        AssistantReplyKind.calculation);
    expect(assistant.answer('prepare solution H2SO4 C=0.5 M V=250 mL').kind,
        AssistantReplyKind.calculation);
  });

  test('does not invent answers for unsupported questions', () {
    final reply = assistant.answer('predict the exact products of an unknown reaction');

    expect(reply.kind, AssistantReplyKind.unsupported);
    expect(reply.summaryEn, contains('will not invent'));
  });

  test('does not invent a standard atomic weight for technetium', () {
    final reply = assistant.answer('molar mass Tc');

    expect(reply.kind, AssistantReplyKind.clarification);
    expect(reply.summaryEn, contains('does not assign a standard atomic weight'));
  });


  test('converts compatible scientific units', () {
    final reply = assistant.answer('convert 25 mL to L');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('0.025'));

    final persianDigits = assistant.answer('تبدیل ۲۵ mL به L');
    expect(persianDigits.kind, AssistantReplyKind.calculation);
    expect(persianDigits.summaryFa, contains('0.025'));
  });

  test('calculates photon frequency and energy without claiming a measured line', () {
    final reply = assistant.answer('photon wavelength=500 nm');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('5.995849'));
    expect(reply.summaryEn, contains('3.972892e-19'));
    expect(reply.notesEn.join(' '), contains('does not identify an atomic transition'));
  });

  test('calculates the theoretical solute mass for solution preparation', () {
    final reply = assistant.answer(
      'prepare solution H2SO4 C=0.5 M V=250 mL',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('12.259'));
    expect(reply.steps.any((step) => step.formula == 'm = C × V × M'), isTrue);
  });

  test('converts mM and cm3 correctly in solution preparation', () {
    final reply = assistant.answer(
      'prepare solution H2O C=500 mM V=250 cm3',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('2.251')); // 0.125 mol × 18.015 g/mol
    expect(reply.steps.first.bodyEn, contains('0.5 mol'));
    expect(reply.steps.first.bodyEn, contains('0.25 L'));
  });

  test('calculates dilution from C1 V1 and V2', () {
    final reply = assistant.answer(
      'dilution C1=2 M V1=25 mL V2=250 mL C2=?',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('0.2'));
    expect(reply.steps.any((step) => step.formula == 'C₁V₁ = C₂V₂'), isTrue);
  });

  test('calculates limiting reagent and theoretical product yield', () {
    final reply = assistant.answer(
      'stoich H2 + O2 -> H2O; H2=4 g; O2=32 g',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('Limiting reagent: H2'));
    expect(reply.steps.any((step) => step.titleEn.contains('Theoretical H2O')), isTrue);
    expect(reply.notesEn.join(' '), contains('theoretical, not experimental'));
  });

  test('calculates buffer pH with Henderson-Hasselbalch', () {
    final reply = assistant.answer(
      'buffer pKa=4.76 base=0.1 acid=0.1',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, 'pH = 4.7600');
    expect(reply.steps.any((step) => step.formula?.contains('log₁₀') ?? false), isTrue);
  });

  test('converts cubic centimetres to litres in molarity calculations', () {
    final reply = assistant.answer('molarity n=0.5 mol V=250 cm3');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('2.000000'));
  });

  test('calculates molarity from amount and final solution volume', () {
    final reply = assistant.answer('molarity n=0.5 mol V=250 mL');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('2.000000'));
  });

  test('converts sample mass to moles using the existing molar mass engine', () {
    final reply = assistant.answer('moles H2O mass=36 g');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('1.998'));
  });

  test('accepts Persian wording and numerals for amount and mass calculations', () {
    final moles = assistant.answer('مول H2O جرم=۳۶ g');
    expect(moles.kind, AssistantReplyKind.calculation);
    expect(moles.summaryFa, contains('1.998'));

    final mass = assistant.answer('جرم H2O n=۲ mol');
    expect(mass.kind, AssistantReplyKind.calculation);
    expect(mass.summaryEn, contains('36.030'));
  });

  test('converts amount to mass and calculates particle count', () {
    final mass = assistant.answer('mass H2O n=2 mol');
    expect(mass.kind, AssistantReplyKind.calculation);
    expect(mass.summaryEn, contains('36.030'));

    final particles = assistant.answer('particles n=1 mol');
    expect(particles.kind, AssistantReplyKind.calculation);
    expect(particles.summaryEn, contains('6.02214'));
  });

  test('supports Persian numerals in gas and element lookup inputs', () {
    final gas = assistant.answer(
      'gas P=831.4462618 kPa V=10 L n=۱ mol T=? K',
    );
    expect(gas.kind, AssistantReplyKind.calculation);
    expect(gas.summaryEn, contains('T = 1000.000'));

    final element = assistant.answer('عنصر ۲۶');
    expect(element.kind, AssistantReplyKind.element);
    expect(element.titleEn, 'Iron (Fe)');
  });

  test('rejects duplicate symbols or atomic numbers in the assistant catalogue', () {
    expect(
      () => ChemistryAssistantEngine([...testElements, testElements.first]),
      throwsArgumentError,
    );
  });

  test('unit conversion errors are reported instead of escaping as ArgumentError', () {
    final reply = assistant.answer('convert 1 g to L');
    expect(reply.kind, AssistantReplyKind.error);
    expect(reply.summaryEn, contains('same physical dimension'));
  });

  test('invalid molarity and dilution inputs are handled safely', () {
    final invalidMolarity = assistant.answer('molarity n=0 mol V=250 mL');
    expect(invalidMolarity.kind, AssistantReplyKind.error);

    final impossibleDilution = assistant.answer(
      'dilution C1=2 M V1=300 mL V2=250 mL C2=?',
    );
    expect(impossibleDilution.kind, AssistantReplyKind.clarification);
  });

  test('calculates percent composition from a neutral formula', () {
    final reply = assistant.answer('percent composition H2O');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.titleEn, 'Mass percent composition of H2O');
    expect(reply.steps.length, 2);
    expect(reply.steps.first.bodyEn, contains('11.')); // hydrogen mass fraction
    expect(reply.steps.last.bodyEn, contains('88.')); // oxygen mass fraction
  });

  test('infers an empirical formula from complete elemental mass percentages', () {
    final reply = assistant.answer(
      'empirical formula C=40% H=6.7% O=53.3%',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.titleEn, 'Empirical formula: CH2O');
    expect(reply.notesEn.join(' '), contains('100.000%'));

    final ironOxide = assistant.answer(
      'empirical formula Fe=69.9% O=30.1%',
    );
    expect(ironOxide.kind, AssistantReplyKind.calculation);
    expect(ironOxide.titleEn, 'Empirical formula: Fe2O3');
  });

  test('accepts Persian digits for an empirical formula request', () {
    final reply = assistant.answer(
      'فرمول تجربی C=۴۰٪ H=۶٫۷٪ O=۵۳٫۳٪',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.titleFa, 'فرمول تجربی: CH2O');
  });

  test('calculates Gibbs free-energy change with explicit unit conversion', () {
    final reply = assistant.answer(
      'gibbs free energy ΔH=-92.2 kJ/mol ΔS=-198 J/mol/K T=298.15 K',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('-33.17'));
    expect(reply.notesEn.join(' '), contains('does not specify reaction rate'));

    final persian = assistant.answer(
      'انرژی آزاد گیبس ΔH=-۹۲٫۲ kJ/mol ΔS=-۱۹۸ J/mol/K T=۲۹۸٫۱۵ K',
    );
    expect(persian.kind, AssistantReplyKind.calculation);
    expect(persian.summaryFa, contains('-33.17'));

    final mixedUnits = assistant.answer(
      'gibbs free energy ΔH=-92200 J/mol ΔS=-0.198 kJ/mol/K T=25 °C',
    );
    expect(mixedUnits.kind, AssistantReplyKind.calculation);
    expect(mixedUnits.summaryEn, contains('-33.17'));
  });

  test('calculates calorimetry with normalized mass and specific-heat units', () {
    final reply = assistant.answer(
      'calorimetry m=0.1 kg c=4184 J/kg/K deltaT=10 K',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('4184.000 J'));
    expect(reply.notesEn.join(' '), contains('phase changes'));

    final persian = assistant.answer(
      'گرماسنجی m=۱۰۰ g c=۴٫۱۸۴ J/g/K ΔT=-۱۰ °C',
    );
    expect(persian.kind, AssistantReplyKind.calculation);
    expect(persian.summaryFa, contains('-4184.000 J'));
  });

  test('requires explicit calorimetry units and routes concept questions to glossary', () {
    final incomplete = assistant.answer(
      'calorimetry m=100 c=4.184 deltaT=10',
    );
    expect(incomplete.kind, AssistantReplyKind.clarification);
    expect(incomplete.summaryEn, contains('Units are required'));

    final concept = assistant.answer('explain calorimetry');
    expect(concept.kind, AssistantReplyKind.explanation);
  });

  test('solves Beer-Lambert concentration and absorbance in both directions', () {
    final concentration = assistant.answer(
      'beer-lambert A=0.5 epsilon=1000 L/mol/cm path=1 cm concentration=?',
    );
    expect(concentration.kind, AssistantReplyKind.calculation);
    expect(concentration.summaryEn, contains('0.0005000000 mol/L'));

    final absorbance = assistant.answer(
      'beer-lambert epsilon=1000 L/mol/cm path=10 mm concentration=0.5 mM',
    );
    expect(absorbance.kind, AssistantReplyKind.calculation);
    expect(absorbance.summaryEn, contains('A = 0.5000000'));

    final persian = assistant.answer(
      'قانون بیر–لامبرت A=۰٫۵ epsilon=۱۰۰۰ L/mol/cm path=۱۰ mm concentration=?',
    );
    expect(persian.kind, AssistantReplyKind.calculation);
    expect(persian.summaryFa, contains('0.0005000000 mol/L'));
  });

  test('requires one Beer-Lambert target and routes concept questions to glossary', () {
    final ambiguous = assistant.answer(
      'beer-lambert A=0.5 epsilon=1000 L/mol/cm path=1 cm concentration=0.0005 M',
    );
    expect(ambiguous.kind, AssistantReplyKind.clarification);

    final concept = assistant.answer('explain Beer-Lambert law');
    expect(concept.kind, AssistantReplyKind.explanation);
  });

  test('requires explicit thermodynamic units instead of guessing', () {
    final reply = assistant.answer(
      'gibbs free energy ΔH=-92.2 ΔS=-198 T=298.15',
    );
    expect(reply.kind, AssistantReplyKind.clarification);
    expect(reply.summaryEn, contains('Include units for all three values'));
  });

  test('routes a Gibbs concept question to the reviewed glossary', () {
    final reply = assistant.answer('explain Gibbs free energy');
    expect(reply.kind, AssistantReplyKind.explanation);
  });

  test('rejects temperature below absolute zero in Gibbs calculation', () {
    final reply = assistant.answer(
      'gibbs free energy ΔH=-10 kJ/mol ΔS=20 J/mol/K T=-300 °C',
    );
    expect(reply.kind, AssistantReplyKind.error);
    expect(reply.summaryEn, contains('at least 0 K'));
  });

  test('infers a molecular formula from an empirical formula and supplied molar mass', () {
    final reply = assistant.answer(
      'molecular formula empirical=CH2O M=180.16 g/mol',
    );
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.titleEn, 'Molecular formula: C6H12O6');
    expect(reply.steps.length, 3);
    expect(reply.steps.last.bodyEn, contains('6'));
    expect(reply.steps.last.formula, contains('× 6'));
    expect(reply.notesEn.join(' '), contains('not an independent measurement'));

    final persian = assistant.answer(
      'فرمول مولکولی empirical=CH2O M=۱۸۰٫۱۶ g/mol',
    );
    expect(persian.kind, AssistantReplyKind.calculation);
    expect(persian.titleFa, 'فرمول مولکولی: C6H12O6');
  });

  test('requires a unit for the supplied molecular molar mass', () {
    final reply = assistant.answer(
      'molecular formula empirical=CH2O M=180.16',
    );
    expect(reply.kind, AssistantReplyKind.clarification);
    expect(reply.summaryEn, contains('empirical formula and molecular molar mass'));
  });

  test('asks for clarification when molecular mass does not match an integer factor', () {
    final reply = assistant.answer(
      'molecular formula empirical=CH2O M=100 g/mol',
    );
    expect(reply.kind, AssistantReplyKind.clarification);
    expect(reply.summaryEn, contains('near-integer multiple'));
  });

  test('does not infer an empirical formula from incomplete percentages', () {
    final reply = assistant.answer('empirical formula C=40% H=6.7% O=40%');
    expect(reply.kind, AssistantReplyKind.clarification);
    expect(reply.summaryEn, contains('approximately 100%'));
  });

  test('accepts angstrom wavelength units for photon calculations', () {
    final reply = assistant.answer('photon wavelength=5000 angstrom');
    expect(reply.kind, AssistantReplyKind.calculation);
    expect(reply.summaryEn, contains('5.995849'));

    final persian = assistant.answer('فوتون طول موج=۵۰۰۰ Å');
    expect(persian.kind, AssistantReplyKind.calculation);
    expect(persian.summaryFa, contains('3.972892e-19'));
  });

  test('help lists only implemented tool formats', () {
    final reply = assistant.answer('help');

    expect(reply.steps.length, greaterThanOrEqualTo(10));
    final helpText = reply.steps.map((step) => step.bodyEn).join(' ');
    expect(helpText, contains('balance H2'));
    expect(helpText, contains('wavelength=500 nm'));
    expect(helpText, contains('prepare solution'));
    expect(helpText, contains('calorimetry'));
    expect(helpText, contains('Beer-Lambert'));
  });
}
