import 'package:chemverse/features/calculators/domain/composition_calculator.dart';
import 'package:chemverse/features/calculators/domain/molar_mass_calculator.dart';
import 'package:chemverse/features/equation_balancer/domain/equation_balancer.dart';
import 'package:chemverse/features/laboratory/domain/acid_base_calculator.dart';
import 'package:chemverse/features/laboratory/domain/beer_lambert_calculator.dart';
import 'package:chemverse/features/laboratory/domain/calorimetry_calculator.dart';
import 'package:chemverse/features/laboratory/domain/ideal_gas_calculator.dart';
import 'package:chemverse/features/laboratory/domain/scientific_unit_converter.dart';
import 'package:chemverse/features/laboratory/domain/solution_calculator.dart';
import 'package:chemverse/features/laboratory/domain/stoichiometry_calculator.dart';
import 'package:chemverse/features/laboratory/domain/thermodynamics_calculator.dart';
import 'package:chemverse/features/periodic_table/domain/element.dart';
import 'package:chemverse/features/periodic_table/domain/element_catalog.dart';
import 'package:chemverse/features/periodic_table/domain/ion_electron_calculator.dart';

import 'assistant_models.dart';
import 'chemistry_knowledge_base.dart';

/// Offline-first, tool-driven chemistry assistant.
///
/// Numeric answers are delegated to the application's deterministic domain
/// engines. Educational explanations come only from the reviewed bilingual
/// knowledge base. Unknown questions are explicitly declined rather than
/// answered with generated or guessed scientific facts.
class ChemistryAssistantEngine {
  factory ChemistryAssistantEngine(Iterable<ChemicalElement> elements) {
    final snapshot = List<ChemicalElement>.unmodifiable(elements);
    if (snapshot.isEmpty) {
      throw ArgumentError('The element catalogue must not be empty.');
    }
    final symbols = <String>{};
    final atomicNumbers = <int>{};
    for (final element in snapshot) {
      if (!symbols.add(element.symbol)) {
        throw ArgumentError('Duplicate element symbol: ${element.symbol}.');
      }
      if (!atomicNumbers.add(element.atomicNumber)) {
        throw ArgumentError('Duplicate atomic number: ${element.atomicNumber}.');
      }
      if (element.atomicNumber < 1 || element.atomicNumber > 118) {
        throw ArgumentError('Atomic number is outside the recognized range.');
      }
    }
    return ChemistryAssistantEngine._(snapshot);
  }

  ChemistryAssistantEngine._(this._elements)
      : _elementBySymbol = {
          for (final element in _elements) element.symbol: element,
        } {
    _molarMassCalculator = MolarMassCalculator(_elements);
    _compositionCalculator = CompositionCalculator(
      elements: _elements,
      molarMassCalculator: _molarMassCalculator,
    );
    _equationBalancer = ChemicalEquationBalancer(_elements);
  }

  final List<ChemicalElement> _elements;
  final Map<String, ChemicalElement> _elementBySymbol;
  late final MolarMassCalculator _molarMassCalculator;
  late final CompositionCalculator _compositionCalculator;
  late final ChemicalEquationBalancer _equationBalancer;

  static const _iupacSource = AssistantSource(
    labelEn: 'IUPAC Periodic Table',
    labelFa: 'جدول تناوبی IUPAC',
    url: 'https://iupac.org/what-we-do/periodic-table-of-elements/',
  );
  static const _ciaawSource = AssistantSource(
    labelEn: 'CIAAW — Standard Atomic Weights',
    labelFa: 'CIAAW — وزن‌های اتمی استاندارد',
    url: 'https://ciaaw.org/atomic-weights.htm',
  );

  static const _formulaAliases = <String, String>{
    'water': 'H2O',
    'آب': 'H2O',
    'carbon dioxide': 'CO2',
    'دی اکسید کربن': 'CO2',
    'دی‌اکسید کربن': 'CO2',
    'sodium chloride': 'NaCl',
    'سدیم کلرید': 'NaCl',
    'table salt': 'NaCl',
    'نمک طعام': 'NaCl',
    'ammonia': 'NH3',
    'آمونیاک': 'NH3',
    'sulfuric acid': 'H2SO4',
    'اسید سولفوریک': 'H2SO4',
  };

  static const _strongMonoproticAcids = {
    'HCl',
    'HBr',
    'HI',
    'HNO3',
    'HClO4',
  };
  static const _strongMonohydroxideBases = {
    'LiOH',
    'NaOH',
    'KOH',
    'RbOH',
    'CsOH',
  };

  ChemistryAssistantReply answer(String rawQuestion) {
    final question = rawQuestion.trim();
    if (question.isEmpty) return _clarification();

    final normalized = _normalize(question);
    if (_isHelpRequest(normalized)) return _helpReply();

    final compositionReply = _tryCompositionAnalysis(question, normalized);
    if (compositionReply != null) return compositionReply;

    final gibbsReply = _tryGibbsFreeEnergy(question, normalized);
    if (gibbsReply != null) return gibbsReply;

    final calorimetryReply = _tryCalorimetry(question, normalized);
    if (calorimetryReply != null) return calorimetryReply;

    final beerLambertReply = _tryBeerLambert(question, normalized);
    if (beerLambertReply != null) return beerLambertReply;

    final molecularFormulaReply = _tryMolecularFormula(question, normalized);
    if (molecularFormulaReply != null) return molecularFormulaReply;

    final photonReply = _tryPhotonEnergy(question, normalized);
    if (photonReply != null) return photonReply;

    final conversionReply = _tryUnitConversion(question, normalized);
    if (conversionReply != null) return conversionReply;

    final preparationReply = _trySolutionPreparation(question, normalized);
    if (preparationReply != null) return preparationReply;

    final dilutionReply = _tryDilution(question, normalized);
    if (dilutionReply != null) return dilutionReply;

    final stoichiometryReply = _tryStoichiometry(question, normalized);
    if (stoichiometryReply != null) return stoichiometryReply;

    final gasReply = _tryIdealGas(question, normalized);
    if (gasReply != null) return gasReply;

    final bufferReply = _tryBufferPh(question, normalized);
    if (bufferReply != null) return bufferReply;

    final phReply = _tryPh(question, normalized);
    if (phReply != null) return phReply;

    if (_hasReactionArrow(question) ||
        _containsAny(normalized, ['balance', 'موازنه', 'موازنه کن'])) {
      return _balanceReaction(question);
    }

    if (_containsAny(normalized, [
      'molar mass',
      'molecular mass',
      'جرم مولی',
      'جرم مولکولی',
    ])) {
      return _calculateMolarMass(question);
    }

    final molarityReply = _tryMolarity(question, normalized);
    if (molarityReply != null) return molarityReply;

    final amountReply = _tryMoleMassParticles(question, normalized);
    if (amountReply != null) return amountReply;

    final ionReply = _tryIonElectronCount(question);
    if (ionReply != null) return ionReply;

    final elementReply = _tryElementLookup(question);
    if (elementReply != null) return elementReply;

    final knowledgeEntry = ChemistryKnowledgeBase.find(normalized);
    if (knowledgeEntry != null) return knowledgeEntry.toReply();

    if (_looksLikeFormula(question)) return _calculateMolarMass(question);

    return _unsupportedReply();
  }

  ChemistryAssistantReply _calculateMolarMass(String question) {
    final formula = _extractFormula(question);
    if (formula == null || formula.isEmpty) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Which chemical formula should I calculate?',
        titleFa: 'جرم مولی کدام فرمول را محاسبه کنم؟',
        summaryEn: 'Enter a formula such as H2O, H2SO4, Ca(OH)2, Al2(SO4)3, or CuSO4·5H2O.',
        summaryFa: 'فرمولی مانند H2O، H2SO4، Ca(OH)2، Al2(SO4)3 یا CuSO4·5H2O وارد کن.',
      );
    }

    try {
      final result = _molarMassCalculator.calculate(formula);
      final contributionLines = result.contributions.map((item) {
        final element = _elementBySymbol[item.symbol]!;
        final atomicWeight = item.atomicWeight.toDecimalString(places: 8);
        final total = item.totalMass.toDecimalString(places: 8);
        return AssistantStep(
          titleEn: '${item.symbol} — ${element.name}',
          titleFa: '${item.symbol} — ${element.nameFa}',
          bodyEn: '${item.atomCount} atom(s) × $atomicWeight = $total g·mol⁻¹',
          bodyFa: '${item.atomCount} اتم × $atomicWeight = $total g·mol⁻¹',
          formula: '${item.atomCount} × $atomicWeight = $total',
        );
      }).toList(growable: false);
      final totalMass = result.molarMass.toDecimalString(places: 8);
      final sources = <AssistantSource>{
        for (final item in result.contributions)
          if (_elementBySymbol[item.symbol]!.massSourceUrl != null)
            AssistantSource(
              labelEn: _elementBySymbol[item.symbol]!.massSource ?? 'Atomic-weight source',
              labelFa: _elementBySymbol[item.symbol]!.massSource ?? 'منبع وزن اتمی',
              url: _elementBySymbol[item.symbol]!.massSourceUrl!,
            ),
      }.toList(growable: false);

      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Molar mass of $formula',
        titleFa: 'جرم مولی $formula',
        summaryEn: 'The calculated molar mass is $totalMass g·mol⁻¹.',
        summaryFa: 'جرم مولی محاسبه‌شده برابر $totalMass g·mol⁻¹ است.',
        steps: [
          AssistantStep(
            titleEn: 'Element-by-element contributions',
            titleFa: 'سهم تک‌تک عناصر',
            bodyEn: 'Multiply each element’s standard atomic weight by its atom count, then sum all contributions.',
            bodyFa: 'وزن اتمی استاندارد هر عنصر را در تعداد اتم‌های آن ضرب کن و سپس همهٔ سهم‌ها را جمع بزن.',
          ),
          ...contributionLines,
          AssistantStep(
            titleEn: 'Total',
            titleFa: 'جمع نهایی',
            bodyEn: 'Add the contributions to obtain the molar mass.',
            bodyFa: 'سهم‌ها را با هم جمع کن تا جرم مولی به‌دست آید.',
            formula: 'M($formula) = $totalMass g·mol⁻¹',
          ),
        ],
        notesEn: [
          'The calculation uses the bundled CIAAW standard atomic-weight values without converting unavailable values into estimated masses.',
          'Displayed digits are a presentation choice; the domain calculation retains rational arithmetic until formatting.',
        ],
        notesFa: [
          'محاسبه از وزن‌های اتمی استاندارد CIAAW در مجموعهٔ محلی استفاده می‌کند و برای دادهٔ ناموجود جرم تخمینی جایگزین نمی‌کند.',
          'تعداد رقم‌های نمایشی برای خوانایی انتخاب شده است؛ محاسبهٔ دامنه تا زمان نمایش از حساب گویا استفاده می‌کند.',
        ],
        sources: sources.isEmpty ? [_ciaawSource] : sources,
      );
    } on ElementMassUnavailableException catch (error) {
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'An isotope-specific mass is required',
        titleFa: 'جرم ایزوتوپ مشخص لازم است',
        summaryEn: 'CIAAW does not assign a standard atomic weight to ${error.symbol}. A representative mass number is not an isotopic mass, so I will not substitute it into a molar-mass calculation.',
        summaryFa: 'CIAAW برای ${error.symbol} وزن اتمی استاندارد تعیین نکرده است. عدد جرمی نوکلید نماینده، جرم ایزوتوپی نیست؛ بنابراین آن را به‌جای جرم مولی وارد نمی‌کنم.',
        notesEn: ['Choose a specific isotope with a measured isotopic mass before calculating this quantity.'],
        notesFa: ['برای محاسبهٔ این کمیت، ابتدا ایزوتوپ مشخصی با جرم ایزوتوپی اندازه‌گیری‌شده انتخاب کن.'],
        sources: [_ciaawSource],
      );
    } on ArgumentError {
      return _invalidFormulaReply();
    } on Exception {
      return _invalidFormulaReply();
    }
  }

  ChemistryAssistantReply _balanceReaction(String question) {
    final equation = _extractEquation(question);
    if (equation == null || !_hasReactionArrow(equation)) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Enter a complete chemical equation',
        titleFa: 'معادلهٔ شیمیایی کامل را وارد کن',
        summaryEn: 'Example: balance H2 + O2 -> H2O. Use ->, →, ⇌, or = as the reaction arrow.',
        summaryFa: 'نمونه: موازنه H2 + O2 -> H2O. از ->، →، ⇌ یا = برای پیکان واکنش استفاده کن.',
      );
    }

    try {
      final result = _equationBalancer.balance(equation);
      final balanceLines = result.elementCounts.entries.map((entry) {
        final balanced = entry.value.$1 == entry.value.$2;
        return AssistantStep(
          titleEn: '${entry.key} atom conservation',
          titleFa: 'پایستگی اتم ${entry.key}',
          bodyEn: 'Reactants: ${entry.value.$1} · Products: ${entry.value.$2} · ${balanced ? 'balanced' : 'not balanced'}',
          bodyFa: 'واکنش‌دهنده‌ها: ${entry.value.$1} · فرآورده‌ها: ${entry.value.$2} · ${balanced ? 'موازنه است' : 'موازنه نیست'}',
          formula: '${entry.value.$1} = ${entry.value.$2}',
        );
      }).toList(growable: false);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Balanced chemical equation',
        titleFa: 'معادلهٔ شیمیایی موازنه‌شده',
        summaryEn: result.balancedEquation,
        summaryFa: result.balancedEquation,
        steps: [
          AssistantStep(
            titleEn: 'Result',
            titleFa: 'نتیجه',
            bodyEn: 'The smallest positive integer coefficients found by exact rational linear algebra are shown below.',
            bodyFa: 'ضرایب صحیح مثبتِ کمینه که با جبر خطی دقیق روی اعداد گویا به‌دست آمده‌اند، در ادامه نمایش داده می‌شوند.',
            formula: result.balancedEquation,
          ),
          ...balanceLines,
        ],
        notesEn: ['This verifies conservation of each listed element. If the equation contains ionic species, total electric charge is included by the balancing engine.'],
        notesFa: ['این بررسی پایستگی هر عنصر را کنترل می‌کند. اگر معادله شامل گونه‌های یونی باشد، بار الکتریکی کل نیز در موتور موازنه لحاظ می‌شود.'],
      );
    } on EquationBalanceException {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The equation could not be balanced safely',
        titleFa: 'موازنهٔ ایمن معادله ممکن نشد',
        summaryEn: 'Check every formula, bracket, charge, and reaction side. The engine does not guess when the system is invalid or underdetermined.',
        summaryFa: 'فرمول‌ها، پرانتزها، بارها و دو سوی واکنش را بررسی کن. موتور در صورت نامعتبر یا کم‌تعیین بودن دستگاه حدس نمی‌زند.',
      );
    } on ArgumentError {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The equation input is invalid',
        titleFa: 'ورودی معادله نامعتبر است',
        summaryEn: 'Use valid chemical formulas and one reaction arrow, for example: Fe + O2 -> Fe2O3.',
        summaryFa: 'از فرمول‌های معتبر و یک پیکان واکنش استفاده کن؛ برای نمونه: Fe + O2 -> Fe2O3.',
      );
    } on Exception {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The equation input is invalid',
        titleFa: 'ورودی معادله نامعتبر است',
        summaryEn: 'Use valid chemical formulas and one reaction arrow, for example: Fe + O2 -> Fe2O3.',
        summaryFa: 'از فرمول‌های معتبر و یک پیکان واکنش استفاده کن؛ برای نمونه: Fe + O2 -> Fe2O3.',
      );
    }
  }

  ChemistryAssistantReply? _tryBufferPh(String question, String normalized) {
    if (!_containsAny(normalized, ['buffer', 'بافر']) ||
        !RegExp(r'\bpka\b', caseSensitive: false).hasMatch(normalized)) {
      return null;
    }
    final numericQuestion = _normalizeNumerals(question);
    double? readValue(List<String> labels) {
      final labelPattern = labels.map(RegExp.escape).join('|');
      final match = RegExp(
        '(?:$labelPattern)\\s*[:=]\\s*([+]?(?:\\d+(?:\\.\\d*)?|\\.\\d+)(?:[eE][+-]?\\d+)?)',
        caseSensitive: false,
      ).firstMatch(numericQuestion);
      return match == null ? null : double.tryParse(match.group(1)!);
    }

    final pKa = readValue(['pKa']);
    final base = readValue(['base', 'conjugate base', 'باز', 'باز مزدوج']);
    final acid = readValue(['acid', 'conjugate acid', 'اسید', 'اسید مزدوج']);
    if (pKa == null || base == null || acid == null ||
        !pKa.isFinite || !base.isFinite || !acid.isFinite || base <= 0 || acid <= 0) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide pKa and both buffer concentrations',
        titleFa: 'pKa و غلظت هر دو جزء بافر را وارد کن',
        summaryEn: 'Example: buffer pKa=4.76 base=0.1 acid=0.1. Concentrations must use the same unit.',
        summaryFa: 'نمونه: buffer pKa=4.76 base=0.1 acid=0.1. غلظت‌ها باید با یکای یکسان وارد شوند.',
      );
    }
    try {
      final value = AcidBaseCalculator.bufferPh(
        pKa: pKa,
        conjugateBaseConcentration: base,
        acidConcentration: acid,
      );
      final result = value.toStringAsFixed(4);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Buffer pH',
        titleFa: 'pH محلول بافر',
        summaryEn: 'pH = $result',
        summaryFa: 'pH = $result',
        steps: [
          AssistantStep(
            titleEn: 'Henderson–Hasselbalch equation',
            titleFa: 'معادلهٔ هندرسون–هاسلبالخ',
            bodyEn: 'Use pKa and the ratio of conjugate-base to acid concentrations.',
            bodyFa: 'از pKa و نسبت غلظت باز مزدوج به اسید استفاده می‌شود.',
            formula: 'pH = pKa + log₁₀([A⁻]/[HA])',
          ),
          AssistantStep(
            titleEn: 'Substitute values',
            titleFa: 'جای‌گذاری مقادیر',
            bodyEn: 'pKa = $pKa; [A⁻] = $base; [HA] = $acid.',
            bodyFa: 'pKa = $pKa؛ [A⁻] = $base؛ [HA] = $acid.',
            formula: 'pH = $pKa + log₁₀($base / $acid) = $result',
          ),
        ],
        notesEn: ['This is an ideal Henderson–Hasselbalch approximation. The two concentrations must use the same unit; activity effects and high-concentration non-ideality are not included.'],
        notesFa: ['این محاسبه تقریب ایده‌آل هندرسون–هاسلبالخ است. دو غلظت باید یکای یکسان داشته باشند؛ اثر فعالیت و ناایده‌آلی محلول‌های غلیظ لحاظ نشده است.'],
        sources: [
          const AssistantSource(
            labelEn: 'IUPAC Gold Book',
            labelFa: 'کتاب طلایی IUPAC',
            url: 'https://goldbook.iupac.org/',
          ),
        ],
      );
    } on ArgumentError {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The buffer input is outside the supported range',
        titleFa: 'ورودی بافر خارج از محدودهٔ پشتیبانی است',
        summaryEn: 'Check that pKa is finite and both concentrations are positive.',
        summaryFa: 'بررسی کن که pKa متناهی و هر دو غلظت مثبت باشند.',
      );
    } on Exception {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The buffer input is outside the supported range',
        titleFa: 'ورودی بافر خارج از محدودهٔ پشتیبانی است',
        summaryEn: 'Check that pKa is finite and both concentrations are positive.',
        summaryFa: 'بررسی کن که pKa متناهی و هر دو غلظت مثبت باشند.',
      );
    }
  }

  ChemistryAssistantReply? _tryPh(String question, String normalized) {
    final asksForPh = RegExp(r'\bph\b').hasMatch(normalized) ||
        normalized.contains('پی اچ') ||
        normalized.contains('اسیدیته');
    if (!asksForPh) return null;

    final isWeak = _containsAny(normalized, ['weak', 'ضعیف']);
    var isAcid = _containsAny(normalized, ['acid', 'اسید']);
    var isBase = _containsAny(normalized, ['base', 'باز']);
    var isStrong = _containsAny(normalized, ['strong', 'قوی']);
    var equivalents = 1;

    for (final formula in _strongMonoproticAcids) {
      if (question.contains(formula)) {
        isAcid = true;
        isStrong = true;
      }
    }
    for (final formula in _strongMonohydroxideBases) {
      if (question.contains(formula)) {
        isBase = true;
        isStrong = true;
      }
    }
    if (question.contains('H2SO4') ||
        normalized.contains('sulfuric acid') ||
        normalized.contains('اسید سولفوریک')) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'A stepwise equilibrium model is needed',
        titleFa: 'به مدل تعادل مرحله‌ای نیاز است',
        summaryEn: 'Sulfuric acid is diprotic; the second dissociation cannot be treated as complete in a general pH calculation. Use a full equilibrium model with both dissociation constants.',
        summaryFa: 'اسید سولفوریک دوپروتونی است؛ یونش دوم را نمی‌توان در محاسبهٔ عمومی pH کاملاً کامل فرض کرد. برای آن به مدل تعادل با هر دو ثابت یونش نیاز است.',
      );
    }
    if (!isAcid && !isBase && !isWeak && _extractConcentration(question) == null) {
      return null;
    }
    if (isAcid == isBase) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Specify acid or base',
        titleFa: 'اسید یا باز بودن را مشخص کن',
        summaryEn: 'Use “pH strong acid C=0.01” or “pH strong base C=0.01”. For a weak monoprotic species, also supply Ka or Kb.',
        summaryFa: 'از «pH strong acid C=0.01» یا «pH strong base C=0.01» استفاده کن. برای گونهٔ ضعیف تک‌پروتونی، Ka یا Kb را هم وارد کن.',
      );
    }
    if (!isWeak && !isStrong) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Specify whether the electrolyte is strong or weak',
        titleFa: 'قوی یا ضعیف بودن الکترولیت را مشخص کن',
        summaryEn: 'Do not assume every acid or base dissociates completely. Use “strong acid/base” for the complete-dissociation model, or “weak acid/base” and provide Ka/Kb.',
        summaryFa: 'فرض نکن هر اسید یا بازی کاملاً یونیده می‌شود. برای مدل تفکیک کامل «strong acid/base» یا برای گونهٔ ضعیف «weak acid/base» به‌همراه Ka/Kb را وارد کن.',
      );
    }

    final concentration = _extractConcentration(question);
    if (concentration == null || concentration <= 0 || !concentration.isFinite) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide a positive concentration',
        titleFa: 'غلظت مثبت وارد کن',
        summaryEn: 'Example: pH strong acid C=0.01. Concentration C is expressed in mol·L⁻¹.',
        summaryFa: 'نمونه: pH strong acid C=0.01. غلظت C بر حسب mol·L⁻¹ وارد می‌شود.',
      );
    }

    final equilibriumConstant = _extractEquilibriumConstant(question);
    if (isWeak && (equilibriumConstant == null || equilibriumConstant <= 0)) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Supply Ka or Kb for a weak species',
        titleFa: 'برای گونهٔ ضعیف Ka یا Kb را وارد کن',
        summaryEn: 'Example: pH weak acid C=0.1 Ka=1.8e-5. Use Ka for an acid and Kb for a base.',
        summaryFa: 'نمونه: pH weak acid C=0.1 Ka=1.8e-5. برای اسید از Ka و برای باز از Kb استفاده کن.',
      );
    }

    if (!isWeak && isBase) {
      for (final polybasic in ['Ba(OH)2', 'Ca(OH)2']) {
        if (question.contains(polybasic)) equivalents = 2;
      }
    }

    try {
      final value = isWeak
          ? AcidBaseCalculator.weakSolutionPh(
              concentrationMolPerLitre: concentration,
              equilibriumConstant: equilibriumConstant!,
              isAcid: isAcid,
            )
          : AcidBaseCalculator.strongSolutionPh(
              concentrationMolPerLitre: concentration,
              isAcid: isAcid,
              equivalentsPerFormulaUnit: equivalents,
            );
      final formatted = value.toStringAsFixed(4);
      final assumptions = isWeak
          ? 'Monoprotic weak species, 25 °C, ideal dilute-solution approximation.'
          : 'Complete dissociation using a monoprotic / one-equivalent model, 25 °C, aqueous solution; water autoionization is included.';
      final assumptionsFa = isWeak
          ? 'گونهٔ ضعیف تک‌پروتونی، دمای ۲۵ درجهٔ سلسیوس و تقریب محلول رقیق ایده‌آل.'
          : 'مدل تفکیک کامل با فرض تک‌پروتونی/یک‌معادل، محلول آبی در ۲۵ درجهٔ سلسیوس؛ خودیونش آب نیز لحاظ شده است.';
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Calculated pH',
        titleFa: 'pH محاسبه‌شده',
        summaryEn: 'pH = $formatted',
        summaryFa: 'pH = $formatted',
        steps: [
          AssistantStep(
            titleEn: 'Input data',
            titleFa: 'داده‌های ورودی',
            bodyEn: 'Concentration = $concentration mol·L⁻¹; ${isAcid ? 'acid' : 'base'}; ${isWeak ? 'weak equilibrium' : 'strong electrolyte'}.',
            bodyFa: 'غلظت = $concentration mol·L⁻¹؛ ${isAcid ? 'اسید' : 'باز'}؛ ${isWeak ? 'تعادل گونهٔ ضعیف' : 'الکترولیت قوی'}.',
          ),
          if (isWeak)
            AssistantStep(
              titleEn: 'Equilibrium constant',
              titleFa: 'ثابت تعادل',
              bodyEn: '${isAcid ? 'Ka' : 'Kb'} = $equilibriumConstant',
              bodyFa: '${isAcid ? 'Ka' : 'Kb'} = $equilibriumConstant',
              formula: '${isAcid ? 'Ka' : 'Kb'} = $equilibriumConstant',
            ),
          AssistantStep(
            titleEn: 'Model assumptions',
            titleFa: 'فرض‌های مدل',
            bodyEn: assumptions,
            bodyFa: assumptionsFa,
          ),
        ],
        notesEn: ['For rigorous thermodynamic pH, use activities and activity coefficients rather than concentrations.'],
        notesFa: ['برای pH ترمودینامیکی دقیق باید از فعالیت و ضریب فعالیت به‌جای غلظت استفاده شود.'],
      );
    } on ArgumentError {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The pH input is outside the supported range',
        titleFa: 'ورودی pH خارج از محدودهٔ پشتیبانی است',
        summaryEn: 'Check that concentration and equilibrium constants are finite and positive.',
        summaryFa: 'بررسی کن که غلظت و ثابت‌های تعادل مقادیر مثبت و متناهی باشند.',
      );
    } on Exception {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The pH input is outside the supported range',
        titleFa: 'ورودی pH خارج از محدودهٔ پشتیبانی است',
        summaryEn: 'Check that concentration and equilibrium constants are finite and positive.',
        summaryFa: 'بررسی کن که غلظت و ثابت‌های تعادل مقادیر مثبت و متناهی باشند.',
      );
    }
  }

  ChemistryAssistantReply? _tryMolarity(String question, String normalized) {
    if (!_containsAny(normalized, ['molarity', 'molar concentration', 'غلظت مولی'])) {
      return null;
    }
    final numericQuestion = _normalizeNumerals(question);
    final amountMatch = RegExp(
      r'\bn\s*=\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(mol|mmol)?',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final volumeMatch = RegExp(
      r'\bV\s*=\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(mL|ml|L|cm3|cm³)?',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    if (amountMatch == null && volumeMatch == null) return null;
    if (amountMatch == null || volumeMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide amount of substance and final solution volume',
        titleFa: 'مقدار ماده و حجم نهایی محلول را وارد کن',
        summaryEn: 'Example: molarity n=0.5 mol V=250 mL. The volume must be the final solution volume.',
        summaryFa: 'نمونه: molarity n=0.5 mol V=250 mL. حجم باید حجم نهایی محلول باشد.',
      );
    }
    final rawAmount = double.tryParse(amountMatch.group(1)!);
    final rawVolume = double.tryParse(volumeMatch.group(1)!);
    if (rawAmount == null || rawVolume == null) return _molarityInputError();
    final amountMol = amountMatch.group(2)?.toLowerCase() == 'mmol'
        ? rawAmount / 1000
        : rawAmount;
    final volumeUnit = volumeMatch.group(2)?.toLowerCase();
    final volumeLitres = volumeUnit == 'ml' || volumeUnit == 'cm3' || volumeUnit == 'cm³'
        ? rawVolume / 1000
        : rawVolume;
    try {
      final result = SolutionCalculator.molarity(
        moles: amountMol,
        volumeLitres: volumeLitres,
      );
      final formatted = result.toStringAsPrecision(7);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Molar concentration',
        titleFa: 'غلظت مولی',
        summaryEn: 'c = $formatted mol·L⁻¹',
        summaryFa: 'c = $formatted mol·L⁻¹',
        steps: [
          AssistantStep(
            titleEn: 'Convert to base units',
            titleFa: 'تبدیل به یکاهای پایه',
            bodyEn: 'n = $amountMol mol; V = $volumeLitres L.',
            bodyFa: 'n = $amountMol mol؛ V = $volumeLitres L.',
          ),
          AssistantStep(
            titleEn: 'Calculate molarity',
            titleFa: 'محاسبهٔ مولاریته',
            bodyEn: 'Divide amount of substance by final solution volume.',
            bodyFa: 'مقدار ماده را بر حجم نهایی محلول تقسیم کن.',
            formula: 'c = n / V = $formatted mol·L⁻¹',
          ),
        ],
        notesEn: ['Use the final volume of the solution, not the volume of solvent before dissolving the solute.'],
        notesFa: ['از حجم نهایی محلول استفاده کن، نه حجم حلال پیش از حل‌کردن مادهٔ حل‌شونده.'],
      );
    } on ArgumentError {
      return _molarityInputError();
    } on Exception {
      return _molarityInputError();
    }
  }

  ChemistryAssistantReply? _tryMoleMassParticles(String question, String normalized) {
    final wantsParticles = _containsAny(normalized, [
      'particle count', 'particles', 'number of particles', 'تعداد ذرات', 'تعداد مولکول',
    ]);
    final numericQuestion = _normalizeNumerals(question);
    final formula = _extractFormula(question);
    final amountMatch = RegExp(
      r'\b(?:n|moles?)\s*=\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(mol|mmol)?',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final massMatch = RegExp(
      r'(?:^|[;\s])(?:mass|m|جرم)\s*=\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(mg|g|kg)?',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final wantsMoles = _containsAny(normalized, [
          'moles', 'amount from mass', 'مول از جرم', 'محاسبه مول',
        ]) ||
        (formula != null && massMatch != null && normalized.contains('مول'));
    final wantsMass = _containsAny(normalized, [
          'mass from moles', 'mass of', 'جرم از مول',
        ]) ||
        (formula != null && amountMatch != null &&
            (normalized.contains('mass') || normalized.contains('جرم')));
    if (!wantsParticles && !wantsMoles && !wantsMass) return null;

    if (wantsParticles && amountMatch == null && massMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide an amount in moles or a mass and formula',
        titleFa: 'مقدار ماده بر حسب مول یا جرم و فرمول را وارد کن',
        summaryEn: 'Examples: particles n=0.5 mol; particles H2O mass=18 g.',
        summaryFa: 'نمونه‌ها: particles n=0.5 mol؛ particles H2O mass=18 g.',
      );
    }
    if (!wantsParticles && wantsMoles && massMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide a sample mass and formula',
        titleFa: 'جرم نمونه و فرمول را وارد کن',
        summaryEn: 'Example: moles H2O mass=36 g.',
        summaryFa: 'نمونه: moles H2O mass=36 g.',
      );
    }
    if (!wantsParticles && wantsMass && amountMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide amount of substance and formula',
        titleFa: 'مقدار ماده و فرمول را وارد کن',
        summaryEn: 'Example: mass H2O n=2 mol.',
        summaryFa: 'نمونه: mass H2O n=2 mol.',
      );
    }

    try {
      final molarMass = formula == null ? null : _molarMassCalculator.calculate(formula).molarMass.toDouble();
      double amountMol;
      double? sampleMassGrams;
      if (massMatch != null) {
        if (molarMass == null) return _amountSyntaxReply();
        final rawMass = double.tryParse(massMatch.group(1)!);
        if (rawMass == null || !rawMass.isFinite || rawMass <= 0) return _amountSyntaxReply();
        final unit = (massMatch.group(2) ?? 'g').toLowerCase();
        sampleMassGrams = switch (unit) {
          'kg' => rawMass * 1000,
          'mg' => rawMass / 1000,
          _ => rawMass,
        };
        amountMol = sampleMassGrams / molarMass;
      } else {
        final rawAmount = double.tryParse(amountMatch!.group(1)!);
        if (rawAmount == null || !rawAmount.isFinite || rawAmount <= 0) return _amountSyntaxReply();
        amountMol = amountMatch.group(2)?.toLowerCase() == 'mmol'
            ? rawAmount / 1000
            : rawAmount;
        if (wantsMass) sampleMassGrams = amountMol * (molarMass ?? (throw ArgumentError('Formula is required for mass conversion.')));
      }
      if (!amountMol.isFinite || amountMol <= 0 ||
          (sampleMassGrams != null &&
              (!sampleMassGrams.isFinite || sampleMassGrams <= 0))) {
        return _amountSyntaxReply();
      }

      final particleCount = amountMol * SolutionCalculator.avogadroConstant;
      if (!particleCount.isFinite) return _amountSyntaxReply();
      final steps = <AssistantStep>[
        AssistantStep(
          titleEn: 'Amount of substance',
          titleFa: 'مقدار ماده',
          bodyEn: 'n = ${amountMol.toStringAsPrecision(7)} mol.',
          bodyFa: 'n = ${amountMol.toStringAsPrecision(7)} mol.',
          formula: sampleMassGrams == null || molarMass == null
              ? 'n = $amountMol mol'
              : 'n = m / M = $sampleMassGrams / $molarMass',
        ),
      ];
      if (sampleMassGrams != null) {
        steps.add(AssistantStep(
          titleEn: 'Sample mass',
          titleFa: 'جرم نمونه',
          bodyEn: 'm = ${sampleMassGrams.toStringAsPrecision(7)} g.',
          bodyFa: 'm = ${sampleMassGrams.toStringAsPrecision(7)} g.',
          formula: 'm = n × M',
        ));
      }
      if (wantsParticles) {
        steps.add(AssistantStep(
          titleEn: 'Entity count',
          titleFa: 'تعداد موجودیت‌ها',
          bodyEn: 'Multiply the amount in moles by the exact Avogadro constant.',
          bodyFa: 'مقدار ماده بر حسب مول را در ثابت دقیق آووگادرو ضرب کن.',
          formula: 'N = n × Nₐ = ${particleCount.toStringAsPrecision(7)}',
        ));
      }
      final summaryEn = wantsParticles
          ? 'Entity count = ${particleCount.toStringAsPrecision(7)}'
          : wantsMass
              ? 'Mass = ${sampleMassGrams!.toStringAsPrecision(7)} g'
              : 'Amount = ${amountMol.toStringAsPrecision(7)} mol';
      final summaryFa = wantsParticles
          ? 'تعداد موجودیت‌ها = ${particleCount.toStringAsPrecision(7)}'
          : wantsMass
              ? 'جرم = ${sampleMassGrams!.toStringAsPrecision(7)} g'
              : 'مقدار ماده = ${amountMol.toStringAsPrecision(7)} mol';
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: wantsParticles ? 'Number of entities' : wantsMass ? 'Mass from amount' : 'Amount from mass',
        titleFa: wantsParticles ? 'تعداد موجودیت‌ها' : wantsMass ? 'جرم از مقدار ماده' : 'مقدار ماده از جرم',
        summaryEn: summaryEn,
        summaryFa: summaryFa,
        steps: steps,
        notesEn: [if (wantsParticles) 'The count refers to the specified entities (atoms, molecules, ions, or formula units); the chemical formula identifies the sample but does not change Avogadro’s constant.'],
        notesFa: [if (wantsParticles) 'تعداد به موجودیت مشخص‌شده (اتم، مولکول، یون یا واحد فرمولی) مربوط است؛ فرمول نمونه ثابت آووگادرو را تغییر نمی‌دهد.'],
        sources: [
          const AssistantSource(
            labelEn: 'NIST — Fundamental Physical Constants',
            labelFa: 'NIST — ثابت‌های بنیادی فیزیکی',
            url: 'https://physics.nist.gov/cuu/Constants/',
          ),
        ],
      );
    } on ArgumentError {
      return _amountSyntaxReply();
    } on Exception {
      return _amountSyntaxReply();
    }
  }

  ChemistryAssistantReply _molarityInputError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The molarity input is invalid',
        titleFa: 'ورودی مولاریته نامعتبر است',
        summaryEn: 'Amount and final solution volume must be finite and positive.',
        summaryFa: 'مقدار ماده و حجم نهایی محلول باید مثبت و متناهی باشند.',
      );

  ChemistryAssistantReply _amountSyntaxReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Check the mass, amount, and chemical formula',
        titleFa: 'جرم، مقدار ماده و فرمول شیمیایی را بررسی کن',
        summaryEn: 'Use a valid formula and positive finite values. Examples: moles H2O mass=36 g; mass H2O n=2 mol; particles n=0.5 mol.',
        summaryFa: 'از فرمول معتبر و مقادیر مثبت و متناهی استفاده کن. نمونه‌ها: moles H2O mass=36 g؛ mass H2O n=2 mol؛ particles n=0.5 mol.',
      );

  ChemistryAssistantReply? _tryCompositionAnalysis(
    String question,
    String normalized,
  ) {
    final empiricalRequested = _containsAny(normalized, [
      'empirical formula',
      'فرمول تجربی',
      'فرمول ساده',
    ]);
    final percentageRequested = _containsAny(normalized, [
      'percent composition',
      'percentage composition',
      'mass percent composition',
      'درصد ترکیب',
      'درصد جرمی',
    ]);
    if (!empiricalRequested && !percentageRequested) return null;

    if (empiricalRequested) {
      final numericQuestion = _normalizeNumerals(question);
      final assignments = RegExp(
        r'\b([A-Z][a-z]?)\s*[:=]\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*[%٪]?',
      ).allMatches(numericQuestion).toList(growable: false);
      final massPercentages = <String, double>{};
      for (final match in assignments) {
        final symbol = match.group(1)!;
        final value = double.tryParse(match.group(2)!);
        if (value == null || massPercentages.containsKey(symbol)) {
          return _empiricalFormulaInputReply();
        }
        massPercentages[symbol] = value;
      }
      if (massPercentages.isEmpty) return null;
      if (massPercentages.length < 2) return _empiricalFormulaInputReply();

      try {
        final result = _compositionCalculator.empiricalFormulaFromMassPercentages(
          massPercentages,
        );
        final ratioSteps = result.moleRatios.entries.map((entry) {
          final element = _elementBySymbol[entry.key]!;
          return AssistantStep(
            titleEn: '${entry.key} — ${element.name}',
            titleFa: '${entry.key} — ${element.nameFa}',
            bodyEn: 'Relative mole ratio = ${entry.value.toStringAsFixed(5)}',
            bodyFa: 'نسبت مولی نسبی = ${entry.value.toStringAsFixed(5)}',
          );
        }).toList(growable: false);
        final total = result.inputPercentageTotal.toStringAsFixed(3);
        return ChemistryAssistantReply(
          kind: AssistantReplyKind.calculation,
          titleEn: 'Empirical formula: ${result.formula}',
          titleFa: 'فرمول تجربی: ${result.formula}',
          summaryEn: 'The inferred simplest whole-number formula is ${result.formula}.',
          summaryFa: 'فرمول ساده‌ترین نسبت عدد صحیح به‌دست‌آمده ${result.formula} است.',
          steps: [
            AssistantStep(
              titleEn: 'Convert mass percentages to relative mole amounts',
              titleFa: 'تبدیل درصد جرمی به مقدار مولی نسبی',
              bodyEn: 'For each element, divide its mass percentage by its standard atomic weight.',
              bodyFa: 'برای هر عنصر، درصد جرمی آن را بر وزن اتمی استاندارد تقسیم کن.',
              formula: 'nᵢ ∝ wᵢ / Aᵣ,ᵢ',
            ),
            ...ratioSteps,
            AssistantStep(
              titleEn: 'Reduce to the simplest whole-number ratio',
              titleFa: 'کاهش نسبت به کوچک‌ترین اعداد صحیح',
              bodyEn: 'The smallest integer multiplier accepted by the documented approximation rule is ${result.multiplier}.',
              bodyFa: 'کوچک‌ترین ضریب صحیح پذیرفته‌شده با قاعدهٔ تقریب مستند برابر ${result.multiplier} است.',
              formula: 'Empirical formula = ${result.formula}',
            ),
          ],
          notesEn: [
            'The supplied mass percentages sum to $total%.',
            'Integer ratios are inferred with an absolute ratio tolerance of 0.03 and a maximum multiplier of 24. Check analytical uncertainty and do not treat this inference as a molecular formula.',
          ],
          notesFa: [
            'مجموع درصدهای جرمی واردشده $total% است.',
            'نسبت‌های صحیح با تلورانس مطلق ۰٫۰۳ و حداکثر ضریب ۲۴ استنباط شده‌اند. عدم‌قطعیت آنالیز را بررسی کن و این نتیجه را با فرمول مولکولی یکسان ندان.',
          ],
          sources: [_ciaawSource],
        );
      } on ElementMassUnavailableException catch (error) {
        return ChemistryAssistantReply(
          kind: AssistantReplyKind.clarification,
          titleEn: 'A standard atomic weight is unavailable',
          titleFa: 'وزن اتمی استاندارد موجود نیست',
          summaryEn: 'No CIAAW standard atomic weight is bundled for ${error.symbol}; empirical ratios cannot be inferred by substituting a representative mass number.',
          summaryFa: 'وزن اتمی استاندارد CIAAW برای ${error.symbol} در دادهٔ محلی موجود نیست؛ عدد جرمی نوکلید نماینده جایگزین آن نمی‌شود.',
          sources: [_ciaawSource],
        );
      } on ArgumentError {
        return _empiricalFormulaInputReply();
      } on Exception {
        return _empiricalFormulaInputReply();
      }
    }

    final formula = _extractFormula(question);
    if (formula == null) return null;
    try {
      final percentages = _compositionCalculator.percentageComposition(formula);
      final steps = percentages.entries.map((entry) {
        final element = _elementBySymbol[entry.key]!;
        final formatted = entry.value.toStringAsFixed(4);
        return AssistantStep(
          titleEn: '${entry.key} — ${element.name}',
          titleFa: '${entry.key} — ${element.nameFa}',
          bodyEn: '$formatted% by mass',
          bodyFa: '$formatted٪ جرمی',
          formula: 'w(${entry.key}) = $formatted%',
        );
      }).toList(growable: false);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Mass percent composition of $formula',
        titleFa: 'درصد ترکیب جرمی $formula',
        summaryEn: 'Calculated from the bundled standard atomic weights.',
        summaryFa: 'بر اساس وزن‌های اتمی استاندارد موجود در دادهٔ محلی محاسبه شد.',
        steps: steps,
        notesEn: ['Values are theoretical formula-based mass fractions; isotopic composition and source uncertainties are not propagated into these displayed percentages.'],
        notesFa: ['مقادیر، کسرهای جرمی نظری بر مبنای فرمول هستند؛ ترکیب ایزوتوپی و عدم‌قطعیت منبع در درصدهای نمایشی منتشر نشده‌اند.'],
        sources: [_ciaawSource],
      );
    } on ElementMassUnavailableException catch (error) {
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'A standard atomic weight is unavailable',
        titleFa: 'وزن اتمی استاندارد موجود نیست',
        summaryEn: 'No CIAAW standard atomic weight is bundled for ${error.symbol}.',
        summaryFa: 'وزن اتمی استاندارد CIAAW برای ${error.symbol} در دادهٔ محلی موجود نیست.',
        sources: [_ciaawSource],
      );
    } on Exception {
      return _percentageCompositionInputReply();
    }
  }

  ChemistryAssistantReply? _tryCalorimetry(
    String question,
    String normalized,
  ) {
    if (!_containsAny(normalized, [
      'calorimetry',
      'heat calculation',
      'گرماسنجی',
      'محاسبه گرما',
    ])) {
      return null;
    }

    final numericQuestion = _normalizeNumerals(question);
    const number = r'([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)';
    final massMatch = RegExp(
      '(?:mass|m|جرم)\\s*[:=]\\s*$number\\s*(mg|g|kg)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final heatCapacityMatch = RegExp(
      '(?:specific\\s*heat|heat\\s*capacity|c|ظرفیت\\s*گرمایی\\s*ویژه)\\s*[:=]\\s*$number\\s*((?:kJ|J)/(?:kg|g)/(?:K|°C|C))',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final temperatureChangeMatch = RegExp(
      '(?:delta\\s*T|ΔT|temperature\\s*change|تغییر\\s*دما)\\s*[:=]\\s*$number\\s*(K|°C|C)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);

    if (massMatch == null && heatCapacityMatch == null &&
        temperatureChangeMatch == null) {
      return null;
    }
    if (massMatch == null || heatCapacityMatch == null ||
        temperatureChangeMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide mass, specific heat and temperature change',
        titleFa: 'جرم، گرمای ویژه و تغییر دما را وارد کن',
        summaryEn: 'Example: calorimetry m=100 g c=4.184 J/g/K deltaT=10 K. Units are required for every value.',
        summaryFa: 'نمونه: گرماسنجی m=۱۰۰ g c=۴٫۱۸۴ J/g/K deltaT=۱۰ K. برای همهٔ مقدارها باید یکا وارد شود.',
      );
    }

    final massValue = double.tryParse(massMatch.group(1)!);
    final heatCapacityValue = double.tryParse(heatCapacityMatch.group(1)!);
    final deltaTemperature = double.tryParse(temperatureChangeMatch.group(1)!);
    if (massValue == null || heatCapacityValue == null ||
        deltaTemperature == null || !massValue.isFinite ||
        !heatCapacityValue.isFinite || !deltaTemperature.isFinite) {
      return _calorimetryInputError();
    }

    final massUnit = massMatch.group(2)!.toLowerCase();
    final massGrams = switch (massUnit) {
      'kg' => massValue * 1000,
      'mg' => massValue / 1000,
      _ => massValue,
    };
    final heatCapacityUnit = heatCapacityMatch.group(2)!
        .toLowerCase()
        .replaceAll('°', '');
    final specificHeat = switch (heatCapacityUnit) {
      'j/kg/k' || 'j/kg/c' => heatCapacityValue / 1000,
      'kj/kg/k' || 'kj/kg/c' => heatCapacityValue,
      'kj/g/k' || 'kj/g/c' => heatCapacityValue * 1000,
      _ => heatCapacityValue,
    };

    try {
      final result = CalorimetryCalculator.calculate(
        massGrams: massGrams,
        specificHeatJPerGramKelvin: specificHeat,
        temperatureChangeKelvin: deltaTemperature,
      );
      final qJ = result.heatJoules.toStringAsPrecision(7);
      final qKJ = result.heatKilojoules.toStringAsPrecision(7);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Calorimetry heat change',
        titleFa: 'تغییر گرما در گرماسنجی',
        summaryEn: 'q = $qJ J ($qKJ kJ)',
        summaryFa: 'q = $qJ J ($qKJ kJ)',
        steps: [
          AssistantStep(
            titleEn: 'Normalize units',
            titleFa: 'یکسان‌سازی یکاها',
            bodyEn: 'm = ${massGrams.toStringAsPrecision(7)} g; c = ${specificHeat.toStringAsPrecision(7)} J/(g·K); ΔT = ${deltaTemperature.toStringAsPrecision(7)} K.',
            bodyFa: 'm = ${massGrams.toStringAsPrecision(7)} g؛ c = ${specificHeat.toStringAsPrecision(7)} J/(g·K)؛ ΔT = ${deltaTemperature.toStringAsPrecision(7)} K.',
          ),
          AssistantStep(
            titleEn: 'Apply the heat equation',
            titleFa: 'اعمال رابطهٔ گرما',
            bodyEn: 'Multiply mass, specific heat capacity and temperature change.',
            bodyFa: 'جرم، گرمای ویژه و تغییر دما را در هم ضرب کن.',
            formula: 'q = mcΔT = $qJ J',
          ),
        ],
        notesEn: [
          'A positive q means heat is gained by the sample under this sign convention; a negative q means heat is released.',
          'This is a constant-specific-heat model. It does not include phase changes, heat loss, calorimeter heat capacity or temperature-dependent specific heat.',
        ],
        notesFa: [
          'با این قرارداد علامت، q مثبت یعنی نمونه گرما می‌گیرد و q منفی یعنی گرما آزاد می‌کند.',
          'این مدل گرمای ویژه را ثابت فرض می‌کند و تغییر فاز، اتلاف گرما، ظرفیت گرمایی خود کالریمتر یا وابستگی گرمای ویژه به دما را لحاظ نمی‌کند.',
        ],
        sources: [
          const AssistantSource(
            labelEn: 'IUPAC Gold Book',
            labelFa: 'کتاب طلایی IUPAC',
            url: 'https://goldbook.iupac.org/',
          ),
        ],
      );
    } on ArgumentError {
      return _calorimetryInputError();
    } on Exception {
      return _calorimetryInputError();
    }
  }

  ChemistryAssistantReply _calorimetryInputError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The calorimetry input is invalid',
        titleFa: 'ورودی گرماسنجی نامعتبر است',
        summaryEn: 'Mass and specific heat must be positive and finite; temperature change must be finite. Check all units.',
        summaryFa: 'جرم و گرمای ویژه باید مثبت و متناهی و تغییر دما متناهی باشد. همهٔ یکاها را بررسی کن.',
      );

  ChemistryAssistantReply? _tryBeerLambert(
    String question,
    String normalized,
  ) {
    if (!_containsAny(normalized, [
      'beer lambert',
      'beer-lambert',
      'قانون بیر',
      'قانون بیر–لامبرت',
    ])) {
      return null;
    }

    final numericQuestion = _normalizeNumerals(question);
    const number = r'([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)';
    final epsilonMatch = RegExp(
      '(?:epsilon|ε)\\s*[:=]\\s*$number\\s*(L/mol/cm|L·mol⁻¹·cm⁻¹)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final pathMatch = RegExp(
      '(?:path(?:\\s*length)?|طول\\s*مسیر)\\s*[:=]\\s*$number\\s*(cm|mm)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final absorbanceMatch = RegExp(
      '(?:absorbance|A|جذب)\\s*[:=]\\s*$number',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final concentrationMatch = RegExp(
      '(?:concentration|c|غلظت)\\s*[:=]\\s*$number\\s*(mmol/L|mol/L|mM|M)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);

    if (epsilonMatch == null && pathMatch == null &&
        absorbanceMatch == null && concentrationMatch == null) {
      return null;
    }
    if (epsilonMatch == null || pathMatch == null ||
        (absorbanceMatch == null && concentrationMatch == null) ||
        (absorbanceMatch != null && concentrationMatch != null)) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide one Beer-Lambert target',
        titleFa: 'یک مجهول برای قانون بیر–لامبرت مشخص کن',
        summaryEn: 'Use epsilon with L/mol/cm, path with cm or mm, and either absorbance A or concentration c (mol/L or mmol/L). Example: Beer-Lambert A=0.5 epsilon=1000 L/mol/cm path=1 cm concentration=?',
        summaryFa: 'ε را با L/mol/cm، طول مسیر را با cm یا mm و یکی از جذب A یا غلظت c را وارد کن. نمونه: قانون بیر–لامبرت A=۰٫۵ epsilon=۱۰۰۰ L/mol/cm path=۱ cm concentration=?',
      );
    }

    final epsilon = double.tryParse(epsilonMatch.group(1)!);
    final rawPath = double.tryParse(pathMatch.group(1)!);
    if (epsilon == null || rawPath == null ||
        !epsilon.isFinite || !rawPath.isFinite) {
      return _beerLambertInputError();
    }
    final pathCm = pathMatch.group(2)!.toLowerCase() == 'mm'
        ? rawPath / 10
        : rawPath;

    try {
      late final BeerLambertResult result;
      late final bool solvedAbsorbance;
      if (concentrationMatch != null) {
        final rawConcentration = double.tryParse(concentrationMatch.group(1)!);
        if (rawConcentration == null || !rawConcentration.isFinite) {
          return _beerLambertInputError();
        }
        final concentrationUnit = concentrationMatch.group(2)!.toLowerCase();
        final concentration = concentrationUnit == 'mmol/l' ||
                concentrationUnit == 'mm'
            ? rawConcentration / 1000
            : rawConcentration;
        result = BeerLambertCalculator.calculateAbsorbance(
          molarAbsorptivityLPerMolCm: epsilon,
          pathLengthCm: pathCm,
          concentrationMolPerL: concentration,
        );
        solvedAbsorbance = true;
      } else {
        final absorbance = double.tryParse(absorbanceMatch!.group(1)!);
        if (absorbance == null || !absorbance.isFinite) {
          return _beerLambertInputError();
        }
        result = BeerLambertCalculator.calculateConcentration(
          absorbance: absorbance,
          molarAbsorptivityLPerMolCm: epsilon,
          pathLengthCm: pathCm,
        );
        solvedAbsorbance = false;
      }
      final aText = result.absorbance.toStringAsPrecision(7);
      final cText = result.concentrationMolPerL.toStringAsPrecision(7);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: solvedAbsorbance ? 'Beer-Lambert absorbance' : 'Concentration from absorbance',
        titleFa: solvedAbsorbance ? 'جذب بر اساس قانون بیر–لامبرت' : 'غلظت از روی جذب نوری',
        summaryEn: solvedAbsorbance ? 'A = $aText' : 'c = $cText mol/L',
        summaryFa: solvedAbsorbance ? 'A = $aText' : 'c = $cText mol/L',
        steps: [
          AssistantStep(
            titleEn: 'Use the Beer-Lambert relationship',
            titleFa: 'استفاده از رابطهٔ بیر–لامبرت',
            bodyEn: 'ε = ${epsilon.toStringAsPrecision(7)} L·mol⁻¹·cm⁻¹; l = ${pathCm.toStringAsPrecision(7)} cm.',
            bodyFa: 'ε = ${epsilon.toStringAsPrecision(7)} L·mol⁻¹·cm⁻¹؛ l = ${pathCm.toStringAsPrecision(7)} cm.',
            formula: 'A = εlc',
          ),
          AssistantStep(
            titleEn: 'Result',
            titleFa: 'نتیجه',
            bodyEn: 'A = $aText; c = $cText mol/L.',
            bodyFa: 'A = $aText؛ c = $cText mol/L.',
          ),
        ],
        notesEn: [
          'Absorbance is dimensionless. The calculation assumes a suitable linear Beer-Lambert measurement regime and does not correct for scattering, stray light, chemical equilibria or instrument effects.',
        ],
        notesFa: [
          'جذب بی‌بُعد است. محاسبه فرض می‌کند اندازه‌گیری در ناحیهٔ خطی و مناسب قانون بیر–لامبرت انجام شده و پراکندگی، نور سرگردان، تعادل شیمیایی یا اثر دستگاهی را اصلاح نمی‌کند.',
        ],
        sources: [
          const AssistantSource(
            labelEn: 'IUPAC Gold Book',
            labelFa: 'کتاب طلایی IUPAC',
            url: 'https://goldbook.iupac.org/',
          ),
        ],
      );
    } on ArgumentError {
      return _beerLambertInputError();
    } on Exception {
      return _beerLambertInputError();
    }
  }

  ChemistryAssistantReply _beerLambertInputError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The Beer-Lambert input is invalid',
        titleFa: 'ورودی قانون بیر–لامبرت نامعتبر است',
        summaryEn: 'Check that absorbance is non-negative and epsilon, path length and concentration are within valid ranges.',
        summaryFa: 'نامنفی‌بودن جذب و معتبر بودن ضریب جذب مولی، طول مسیر و غلظت را بررسی کن.',
      );

  ChemistryAssistantReply? _tryGibbsFreeEnergy(
    String question,
    String normalized,
  ) {
    if (!_containsAny(normalized, [
      'gibbs free energy',
      'gibbs energy',
      'انرژی آزاد گیبس',
    ])) {
      return null;
    }
    final hasAssignments = RegExp(
      r'(?:delta\s*H|ΔH|enthalpy|آنتالپی)\s*[:=]|(?:delta\s*S|ΔS|entropy|آنتروپی)\s*[:=]|(?:\bT\b|temperature|دما)\s*[:=]',
      caseSensitive: false,
    ).hasMatch(question);
    if (!hasAssignments) return null;

    final numericQuestion = _normalizeNumerals(question);
    const number = r'([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)';
    final enthalpyMatch = RegExp(
      '(?:delta\\s*H|ΔH|enthalpy|آنتالپی)\\s*[:=]\\s*$number\\s*(kJ/mol|J/mol)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final entropyMatch = RegExp(
      '(?:delta\\s*S|ΔS|entropy|آنتروپی)\\s*[:=]\\s*$number\\s*(kJ/mol/K|J/mol/K)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final temperatureMatch = RegExp(
      '(?:\\bT\\b|temperature|دما)\\s*[:=]\\s*$number\\s*(K|°C|C)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);

    if (enthalpyMatch == null || entropyMatch == null || temperatureMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide enthalpy, entropy and temperature',
        titleFa: 'آنتالپی، آنتروپی و دما را وارد کن',
        summaryEn: 'Example: Gibbs free energy ΔH=-92.2 kJ/mol ΔS=-198 J/mol/K T=298.15 K. Include units for all three values: ΔH in kJ/mol or J/mol, ΔS in J/mol/K or kJ/mol/K, and T in K or °C.',
        summaryFa: 'نمونه: انرژی آزاد گیبس ΔH=-92.2 kJ/mol ΔS=-198 J/mol/K T=298.15 K. برای هر سه مقدار یکا وارد کن: ΔH بر حسب kJ/mol یا J/mol، ΔS بر حسب J/mol/K یا kJ/mol/K و T بر حسب K یا °C.',
      );
    }

    final rawEnthalpy = double.tryParse(enthalpyMatch.group(1)!);
    final rawEntropy = double.tryParse(entropyMatch.group(1)!);
    final rawTemperature = double.tryParse(temperatureMatch.group(1)!);
    if (rawEnthalpy == null || rawEntropy == null || rawTemperature == null ||
        !rawEnthalpy.isFinite || !rawEntropy.isFinite ||
        !rawTemperature.isFinite) {
      return _gibbsInputError();
    }
    final enthalpyUnit = enthalpyMatch.group(2)!.toLowerCase();
    final entropyUnit = entropyMatch.group(2)!.toLowerCase();
    final temperatureUnit = temperatureMatch.group(2)!.toLowerCase();
    final deltaH = enthalpyUnit == 'j/mol' ? rawEnthalpy / 1000 : rawEnthalpy;
    final deltaS = entropyUnit.startsWith('j/') || entropyUnit.startsWith('j ')
        ? rawEntropy / 1000
        : rawEntropy;
    final temperatureKelvin = temperatureUnit == 'c' || temperatureUnit == '°c'
        ? rawTemperature + 273.15
        : rawTemperature;

    try {
      final result = ThermodynamicsCalculator.gibbsFreeEnergy(
        deltaHkJPerMol: deltaH,
        deltaSkJPerMolKelvin: deltaS,
        temperatureKelvin: temperatureKelvin,
      );
      final hText = deltaH.toStringAsPrecision(7);
      final sText = deltaS.toStringAsPrecision(7);
      final tText = temperatureKelvin.toStringAsPrecision(7);
      final gText = result.deltaGkJPerMol.toStringAsPrecision(7);
      final interpretationEn = result.deltaGkJPerMol < 0
          ? 'The forward direction is thermodynamically favourable under the stated conditions.'
          : result.deltaGkJPerMol > 0
              ? 'The forward direction is not thermodynamically favourable under the stated conditions.'
              : 'The calculated Gibbs change is zero at the supplied precision; interpret it in the context of the supplied standard or actual-state data.';
      final interpretationFa = result.deltaGkJPerMol < 0
          ? 'جهت رفت از دید ترمودینامیکی در شرایط داده‌شده مطلوب است.'
          : result.deltaGkJPerMol > 0
              ? 'جهت رفت از دید ترمودینامیکی در شرایط داده‌شده مطلوب نیست.'
              : 'تغییر گیبس در دقت ورودی صفر به‌دست آمده است؛ تفسیر آن به استاندارد یا واقعی‌بودن داده‌های ورودی وابسته است.';
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Gibbs free-energy change',
        titleFa: 'تغییر انرژی آزاد گیبس',
        summaryEn: 'ΔG = $gText kJ·mol⁻¹',
        summaryFa: 'ΔG = $gText kJ·mol⁻¹',
        steps: [
          AssistantStep(
            titleEn: 'Normalize units',
            titleFa: 'یکسان‌سازی یکاها',
            bodyEn: 'ΔH = $hText kJ/mol; ΔS = $sText kJ/(mol·K); T = $tText K.',
            bodyFa: 'ΔH = $hText kJ/mol؛ ΔS = $sText kJ/(mol·K)؛ T = $tText K.',
          ),
          AssistantStep(
            titleEn: 'Apply Gibbs equation',
            titleFa: 'اعمال رابطهٔ گیبس',
            bodyEn: 'Subtract temperature multiplied by entropy change from enthalpy change.',
            bodyFa: 'حاصل‌ضرب دما در تغییر آنتروپی را از تغییر آنتالپی کم کن.',
            formula: 'ΔG = ΔH − TΔS = $hText − ($tText × $sText) = $gText kJ/mol',
          ),
          AssistantStep(
            titleEn: 'Thermodynamic interpretation',
            titleFa: 'تفسیر ترمودینامیکی',
            bodyEn: interpretationEn,
            bodyFa: interpretationFa,
          ),
        ],
        notesEn: [
          'This calculation uses user-supplied ΔH and ΔS values. It does not retrieve standard reaction data or propagate measurement uncertainty.',
          'A negative ΔG describes thermodynamic favourability in the forward direction at the stated conditions; it does not specify reaction rate or mechanism. If standard-state inputs were supplied, the result is ΔG°, not the actual-state reaction Gibbs energy.',
        ],
        notesFa: [
          'این محاسبه از مقادیر ΔH و ΔS واردشده توسط کاربر استفاده می‌کند؛ دادهٔ استاندارد واکنش را بازیابی نمی‌کند و عدم‌قطعیت اندازه‌گیری را منتشر نمی‌کند.',
          'ΔG منفی مطلوب‌بودن ترمودینامیکی جهت رفت را در شرایط داده‌شده نشان می‌دهد، نه سرعت یا سازوکار واکنش را. اگر مقادیر استاندارد وارد شده باشند، نتیجه ΔG° است، نه انرژی گیبس واکنش در حالت واقعی.',
        ],
        sources: [
          const AssistantSource(
            labelEn: 'IUPAC Gold Book',
            labelFa: 'کتاب طلایی IUPAC',
            url: 'https://goldbook.iupac.org/',
          ),
        ],
      );
    } on ArgumentError {
      return _gibbsInputError();
    } on Exception {
      return _gibbsInputError();
    }
  }

  ChemistryAssistantReply _gibbsInputError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The thermodynamic input is invalid',
        titleFa: 'ورودی ترمودینامیکی نامعتبر است',
        summaryEn: 'Check that ΔH and ΔS are finite and temperature is at least 0 K. Use consistent per-mole units.',
        summaryFa: 'متناهی‌بودن ΔH و ΔS و حداقل ۰ K بودن دما را بررسی کن. از یکاهای سازگار بر حسب مول استفاده کن.',
      );

  ChemistryAssistantReply? _tryMolecularFormula(
    String question,
    String normalized,
  ) {
    if (!_containsAny(normalized, ['molecular formula', 'فرمول مولکولی'])) {
      return null;
    }
    final hasCalculationInputs =
        RegExp(r'\bempirical\s*[:=]|\bM\s*[:=]|molar\s+mass\s*[:=]|فرمول\s+تجربی\s*[:=]|جرم\s*مولی\s*[:=]', caseSensitive: false)
            .hasMatch(question);
    if (!hasCalculationInputs) return null;

    final numericQuestion = _normalizeNumerals(question);
    final empiricalMatch = RegExp(
      r'(?:empirical(?:\s+formula)?|فرمول\s+تجربی)\s*[:=]\s*([A-Z][A-Za-z0-9()[\]·.⋅]*)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final massMatch = RegExp(
      r'(?:\bM\b|molar\s+mass|جرم\s*مولی)\s*[:=]\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(kg/mol|g/mol|g·mol⁻¹)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    if (empiricalMatch == null || massMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide an empirical formula and molecular molar mass',
        titleFa: 'فرمول تجربی و جرم مولی مولکولی را وارد کن',
        summaryEn: 'Example: molecular formula empirical=CH2O M=180.16 g/mol. The molar mass must be experimentally known or supplied by a reliable source.',
        summaryFa: 'نمونه: فرمول مولکولی empirical=CH2O M=180.16 g/mol. جرم مولی باید اندازه‌گیری شده یا از منبع معتبر تأمین شده باشد.',
      );
    }

    final empiricalFormula = empiricalMatch.group(1)!;
    final rawMass = double.tryParse(massMatch.group(1)!);
    final massUnit = massMatch.group(2)!.toLowerCase().replaceAll(RegExp(r'\s+'), '');
    if (rawMass == null || !rawMass.isFinite || rawMass <= 0) {
      return _molecularFormulaInputError();
    }
    final massInGramsPerMol = massUnit == 'kg/mol' ? rawMass * 1000 : rawMass;
    try {
      final result = _compositionCalculator.molecularFormulaFromEmpirical(
        empiricalFormula: empiricalFormula,
        molecularMolarMassGPerMol: massInGramsPerMol,
      );
      final multiplier = result.multiplier;
      final empiricalMass = result.empiricalMolarMass.toStringAsPrecision(7);
      final ratio = result.massRatio.toStringAsPrecision(7);
      final suppliedMass = result.suppliedMolecularMolarMass.toStringAsPrecision(7);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Molecular formula: ${result.formula}',
        titleFa: 'فرمول مولکولی: ${result.formula}',
        summaryEn: 'The inferred molecular formula is ${result.formula} (factor ${result.multiplier}).',
        summaryFa: 'فرمول مولکولی استنباط‌شده ${result.formula} است (ضریب ${result.multiplier}).',
        steps: [
          AssistantStep(
            titleEn: 'Calculate empirical formula mass',
            titleFa: 'محاسبهٔ جرم فرمول تجربی',
            bodyEn: 'M($empiricalFormula) = $empiricalMass g·mol⁻¹.',
            bodyFa: 'M($empiricalFormula) = $empiricalMass g·mol⁻¹.',
          ),
          AssistantStep(
            titleEn: 'Find the integer multiplier',
            titleFa: 'یافتن ضریب صحیح',
            bodyEn: 'Divide the supplied molecular molar mass by the empirical formula mass.',
            bodyFa: 'جرم مولی مولکولیِ ورودی را بر جرم فرمول تجربی تقسیم کن.',
            formula: 'k = M(molecular) / M(empirical) = $suppliedMass / $empiricalMass ≈ $ratio',
          ),
          AssistantStep(
            titleEn: 'Multiply every empirical subscript',
            titleFa: 'ضرب همهٔ زیرنویس‌های فرمول تجربی',
            bodyEn: 'Multiply every atom count by $multiplier to obtain ${result.formula}.',
            bodyFa: 'تعداد اتم‌های هر عنصر را در $multiplier ضرب کن تا ${result.formula} به‌دست آید.',
            formula: 'Molecular formula = (${empiricalFormula}) × $multiplier = ${result.formula}',
          ),
        ],
        notesEn: [
          'The result is an inference based on the supplied molar mass, not an independent measurement. The integer factor is accepted only within 0.5% relative tolerance (with a 0.01 minimum absolute tolerance).',
          'The supplied molar mass and the empirical formula must refer to the same substance and chemical form.',
        ],
        notesFa: [
          'نتیجه بر پایهٔ جرم مولی واردشده استنباط شده و اندازه‌گیری مستقل محسوب نمی‌شود. ضریب صحیح فقط با تلورانس نسبی ۰٫۵٪ (و حداقل تلورانس مطلق ۰٫۰۱) پذیرفته می‌شود.',
          'جرم مولی واردشده و فرمول تجربی باید به یک ماده و یک شکل شیمیایی تعلق داشته باشند.',
        ],
        sources: [_ciaawSource],
      );
    } on ElementMassUnavailableException catch (error) {
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'A standard atomic weight is unavailable',
        titleFa: 'وزن اتمی استاندارد موجود نیست',
        summaryEn: 'No CIAAW standard atomic weight is bundled for ${error.symbol}; the calculation will not substitute a representative nuclide mass.',
        summaryFa: 'وزن اتمی استاندارد CIAAW برای ${error.symbol} در دادهٔ محلی موجود نیست؛ جرم نوکلید نماینده جایگزین آن نمی‌شود.',
        sources: [_ciaawSource],
      );
    } on ArgumentError {
      return _molecularFormulaInputError();
    } on Exception {
      return _molecularFormulaInputError();
    }
  }

  ChemistryAssistantReply _molecularFormulaInputError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'The molecular formula inputs are inconsistent',
        titleFa: 'ورودی‌های فرمول مولکولی با هم سازگار نیستند',
        summaryEn: 'Check the empirical formula and molar mass. The molecular molar mass must be a positive near-integer multiple of the empirical formula mass.',
        summaryFa: 'فرمول تجربی و جرم مولی را بررسی کن. جرم مولی مولکولی باید تقریباً مضرب صحیح و مثبت جرم فرمول تجربی باشد.',
      );

  ChemistryAssistantReply _empiricalFormulaInputReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide complete elemental mass percentages',
        titleFa: 'درصدهای جرمی کامل عناصر را وارد کن',
        summaryEn: 'Example: empirical formula C=40% H=6.7% O=53.3%. Enter each element once; the total must be approximately 100%.',
        summaryFa: 'نمونه: empirical formula C=40% H=6.7% O=53.3%. هر عنصر را یک‌بار وارد کن؛ مجموع درصدها باید تقریباً ۱۰۰٪ باشد.',
      );

  ChemistryAssistantReply _percentageCompositionInputReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide a neutral chemical formula',
        titleFa: 'یک فرمول شیمیایی خنثی وارد کن',
        summaryEn: 'Example: percent composition H2O. Charged species require a separate electron-mass convention.',
        summaryFa: 'نمونه: percent composition H2O. گونه‌های باردار به قرارداد جداگانهٔ جرم الکترون نیاز دارند.',
      );

  ChemistryAssistantReply? _tryPhotonEnergy(String question, String normalized) {
    if (!_containsAny(normalized, ['photon', 'طول موج', 'انرژی فوتون', 'فوتون'])) {
      return null;
    }
    final hasWavelengthIntent = _containsAny(normalized, [
      'wavelength', 'lambda', 'طول موج', 'λ',
    ]) || RegExp(r'\d\s*(?:nm|µm|um|angstrom|å|m)(?![A-Za-z])', caseSensitive: false)
        .hasMatch(_normalizeNumerals(question));
    if (!hasWavelengthIntent) return null;
    final numericQuestion = _normalizeNumerals(question);
    final match = RegExp(
      r'(?:wavelength|lambda|λ|طول\s*موج)\s*[:=]?\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(angstrom|Å|µm|um|nm|m)(?![A-Za-z])',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    if (match == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide a wavelength and unit',
        titleFa: 'طول موج و یکای آن را وارد کن',
        summaryEn: 'Example: photon wavelength=500 nm. Supported units: nm, µm, angstrom (Å), and m.',
        summaryFa: 'نمونه: photon wavelength=500 nm. یکاهای پشتیبانی‌شده: nm، µm، آنگستروم (Å) و m.',
      );
    }
    final rawWavelength = double.tryParse(match.group(1)!);
    final unit = match.group(2)!.toLowerCase();
    if (rawWavelength == null || !rawWavelength.isFinite || rawWavelength <= 0) {
      return _photonInputError();
    }
    final wavelengthMetres = switch (unit) {
      'nm' => rawWavelength * 1e-9,
      'µm' || 'um' => rawWavelength * 1e-6,
      'angstrom' || 'å' => rawWavelength * 1e-10,
      'm' => rawWavelength,
      _ => double.nan,
    };
    if (!wavelengthMetres.isFinite || wavelengthMetres <= 0) {
      return _photonInputError();
    }

    // Exact defining SI constants: c, h and elementary charge.
    const speedOfLight = 299792458.0;
    const planckConstant = 6.62607015e-34;
    const elementaryCharge = 1.602176634e-19;
    final frequency = speedOfLight / wavelengthMetres;
    final energyJoules = planckConstant * frequency;
    final energyElectronVolts = energyJoules / elementaryCharge;
    if (!frequency.isFinite || !energyJoules.isFinite ||
        !energyElectronVolts.isFinite || frequency <= 0 || energyJoules <= 0) {
      return _photonInputError();
    }
    final frequencyText = frequency.toStringAsPrecision(7);
    final energyText = energyJoules.toStringAsPrecision(7);
    final electronVoltText = energyElectronVolts.toStringAsPrecision(7);
    return ChemistryAssistantReply(
      kind: AssistantReplyKind.calculation,
      titleEn: 'Photon energy and frequency',
      titleFa: 'انرژی و بسامد فوتون',
      summaryEn: 'ν = $frequencyText Hz · E = $energyText J · $electronVoltText eV',
      summaryFa: 'ν = $frequencyText Hz · E = $energyText J · $electronVoltText eV',
      steps: [
        AssistantStep(
          titleEn: 'Convert wavelength to metres',
          titleFa: 'تبدیل طول موج به متر',
          bodyEn: 'λ = $rawWavelength $unit = ${wavelengthMetres.toStringAsPrecision(7)} m.',
          bodyFa: 'λ = $rawWavelength $unit = ${wavelengthMetres.toStringAsPrecision(7)} m.',
        ),
        AssistantStep(
          titleEn: 'Calculate frequency',
          titleFa: 'محاسبهٔ بسامد',
          bodyEn: 'Use the speed of light in vacuum.',
          bodyFa: 'از سرعت نور در خلأ استفاده می‌شود.',
          formula: 'ν = c / λ = $frequencyText Hz',
        ),
        AssistantStep(
          titleEn: 'Calculate photon energy',
          titleFa: 'محاسبهٔ انرژی فوتون',
          bodyEn: 'Energy is reported per photon; eV is an additional unit conversion.',
          bodyFa: 'انرژی برای هر فوتون گزارش شده است؛ eV یک تبدیل یکای دیگر است.',
          formula: 'E = hν = hc/λ = $energyText J = $electronVoltText eV',
        ),
      ],
      notesEn: ['This calculates photon energy from a supplied wavelength. It does not identify an atomic transition or claim that the wavelength is an observed spectral line.'],
      notesFa: ['این ابزار انرژی فوتون را از طول موج ورودی محاسبه می‌کند؛ گذار اتمی را شناسایی نمی‌کند و ادعا نمی‌کند که این طول موج یک خط طیفی مشاهده‌شده است.'],
      sources: [
        const AssistantSource(
          labelEn: 'NIST — Fundamental Physical Constants',
          labelFa: 'NIST — ثابت‌های بنیادی فیزیکی',
          url: 'https://physics.nist.gov/cuu/Constants/',
        ),
      ],
    );
  }

  ChemistryAssistantReply _photonInputError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The wavelength is invalid or outside the numeric range',
        titleFa: 'طول موج نامعتبر یا خارج از محدودهٔ عددی است',
        summaryEn: 'Enter a positive, finite wavelength in nm, µm, angstrom, or m.',
        summaryFa: 'طول موج مثبت و متناهی بر حسب nm، µm، آنگستروم یا m وارد کن.',
      );

  ChemistryAssistantReply? _tryUnitConversion(String question, String normalized) {
    final isConversionRequest = _containsAny(
      normalized,
      ['convert', 'conversion', 'تبدیل', 'واحد'],
    );
    if (!isConversionRequest) return null;

    final numericQuestion = _normalizeNumerals(question);
    final match = RegExp(
      r'([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(mL|ml|mg|kg|g|m3|m³|Pa|kPa|atm|bar|mmHg|K|°C|C|°F|F|mmol|mol|kJ|J|kcal|cal|L)\s*(?:to|->|به|تبدیل\s+به)\s*(mL|ml|mg|kg|g|m3|m³|Pa|kPa|atm|bar|mmHg|K|°C|C|°F|F|mmol|mol|kJ|J|kcal|cal|L)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    if (match == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Specify a value and two compatible units',
        titleFa: 'مقدار و دو یکای هم‌بعد را مشخص کن',
        summaryEn: 'Examples: convert 25 mL to L; convert 1 atm to kPa; convert 25 °C to K.',
        summaryFa: 'نمونه‌ها: تبدیل 25 mL به L؛ تبدیل 1 atm به kPa؛ تبدیل 25 °C به K.',
      );
    }

    final value = double.tryParse(match.group(1)!);
    final fromUnit = _findScientificUnit(match.group(2)!);
    final toUnit = _findScientificUnit(match.group(3)!);
    if (value == null || fromUnit == null || toUnit == null) {
      return _unitConversionError();
    }
    try {
      final converted = ScientificUnitConverter.convert(
        value: value,
        from: fromUnit,
        to: toUnit,
      );
      final formatted = converted.toStringAsPrecision(8);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Unit conversion',
        titleFa: 'تبدیل یکا',
        summaryEn: '$value ${fromUnit.symbol} = $formatted ${toUnit.symbol}',
        summaryFa: '$value ${fromUnit.symbol} = $formatted ${toUnit.symbol}',
        steps: [
          AssistantStep(
            titleEn: 'Dimension check',
            titleFa: 'بررسی بُعد',
            bodyEn: 'Both units belong to ${fromUnit.dimension.name}; conversion is performed through the dimension base unit.',
            bodyFa: 'هر دو یکا به بُعد ${_dimensionFa(fromUnit.dimension)} تعلق دارند؛ تبدیل از طریق یکای پایهٔ آن بُعد انجام می‌شود.',
          ),
          AssistantStep(
            titleEn: 'Converted result',
            titleFa: 'نتیجهٔ تبدیل',
            bodyEn: 'The converter applies the scale factor and, for temperature, the appropriate offset.',
            bodyFa: 'مبدل ضریب مقیاس و برای دما، جابه‌جایی مبدأ مناسب را اعمال می‌کند.',
            formula: '$value ${fromUnit.symbol} = $formatted ${toUnit.symbol}',
          ),
        ],
        notesEn: ['Temperature conversion is performed through kelvin; temperatures below absolute zero are rejected.'],
        notesFa: ['تبدیل دما از طریق کلوین انجام می‌شود؛ دمای پایین‌تر از صفر مطلق پذیرفته نمی‌شود.'],
      );
    } on ArgumentError {
      return _unitConversionError();
    } on Exception {
      return _unitConversionError();
    }
  }

  ChemistryAssistantReply? _trySolutionPreparation(String question, String normalized) {
    if (!_containsAny(normalized, [
      'prepare solution', 'solution preparation', 'تهیه محلول', 'تهیهٔ محلول',
    ])) {
      return null;
    }
    final numericQuestion = _normalizeNumerals(question);
    final concentrationMatch = RegExp(
      r'\bC\s*=\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(mmol/L|mol/L|mM|M)?',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    final volumeMatch = RegExp(
      r'\bV\s*=\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(mL|ml|L|cm3|cm³)?',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    var formulaText = numericQuestion
        .replaceAll(RegExp(r'\bC\s*=\s*[+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?\s*(?:mmol/L|mol/L|mM|M)?', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\bV\s*=\s*[+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?\s*(?:mL|L|cm3|cm³)?', caseSensitive: false), ' ');
    final formula = _extractFormula(formulaText);
    if (formula == null || concentrationMatch == null || volumeMatch == null) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide a formula, target molarity, and final volume',
        titleFa: 'فرمول، مولاریتهٔ هدف و حجم نهایی را وارد کن',
        summaryEn: 'Example: prepare solution H2SO4 C=0.5 M V=250 mL.',
        summaryFa: 'نمونه: prepare solution H2SO4 C=0.5 M V=250 mL.',
      );
    }
    final rawConcentration = double.tryParse(concentrationMatch.group(1)!);
    final rawVolume = double.tryParse(volumeMatch.group(1)!);
    if (rawConcentration == null || rawVolume == null ||
        !rawConcentration.isFinite || !rawVolume.isFinite ||
        rawConcentration <= 0 || rawVolume <= 0) {
      return _solutionPreparationError();
    }
    final concentrationUnit = concentrationMatch.group(2)?.toLowerCase();
    final concentration = concentrationUnit == 'mm' || concentrationUnit == 'mmol/l'
        ? rawConcentration / 1000
        : rawConcentration;
    final volumeUnit = volumeMatch.group(2)?.toLowerCase();
    final volumeLitres = volumeUnit == 'ml' || volumeUnit == 'cm3' || volumeUnit == 'cm³'
        ? rawVolume / 1000
        : rawVolume;
    try {
      final molarMass = _molarMassCalculator.calculate(formula).molarMass.toDouble();
      final moles = SolutionCalculator.amountFromMolarity(
        molarity: concentration,
        volumeLitres: volumeLitres,
      );
      final massGrams = SolutionCalculator.massForSolution(
        molarity: concentration,
        volumeLitres: volumeLitres,
        molarMassGramsPerMol: molarMass,
      );
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Solution preparation calculation',
        titleFa: 'محاسبهٔ تهیهٔ محلول',
        summaryEn: 'Theoretical solute mass: ${massGrams.toStringAsPrecision(7)} g of $formula for a final solution volume of ${rawVolume.toStringAsPrecision(7)} ${volumeMatch.group(2) ?? 'L'}.',
        summaryFa: 'جرم نظری مادهٔ حل‌شونده: ${massGrams.toStringAsPrecision(7)} g از $formula برای حجم نهایی محلول ${rawVolume.toStringAsPrecision(7)} ${volumeMatch.group(2) ?? 'L'}.',
        steps: [
          AssistantStep(
            titleEn: 'Convert target concentration and volume',
            titleFa: 'تبدیل غلظت و حجم هدف',
            bodyEn: 'C = $concentration mol·L⁻¹; V = $volumeLitres L.',
            bodyFa: 'C = $concentration mol·L⁻¹؛ V = $volumeLitres L.',
          ),
          AssistantStep(
            titleEn: 'Calculate amount of substance',
            titleFa: 'محاسبهٔ مقدار ماده',
            bodyEn: 'n = C × V = ${moles.toStringAsPrecision(7)} mol.',
            bodyFa: 'n = C × V = ${moles.toStringAsPrecision(7)} mol.',
            formula: 'n = C × V',
          ),
          AssistantStep(
            titleEn: 'Calculate required solute mass',
            titleFa: 'محاسبهٔ جرم مادهٔ حل‌شونده',
            bodyEn: 'M($formula) = ${molarMass.toStringAsPrecision(7)} g·mol⁻¹; m = ${massGrams.toStringAsPrecision(7)} g.',
            bodyFa: 'M($formula) = ${molarMass.toStringAsPrecision(7)} g·mol⁻¹؛ m = ${massGrams.toStringAsPrecision(7)} g.',
            formula: 'm = C × V × M',
          ),
        ],
        notesEn: [
          'This is a theoretical solute mass for the stated target concentration and final volume; it does not prescribe whether the substance should be weighed, measured, or diluted from a stock solution.',
          if (concentrationMatch.group(2) == null || volumeMatch.group(2) == null) 'An omitted concentration unit is assumed to be mol/L and an omitted volume unit is assumed to be L.',
          'Follow an approved laboratory procedure and the substance-specific safety documentation.',
        ],
        notesFa: [
          'این مقدار، جرم نظری ماده برای غلظت و حجم نهایی اعلام‌شده است؛ روش وزن‌کردن، اندازه‌گیری یا رقیق‌سازی از محلول مادر را تعیین نمی‌کند.',
          if (concentrationMatch.group(2) == null || volumeMatch.group(2) == null) 'در صورت حذف یکا، برای غلظت mol/L و برای حجم L فرض می‌شود.',
          'از روش آزمایشگاهی تأییدشده و مستندات ایمنی ویژهٔ همان ماده پیروی کن.',
        ],
        sources: [_ciaawSource],
      );
    } on ElementMassUnavailableException catch (error) {
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'A specific isotope mass is required',
        titleFa: 'جرم ایزوتوپ مشخص لازم است',
        summaryEn: 'No standard atomic weight is available for ${error.symbol}; an isotope-specific mass is required for this calculation.',
        summaryFa: 'وزن اتمی استاندارد برای ${error.symbol} موجود نیست؛ برای این محاسبه جرم ایزوتوپ مشخص لازم است.',
        sources: [_ciaawSource],
      );
    } on ArgumentError {
      return _solutionPreparationError();
    } on Exception {
      return _solutionPreparationError();
    }
  }

  ChemistryAssistantReply _solutionPreparationError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The solution preparation input is invalid',
        titleFa: 'ورودی تهیهٔ محلول نامعتبر است',
        summaryEn: 'Check formula validity, positive target molarity, positive final volume, and available standard atomic weights.',
        summaryFa: 'درستی فرمول، مثبت‌بودن مولاریته و حجم نهایی و موجودبودن وزن اتمی استاندارد را بررسی کن.',
      );

  ChemistryAssistantReply? _tryDilution(String question, String normalized) {
    if (!_containsAny(normalized, ['dilution', 'dilute', 'رقیق سازی', 'رقیق‌سازی', 'رقیق کردن'])) {
      return null;
    }
    if (!RegExp(r'\b(?:C1|V1|C2|V2)\s*=', caseSensitive: false).hasMatch(question)) {
      return null;
    }
    final numericQuestion = _normalizeNumerals(question);
    final matches = RegExp(
      r'\b(C1|V1|C2|V2)\s*=\s*(\?|[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)(?:\s*(mL|ml|L|M|mM|mol/L))?',
      caseSensitive: false,
    ).allMatches(numericQuestion).toList(growable: false);
    if (matches.length != 4) return _dilutionSyntaxReply();

    final values = <String, double>{};
    final units = <String, String>{};
    String? target;
    for (final match in matches) {
      final key = match.group(1)!.toUpperCase();
      if (values.containsKey(key) || key == target) return _dilutionSyntaxReply();
      if (match.group(2) == '?') {
        if (target != null) return _dilutionSyntaxReply();
        target = key;
      } else {
        final value = double.tryParse(match.group(2)!);
        if (value == null || !value.isFinite || value <= 0) return _dilutionSyntaxReply();
        values[key] = value;
        units[key] = (match.group(3) ?? '').toLowerCase();
      }
    }
    if (target != 'C2' || values.length != 3) return _dilutionSyntaxReply();

    final stockConcentration = _concentrationToMolar(values['C1']!, units['C1']!);
    final stockVolume = _volumeToLitres(values['V1']!, units['V1']!);
    final finalVolume = _volumeToLitres(values['V2']!, units['V2']!);
    if (stockConcentration == null || stockVolume == null || finalVolume == null) {
      return _dilutionSyntaxReply();
    }

    try {
      final result = SolutionCalculator.dilute(
        stockMolarity: stockConcentration,
        stockVolumeLitres: stockVolume,
        finalVolumeLitres: finalVolume,
      );
      final finalConcentration = result.finalMolarity.toStringAsPrecision(7);
      final solventDifference = result.volumeDifferenceToFinalMarkLitres * 1000;
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Dilution calculation',
        titleFa: 'محاسبهٔ رقیق‌سازی',
        summaryEn: 'C₂ = $finalConcentration mol·L⁻¹',
        summaryFa: 'C₂ = $finalConcentration mol·L⁻¹',
        steps: [
          AssistantStep(
            titleEn: 'Dilution relation',
            titleFa: 'رابطهٔ رقیق‌سازی',
            bodyEn: 'The amount of solute is conserved during ideal dilution.',
            bodyFa: 'در رقیق‌سازی ایده‌آل، مقدار مادهٔ حل‌شونده ثابت می‌ماند.',
            formula: 'C₁V₁ = C₂V₂',
          ),
          AssistantStep(
            titleEn: 'Substitute the inputs',
            titleFa: 'جای‌گذاری داده‌ها',
            bodyEn: 'C₁ = $stockConcentration M; V₁ = $stockVolume L; V₂ = $finalVolume L.',
            bodyFa: 'C₁ = $stockConcentration M؛ V₁ = $stockVolume L؛ V₂ = $finalVolume L.',
            formula: 'C₂ = (C₁ × V₁) / V₂',
          ),
          AssistantStep(
            titleEn: 'Final concentration',
            titleFa: 'غلظت نهایی',
            bodyEn: 'C₂ = $finalConcentration mol·L⁻¹.',
            bodyFa: 'C₂ = $finalConcentration mol·L⁻¹.',
            formula: 'C₂ = $finalConcentration M',
          ),
        ],
        notesEn: ['Nominal volume difference to the final mark: ${solventDifference.toStringAsPrecision(6)} mL. This is not necessarily the exact solvent volume to add because mixing volumes may not be additive.'],
        notesFa: ['اختلاف اسمی تا خط حجم نهایی: ${solventDifference.toStringAsPrecision(6)} mL. این مقدار لزوماً حجم دقیق حلالی نیست که باید افزوده شود، زیرا حجم‌های اختلاط همیشه جمع‌پذیر نیستند.'],
      );
    } on ArgumentError {
      return _dilutionSyntaxReply();
    } on Exception {
      return _dilutionSyntaxReply();
    }
  }

  ChemistryAssistantReply? _tryStoichiometry(String question, String normalized) {
    if (!_containsAny(normalized, ['stoich', 'limiting reagent', 'limiting reactant', 'استوکیومتری', 'واکنش دهنده محدودکننده', 'واکنش‌دهندهٔ محدودکننده'])) {
      return null;
    }
    final numericQuestion = _normalizeNumerals(question);
    final segments = numericQuestion.split(';');
    final equation = segments.first.replaceFirst(
      RegExp(r'^(?:stoichiometry|stoich|limiting\s+reagent|limiting\s+reactant|استوکیومتری|واکنش\s*دهنده\s*محدودکننده)\s*[:：]?\s*', caseSensitive: false),
      '',
    ).trim();
    if (!_hasReactionArrow(equation)) {
      return null;
    }
    if (segments.length < 2) {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Provide a reaction and the mass of every reactant',
        titleFa: 'واکنش و جرم همهٔ واکنش‌دهنده‌ها را وارد کن',
        summaryEn: 'Example: stoich H2 + O2 -> H2O; H2=4 g; O2=32 g. Separate the equation and each reactant mass with semicolons.',
        summaryFa: 'نمونه: stoich H2 + O2 -> H2O; H2=4 g; O2=32 g. معادله و جرم هر واکنش‌دهنده را با نقطه‌ویرگول جدا کن.',
      );
    }

    final masses = <String, double>{};
    for (final segment in segments.skip(1)) {
      final match = RegExp(
        r'^\s*([A-Z][A-Za-z0-9()[\]·.⋅]*)\s*=\s*([+]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)\s*(g|kg|mg)?\s*$',
      ).firstMatch(segment);
      if (match == null) return _stoichiometrySyntaxReply();
      final formula = match.group(1)!;
      final value = double.tryParse(match.group(2)!);
      final unit = (match.group(3) ?? 'g').toLowerCase();
      if (value == null || !value.isFinite || value <= 0 || masses.containsKey(formula)) {
        return _stoichiometrySyntaxReply();
      }
      masses[formula] = switch (unit) {
        'kg' => value * 1000,
        'mg' => value / 1000,
        _ => value,
      };
    }
    if (masses.isEmpty) return _stoichiometrySyntaxReply();

    try {
      final balanced = _equationBalancer.balance(equation);
      final result = StoichiometryCalculator(_molarMassCalculator).calculate(
        balancedReaction: balanced,
        reactantMassesGrams: masses,
      );
      final yields = result.theoreticalProducts.map((product) {
        final mass = product.massGrams.toStringAsPrecision(7);
        final amount = product.amountMol.toStringAsPrecision(7);
        return AssistantStep(
          titleEn: 'Theoretical ${product.formula} yield',
          titleFa: 'بازده نظری ${product.formula}',
          bodyEn: '$amount mol · $mass g',
          bodyFa: '$amount mol · $mass g',
          formula: '${product.formula}: $amount mol = $mass g',
        );
      }).toList(growable: false);
      final reactantSteps = result.reactantMoles.entries.map((entry) {
        final isLimiting = entry.key == result.limitingReactant;
        return AssistantStep(
          titleEn: '${entry.key}${isLimiting ? ' — limiting reagent' : ''}',
          titleFa: '${entry.key}${isLimiting ? ' — واکنش‌دهندهٔ محدودکننده' : ''}',
          bodyEn: 'Available amount: ${entry.value.toStringAsPrecision(7)} mol${isLimiting ? ' (smallest stoichiometric extent)' : ''}.',
          bodyFa: 'مقدار موجود: ${entry.value.toStringAsPrecision(7)} mol${isLimiting ? ' (کمترین پیشرفت استوکیومتری)' : ''}.',
        );
      }).toList(growable: false);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Limiting reagent and theoretical yield',
        titleFa: 'واکنش‌دهندهٔ محدودکننده و بازده نظری',
        summaryEn: 'Balanced equation: ${balanced.balancedEquation}. Limiting reagent: ${result.limitingReactant}.',
        summaryFa: 'معادلهٔ موازنه‌شده: ${balanced.balancedEquation}. واکنش‌دهندهٔ محدودکننده: ${result.limitingReactant}.',
        steps: [
          AssistantStep(
            titleEn: 'Reaction',
            titleFa: 'واکنش',
            bodyEn: 'The reaction was balanced before comparing reactant amounts.',
            bodyFa: 'پیش از مقایسهٔ مقدار واکنش‌دهنده‌ها، معادله موازنه شده است.',
            formula: balanced.balancedEquation,
          ),
          ...reactantSteps,
          ...yields,
        ],
        notesEn: ['Product yields are theoretical, not experimental. Purity, side reactions, incomplete conversion, and isolation losses are not included.'],
        notesFa: ['بازده فرآورده‌ها نظری است، نه تجربی. خلوص، واکنش‌های جانبی، تبدیل ناقص و اتلاف هنگام جداسازی لحاظ نشده‌اند.'],
        sources: [_ciaawSource],
      );
    } on ArgumentError {
      return _stoichiometrySyntaxReply();
    } on Exception {
      return _stoichiometrySyntaxReply();
    }
  }

  ScientificUnit? _findScientificUnit(String token) {
    final normalized = token.toLowerCase().replaceAll('³', '3');
    for (final unit in ScientificUnitConverter.units) {
      if (unit.id.toLowerCase().replaceAll('³', '3') == normalized ||
          unit.symbol.toLowerCase().replaceAll('³', '3') == normalized) {
        return unit;
      }
    }
    return null;
  }

  String _dimensionFa(UnitDimension dimension) => switch (dimension) {
        UnitDimension.mass => 'جرم',
        UnitDimension.volume => 'حجم',
        UnitDimension.pressure => 'فشار',
        UnitDimension.temperature => 'دما',
        UnitDimension.amount => 'مقدار ماده',
        UnitDimension.energy => 'انرژی',
      };

  double? _concentrationToMolar(double value, String unit) {
    if (unit == 'mm' || unit == 'mmol/l') return value / 1000;
    if (unit.isEmpty || unit == 'm' || unit == 'mol/l') return value;
    return null;
  }

  double? _volumeToLitres(double value, String unit) {
    if (unit == 'ml') return value / 1000;
    if (unit.isEmpty || unit == 'l') return value;
    return null;
  }

  ChemistryAssistantReply _unitConversionError() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The requested unit conversion is invalid',
        titleFa: 'تبدیل یکای درخواستی نامعتبر است',
        summaryEn: 'Make sure both units have the same physical dimension and that the value is physically valid.',
        summaryFa: 'مطمئن شو هر دو یکا بُعد فیزیکی یکسان دارند و مقدار ورودی از نظر فیزیکی معتبر است.',
      );

  ChemistryAssistantReply _dilutionSyntaxReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Check the dilution input',
        titleFa: 'ورودی رقیق‌سازی را بررسی کن',
        summaryEn: 'Use C1 in M, V1 and V2 in L or mL, and ask for C2. Example: dilution C1=2 M V1=25 mL V2=250 mL C2=?',
        summaryFa: 'C1 را بر حسب M، حجم‌های V1 و V2 را بر حسب L یا mL وارد کن و C2 را مجهول بگذار. نمونه: dilution C1=2 M V1=25 mL V2=250 mL C2=?',
      );

  ChemistryAssistantReply _stoichiometrySyntaxReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Check the reaction and reactant masses',
        titleFa: 'واکنش و جرم واکنش‌دهنده‌ها را بررسی کن',
        summaryEn: 'Use a balanced-able reaction and provide one positive mass for every reactant. Example: stoich H2 + O2 -> H2O; H2=4 g; O2=32 g.',
        summaryFa: 'یک واکنش قابل موازنه و برای هر واکنش‌دهنده یک جرم مثبت وارد کن. نمونه: stoich H2 + O2 -> H2O; H2=4 g; O2=32 g.',
      );

  ChemistryAssistantReply? _tryIdealGas(String question, String normalized) {
    final numericQuestion = _normalizeNumerals(question);
    final looksLikeGasRequest =
        _containsAny(normalized, ['gas', 'گاز']) &&
            RegExp(r'\b[PVnT]\s*=', caseSensitive: true).hasMatch(question);
    if (!looksLikeGasRequest) return null;

    final assignments = RegExp(
      r'\b([PVnT])\s*=\s*(\?|[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)(?:\s*(kPa|Pa|atm|bar|L|mL|ml|m3|m\^3|K|C|°C|mol|mmol))?',
      caseSensitive: true,
    ).allMatches(numericQuestion).toList(growable: false);
    if (assignments.length != 4) return _gasSyntaxReply();

    final values = <String, double>{};
    final units = <String, String>{};
    String? targetKey;
    for (final match in assignments) {
      final key = match.group(1)!;
      if (values.containsKey(key) || (key == targetKey)) return _gasSyntaxReply();
      final rawValue = match.group(2)!;
      if (rawValue == '?') {
        if (targetKey != null) return _gasSyntaxReply();
        targetKey = key;
      } else {
        final number = double.tryParse(rawValue);
        final unit = match.group(3) ?? '';
        if (number == null || !number.isFinite) return _gasSyntaxReply();
        final canonical = _convertGasUnit(key, number, unit);
        if (!canonical.isFinite || canonical <= 0) return _gasSyntaxReply();
        values[key] = number;
        units[key] = unit;
      }
    }
    if (targetKey == null || values.length != 3) return _gasSyntaxReply();

    try {
      final known = <GasVariable, double>{};
      for (final entry in values.entries) {
        known[_gasVariable(entry.key)] = _convertGasUnit(
          entry.key,
          entry.value,
          units[entry.key] ?? '',
        );
      }
      final target = _gasVariable(targetKey);
      final result = IdealGasCalculator.solve(known: known, target: target);
      final unit = switch (target) {
        GasVariable.pressure => 'kPa',
        GasVariable.volume => 'L',
        GasVariable.amount => 'mol',
        GasVariable.temperature => 'K',
      };
      final rounded = result.toStringAsPrecision(7);
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Ideal gas law result',
        titleFa: 'نتیجهٔ قانون گاز ایده‌آل',
        summaryEn: '${target.name.toUpperCase()} = $rounded $unit',
        summaryFa: '${target.name.toUpperCase()} = $rounded $unit',
        steps: [
          AssistantStep(
            titleEn: 'Model',
            titleFa: 'مدل',
            bodyEn: 'Substitute the three known values into the ideal gas equation and solve for the unknown.',
            bodyFa: 'سه مقدار معلوم را در معادلهٔ گاز ایده‌آل قرار بده و مجهول را حل کن.',
            formula: 'PV = nRT',
          ),
          AssistantStep(
            titleEn: 'Unit convention',
            titleFa: 'قرارداد یکاها',
            bodyEn: 'P in kPa, V in L, n in mol, T in K; R = ${IdealGasCalculator.gasConstant} kPa·L·mol⁻¹·K⁻¹.',
            bodyFa: 'P بر حسب kPa، V بر حسب L، n بر حسب mol و T بر حسب K؛ مقدار R برابر ${IdealGasCalculator.gasConstant} است.',
          ),
        ],
        notesEn: ['The ideal-gas model may be inaccurate at high pressure or near condensation.'],
        notesFa: ['مدل گاز ایده‌آل ممکن است در فشار بالا یا نزدیک میعان دقت کافی نداشته باشد.'],
      );
    } on ArgumentError {
      return _gasSyntaxReply();
    } on Exception {
      return _gasSyntaxReply();
    }
  }

  ChemistryAssistantReply? _tryIonElectronCount(String question) {
    final normalizedIon = _normalizeNumerals(question)
        .replaceAll('¹', '1')
        .replaceAll('²', '2')
        .replaceAll('³', '3')
        .replaceAll('⁺', '+')
        .replaceAll('⁻', '-');
    final matches = RegExp(r'([A-Z][a-z]?)(?:\^?([1-3])?([+-]))')
        .allMatches(normalizedIon)
        .toList(growable: false);
    if (matches.isEmpty) return null;

    final match = matches.last;
    final symbol = match.group(1)!;
    final element = _elementBySymbol[symbol];
    if (element == null) return null;
    final magnitude = int.tryParse(match.group(2) ?? '') ?? 1;
    final sign = match.group(3) == '+' ? 1 : -1;
    final charge = magnitude * sign;
    try {
      final result = IonElectronResult.calculate(element, charge);
      final chargeText = '${symbol}${magnitude == 1 ? '' : magnitude}${sign > 0 ? '+' : '-'}';
      return ChemistryAssistantReply(
        kind: AssistantReplyKind.calculation,
        titleEn: 'Electron count for $chargeText',
        titleFa: 'تعداد الکترون‌های $chargeText',
        summaryEn: '$chargeText has ${result.electronCount} electron(s).',
        summaryFa: 'گونهٔ $chargeText دارای ${result.electronCount} الکترون است.',
        steps: [
          AssistantStep(
            titleEn: 'Atomic number',
            titleFa: 'عدد اتمی',
            bodyEn: 'Z = ${element.atomicNumber}',
            bodyFa: 'Z = ${element.atomicNumber}',
          ),
          AssistantStep(
            titleEn: 'Apply the charge',
            titleFa: 'اعمال بار الکتریکی',
            bodyEn: 'A positive charge means electrons were removed; a negative charge means electrons were added.',
            bodyFa: 'بار مثبت یعنی الکترون از دست رفته و بار منفی یعنی الکترون اضافه شده است.',
            formula: 'Nₑ = Z − q = ${element.atomicNumber} − ($charge) = ${result.electronCount}',
          ),
        ],
        notesEn: ['This is an electron-count calculation only. It does not establish that the ion is stable or common in ordinary conditions.'],
        notesFa: ['این فقط محاسبهٔ تعداد الکترون است و پایداری یا رایج‌بودن یون را در شرایط معمول اثبات نمی‌کند.'],
        sources: [_iupacSource],
      );
    } on Exception {
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Unsupported ionic charge',
        titleFa: 'بار یونی پشتیبانی‌نشده',
        summaryEn: 'The current quick ion tool supports charges from −3 to +3. Check the symbol and charge notation.',
        summaryFa: 'ابزار سریع یون در حال حاضر بارهای −۳ تا +۳ را پشتیبانی می‌کند. نماد و شیوهٔ نوشتن بار را بررسی کن.',
      );
    }
  }

  ChemistryAssistantReply? _tryElementLookup(String question) {
    final query = _normalize(question);
    var candidate = _normalizeNumerals(question.trim());
    candidate = candidate.replaceFirst(
      RegExp(r'^(?:what is|tell me about|element|about|عنصر|درباره(?:ی|ٔ)?|معرفی)\s*[:：]?\s*', caseSensitive: false),
      '',
    ).trim();
    final atomicNumberMatch = RegExp(r'^(?:z\s*[:=]\s*)?(\d{1,3})$').firstMatch(candidate);
    ChemicalElement? element;
    if (atomicNumberMatch != null) {
      final number = int.tryParse(atomicNumberMatch.group(1)!);
      if (number != null && number >= 1 && number <= 118) {
        for (final item in _elements) {
          if (item.atomicNumber == number) {
            element = item;
            break;
          }
        }
      }
    }
    if (element == null) {
      for (final item in _elements) {
        if (item.symbol == candidate ||
            _normalize(item.name) == _normalize(candidate) ||
            _normalize(item.nameFa) == _normalize(candidate)) {
          element = item;
          break;
        }
      }
    }
    if (element == null && query.length <= 2) {
      for (final item in _elements) {
        if (item.symbol.toLowerCase() == query) {
          element = item;
          break;
        }
      }
    }
    if (element == null) return null;

    final categoryEn = element.category;
    final categoryFa = _categoryInPersian(element.category);
    final weight = element.hasStandardAtomicWeight
        ? '${element.atomicWeightLabel} (standard atomic weight)'
        : '${element.atomicWeightLabel} (representative nuclide mass number; not a standard atomic weight)';
    final weightFa = element.hasStandardAtomicWeight
        ? '${element.atomicWeightLabel} (وزن اتمی استاندارد)'
        : '${element.atomicWeightLabel} (عدد جرمی نوکلید نماینده؛ نه وزن اتمی استاندارد)';

    return ChemistryAssistantReply(
      kind: AssistantReplyKind.element,
      titleEn: '${element.name} (${element.symbol})',
      titleFa: '${element.nameFa} (${element.symbol})',
      summaryEn: 'Atomic number ${element.atomicNumber} · Period ${element.period} · ${element.group == null ? 'f-block series; group not assigned in this dataset' : 'Group ${element.group}'} · ${element.block}-block.',
      summaryFa: 'عدد اتمی ${element.atomicNumber} · دورهٔ ${element.period} · ${element.group == null ? 'سری بلوک f؛ گروه در این مجموعه تعیین نشده' : 'گروه ${element.group}'} · بلوک ${element.block}.',
      steps: [
        AssistantStep(
          titleEn: 'Identity',
          titleFa: 'مشخصات پایه',
          bodyEn: 'Symbol: ${element.symbol}; atomic number Z = ${element.atomicNumber}; category: $categoryEn.',
          bodyFa: 'نماد: ${element.symbol}؛ عدد اتمی Z = ${element.atomicNumber}؛ دسته: $categoryFa.',
        ),
        AssistantStep(
          titleEn: 'Atomic-weight information',
          titleFa: 'اطلاعات جرم اتمی',
          bodyEn: weight,
          bodyFa: weightFa,
        ),
      ],
      notesEn: ['The bundled profile contains verified identity and periodic-position fields. Missing physical, isotopic, or chemical properties are not inferred here.'],
      notesFa: ['پروفایل محلی شامل داده‌های هویتی و جایگاه تناوبیِ موجود است. خواص فیزیکی، ایزوتوپی یا شیمیاییِ ناموجود در این پاسخ حدس زده نمی‌شوند.'],
      sources: [
        _iupacSource,
        if (element.massSourceUrl != null)
          AssistantSource(
            labelEn: element.massSource ?? 'Atomic-weight source',
            labelFa: element.massSource ?? 'منبع وزن اتمی',
            url: element.massSourceUrl!,
          ),
      ],
    );
  }

  ChemistryAssistantReply _helpReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.explanation,
        titleEn: 'CHEMVERSE Chemistry Assistant',
        titleFa: 'دستیار شیمی CHEMVERSE',
        summaryEn: 'I work offline with deterministic chemistry tools and a reviewed bilingual knowledge base. Try one of these request formats:',
        summaryFa: 'من به‌صورت آفلاین با ابزارهای محاسباتی قطعی و واژه‌نامهٔ دوزبانهٔ بازبینی‌شده کار می‌کنم. یکی از قالب‌های زیر را امتحان کن:',
        steps: [
          AssistantStep(
            titleEn: 'Molar mass',
            titleFa: 'جرم مولی',
            bodyEn: 'molar mass H2SO4',
            bodyFa: 'جرم مولی H2SO4',
          ),
          AssistantStep(
            titleEn: 'Balance an equation',
            titleFa: 'موازنهٔ معادله',
            bodyEn: 'balance H2 + O2 -> H2O',
            bodyFa: 'موازنه H2 + O2 -> H2O',
          ),
          AssistantStep(
            titleEn: 'Calculate pH',
            titleFa: 'محاسبهٔ pH',
            bodyEn: 'pH strong acid C=0.01 or pH weak acid C=0.1 Ka=1.8e-5',
            bodyFa: 'pH strong acid C=0.01 یا pH weak acid C=0.1 Ka=1.8e-5',
          ),
          AssistantStep(
            titleEn: 'Ideal gas law',
            titleFa: 'قانون گاز ایده‌آل',
            bodyEn: 'gas P=101.325 kPa V=22.4 L n=1 mol T=? K',
            bodyFa: 'gas P=101.325 kPa V=22.4 L n=1 mol T=? K',
          ),
          AssistantStep(
            titleEn: 'Ion electron count',
            titleFa: 'تعداد الکترون یون',
            bodyEn: 'electron count Fe3+',
            bodyFa: 'تعداد الکترون Fe3+',
          ),
          AssistantStep(
            titleEn: 'Buffer pH',
            titleFa: 'pH بافر',
            bodyEn: 'buffer pKa=4.76 base=0.1 acid=0.1',
            bodyFa: 'buffer pKa=4.76 base=0.1 acid=0.1',
          ),
          AssistantStep(
            titleEn: 'Molar concentration',
            titleFa: 'غلظت مولی',
            bodyEn: 'molarity n=0.5 mol V=250 mL',
            bodyFa: 'molarity n=0.5 mol V=250 mL',
          ),
          AssistantStep(
            titleEn: 'Prepare a solution',
            titleFa: 'تهیهٔ محلول',
            bodyEn: 'prepare solution H2SO4 C=0.5 M V=250 mL',
            bodyFa: 'prepare solution H2SO4 C=0.5 M V=250 mL',
          ),
          AssistantStep(
            titleEn: 'Photon energy',
            titleFa: 'انرژی فوتون',
            bodyEn: 'photon wavelength=500 nm',
            bodyFa: 'photon wavelength=500 nm',
          ),
          AssistantStep(
            titleEn: 'Moles and particles',
            titleFa: 'مول و تعداد ذرات',
            bodyEn: 'moles H2O mass=36 g; particles n=0.5 mol',
            bodyFa: 'moles H2O mass=36 g؛ particles n=0.5 mol',
          ),
          AssistantStep(
            titleEn: 'Dilution',
            titleFa: 'رقیق‌سازی',
            bodyEn: 'dilution C1=2 M V1=25 mL V2=250 mL C2=?',
            bodyFa: 'dilution C1=2 M V1=25 mL V2=250 mL C2=?',
          ),
          AssistantStep(
            titleEn: 'Unit conversion',
            titleFa: 'تبدیل یکا',
            bodyEn: 'convert 25 mL to L',
            bodyFa: 'convert 25 mL to L',
          ),
          AssistantStep(
            titleEn: 'Limiting reagent',
            titleFa: 'واکنش‌دهندهٔ محدودکننده',
            bodyEn: 'stoich H2 + O2 -> H2O; H2=4 g; O2=32 g',
            bodyFa: 'stoich H2 + O2 -> H2O; H2=4 g; O2=32 g',
          ),
          AssistantStep(
            titleEn: 'Empirical formula from mass percentages',
            titleFa: 'فرمول تجربی از درصدهای جرمی',
            bodyEn: 'empirical formula C=40% H=6.7% O=53.3%',
            bodyFa: 'فرمول تجربی C=40% H=6.7% O=53.3%',
          ),
          AssistantStep(
            titleEn: 'Percentage composition',
            titleFa: 'درصد ترکیب جرمی',
            bodyEn: 'percent composition H2O',
            bodyFa: 'درصد ترکیب H2O',
          ),
          AssistantStep(
            titleEn: 'Gibbs free energy',
            titleFa: 'انرژی آزاد گیبس',
            bodyEn: 'gibbs free energy ΔH=-92.2 kJ/mol ΔS=-198 J/mol/K T=298.15 K',
            bodyFa: 'انرژی آزاد گیبس ΔH=-92.2 kJ/mol ΔS=-198 J/mol/K T=298.15 K',
          ),
          AssistantStep(
            titleEn: 'Calorimetry',
            titleFa: 'گرماسنجی',
            bodyEn: 'calorimetry m=100 g c=4.184 J/g/K deltaT=10 K',
            bodyFa: 'گرماسنجی m=100 g c=4.184 J/g/K deltaT=10 K',
          ),
          AssistantStep(
            titleEn: 'Beer-Lambert law',
            titleFa: 'قانون بیر–لامبرت',
            bodyEn: 'beer-lambert A=0.5 epsilon=1000 L/mol/cm path=1 cm concentration=?',
            bodyFa: 'قانون بیر–لامبرت A=0.5 epsilon=1000 L/mol/cm path=1 cm concentration=?',
          ),
          AssistantStep(
            titleEn: 'Molecular formula from empirical formula',
            titleFa: 'فرمول مولکولی از فرمول تجربی',
            bodyEn: 'molecular formula empirical=CH2O M=180.16 g/mol',
            bodyFa: 'فرمول مولکولی empirical=CH2O M=180.16 g/mol',
          ),
          AssistantStep(
            titleEn: 'Find an element or concept',
            titleFa: 'جست‌وجوی عنصر یا مفهوم',
            bodyEn: 'iron, آهن, electronegativity, stoichiometry, redox, equilibrium',
            bodyFa: 'آهن، electronegativity، استوکیومتری، ردوکس، تعادل',
          ),
        ],
      );

  ChemistryAssistantReply _unsupportedReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.unsupported,
        titleEn: 'I do not have a verified answer for that yet',
        titleFa: 'هنوز پاسخ تأییدشده‌ای برای این پرسش ندارم',
        summaryEn: 'I will not invent a chemical fact or numerical result. I can calculate molar mass and mass composition, infer empirical formulas from mass percentages and molecular formulas from a supplied empirical formula plus molar mass, balance supported equations, solve selected pH, buffer, solution, stoichiometry, ideal-gas, Gibbs free-energy, calorimetry and Beer-Lambert problems, convert units, calculate photon energy, count electrons in monatomic ions, look up the bundled elements, and explain reviewed concepts.',
        summaryFa: 'من واقعیت شیمیایی یا نتیجهٔ عددی را جعل نمی‌کنم. می‌توانم جرم مولی و درصد ترکیب را محاسبه کنم، از درصدهای جرمی فرمول تجربی و از فرمول تجربی همراه جرم مولیِ ورودی فرمول مولکولی استنباط کنم، معادلات پشتیبانی‌شده را موازنه کنم، برخی مسائل pH، بافر، محلول، استوکیومتری، گاز ایده‌آل، انرژی آزاد گیبس، گرماسنجی و بیر–لامبرت را حل کنم، یکاها را تبدیل کنم، انرژی فوتون را بیابم، تعداد الکترون یون‌های تک‌اتمی را محاسبه کنم، عناصر موجود را جست‌وجو کنم و مفاهیم بازبینی‌شده را توضیح دهم.',
      );

  ChemistryAssistantReply _clarification() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Tell me what you would like to solve',
        titleFa: 'بگو چه مسئله‌ای را می‌خواهی حل کنی',
        summaryEn: 'Try a chemical formula, a complete reaction, pH or buffer data, solution preparation, mass-percent composition, an empirical- or molecular-formula request, a Gibbs free-energy, calorimetry, Beer-Lambert or ideal-gas problem, unit conversion, an element name, or a reviewed chemistry concept.',
        summaryFa: 'فرمول شیمیایی، معادلهٔ کامل، دادهٔ pH یا بافر، تهیهٔ محلول، درصد ترکیب جرمی، درخواست فرمول تجربی یا مولکولی، مسئلهٔ انرژی آزاد گیبس، گرماسنجی، بیر–لامبرت یا گاز ایده‌آل، تبدیل یکا، نام عنصر یا مفهوم بازبینی‌شدهٔ شیمی را وارد کن.',
      );

  ChemistryAssistantReply _invalidFormulaReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The formula is invalid or its data is unavailable',
        titleFa: 'فرمول نامعتبر است یا دادهٔ لازم موجود نیست',
        summaryEn: 'Check capitalization, element symbols, brackets, and subscripts. For charged species, use a dedicated charge-aware method rather than neutral molar-mass calculation.',
        summaryFa: 'حروف بزرگ و کوچک، نماد عناصر، پرانتزها و زیرنویس‌ها را بررسی کن. برای گونه‌های باردار از روش ویژهٔ بار الکتریکی استفاده کن، نه محاسبهٔ جرم مولیِ گونهٔ خنثی.',
      );

  ChemistryAssistantReply _gasSyntaxReply() => const ChemistryAssistantReply(
        kind: AssistantReplyKind.clarification,
        titleEn: 'Use the supported ideal-gas input format',
        titleFa: 'از قالب پشتیبانی‌شدهٔ گاز ایده‌آل استفاده کن',
        summaryEn: 'Enter exactly three known variables and one unknown, for example: gas P=101.325 kPa V=22.4 L n=1 mol T=? K. Units: P=kPa, V=L, n=mol, T=K (Pa, atm, bar, mL, m³, °C, and mmol are also converted).',
        summaryFa: 'دقیقاً سه متغیر معلوم و یک مجهول وارد کن؛ نمونه: gas P=101.325 kPa V=22.4 L n=1 mol T=? K. یکاها: P=kPa، V=L، n=mol، T=K (یکاهای Pa، atm، bar، mL، m³، °C و mmol نیز تبدیل می‌شوند).',
      );

  String? _extractFormula(String question) {
    final normalized = _normalize(question);
    for (final alias in _formulaAliases.entries) {
      if (normalized.contains(_normalize(alias.key))) return alias.value;
    }
    final numericQuestion = _normalizeNumerals(question);
    final matches = RegExp(r'[A-Z][A-Za-z0-9()[\]·.⋅^+\-₀-₉]*')
        .allMatches(numericQuestion)
        .map((match) => match.group(0)!)
        .toList(growable: false);
    if (matches.isEmpty) return null;
    return matches.last;
  }

  String? _extractEquation(String question) {
    var equation = question.trim();
    equation = equation.replaceFirst(
      RegExp(r'^(?:(?:please\s+)?balance(?:\s+the)?(?:\s+equation)?|موازنه(?:\s+کن)?|معادله(?:\s+را)?\s+موازنه)\s*[:：]?\s*', caseSensitive: false),
      '',
    );
    return equation.trim().isEmpty ? null : equation.trim();
  }

  double? _extractConcentration(String question) {
    final numericQuestion = _normalizeNumerals(question);
    final explicit = RegExp(
      r'(?:\bC\b|concentration|غلظت)\s*[:=]\s*([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    if (explicit != null) return double.tryParse(explicit.group(1)!);

    final withoutConstants = numericQuestion.replaceAll(
      RegExp(r'\bK[ab]\s*[:=]\s*[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?', caseSensitive: false),
      '',
    );
    final values = RegExp(r'[+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?')
        .allMatches(withoutConstants)
        .map((match) => double.tryParse(match.group(0)!))
        .whereType<double>()
        .toList(growable: false);
    return values.isEmpty ? null : values.first;
  }

  double? _extractEquilibriumConstant(String question) {
    final numericQuestion = _normalizeNumerals(question);
    final match = RegExp(
      r'\bK[ab]\s*[:=]\s*([+-]?(?:\d+(?:\.\d*)?|\.\d+)(?:[eE][+-]?\d+)?)',
      caseSensitive: false,
    ).firstMatch(numericQuestion);
    return match == null ? null : double.tryParse(match.group(1)!);
  }

  GasVariable _gasVariable(String key) => switch (key) {
        'P' => GasVariable.pressure,
        'V' => GasVariable.volume,
        'n' => GasVariable.amount,
        'T' => GasVariable.temperature,
        _ => throw ArgumentError.value(key, 'key'),
      };

  double _convertGasUnit(String key, double value, String unit) {
    final normalizedUnit = unit.toLowerCase();
    return switch (key) {
      'P' => switch (normalizedUnit) {
          'pa' => value / 1000,
          'atm' => value * 101.325,
          'bar' => value * 100,
          _ => value,
        },
      'V' => switch (normalizedUnit) {
          'ml' => value / 1000,
          'm3' => value * 1000,
          'm^3' => value * 1000,
          _ => value,
        },
      'n' => normalizedUnit == 'mmol' ? value / 1000 : value,
      'T' => normalizedUnit == 'c' || normalizedUnit == '°c'
          ? value + 273.15
          : value,
      _ => value,
    };
  }

  bool _isHelpRequest(String normalized) =>
      normalized == 'help' ||
      normalized == 'راهنما' ||
      normalized.contains('what can you do') ||
      normalized.contains('چه کارهایی میتونی') ||
      normalized.contains('قابلیت ها');

  bool _hasReactionArrow(String value) {
    if (RegExp(r'<=>|⇌|<->|->|→').hasMatch(value)) return true;
    final equality = RegExp(r'(?<![<=>])=(?![=>])').firstMatch(value);
    if (equality == null) return false;
    final left = value.substring(0, equality.start);
    final right = value.substring(equality.end);
    final startsWithSpecies = RegExp(
      r'^\s*(?:\d+\s*)?(?:[A-Z][A-Za-z0-9()[\]·.⋅^+\-]*|e[+-])',
    );
    return startsWithSpecies.hasMatch(left) && startsWithSpecies.hasMatch(right);
  }

  bool _looksLikeFormula(String value) =>
      RegExp(r'^[A-Z][A-Za-z0-9()[\]·.⋅^+\-₀-₉]*$').hasMatch(value.trim());

  bool _containsAny(String value, List<String> candidates) =>
      candidates.any(value.contains);

  String _normalize(String value) => ElementCatalog.normalizeSearch(
        value.replaceAll('\u200c', ' ').replaceAll('\u200f', ''),
      );

  String _normalizeNumerals(String value) {
    const digits = <String, String>{
      '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4',
      '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
      '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
      '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
      '٫': '.', '٬': ',',
    };
    var result = value;
    for (final entry in digits.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }

  String _categoryInPersian(String category) => switch (category) {
        'Alkali metal' => 'فلز قلیایی',
        'Alkaline earth metal' => 'فلز قلیایی خاکی',
        'Transition metal' => 'فلز واسطه',
        'Post-transition metal' => 'فلز پس‌واسطه',
        'Metalloid' => 'شبه‌فلز',
        'Nonmetal' => 'نافلز',
        'Halogen' => 'هالوژن',
        'Noble gas' => 'گاز نجیب',
        'Lanthanide' => 'لانتانید',
        'Actinide' => 'اکتینید',
        _ => category,
      };
}
