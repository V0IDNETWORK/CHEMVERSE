import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/science_error_localizer.dart';
import '../../../core/theme/chemverse_theme.dart';
import '../../../features/calculators/domain/molar_mass_calculator.dart';
import '../../../features/equation_balancer/domain/equation_balancer.dart';
import '../../periodic_table/data/element_providers.dart';
import '../../periodic_table/domain/element.dart';
import '../domain/acid_base_calculator.dart';
import '../domain/ideal_gas_calculator.dart';
import '../domain/scientific_unit_converter.dart';
import '../domain/solution_calculator.dart';
import '../domain/stoichiometry_calculator.dart';

class AdvancedLaboratoryScreen extends ConsumerWidget {
  const AdvancedLaboratoryScreen({required this.isPersian, super.key});

  final bool isPersian;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elements = ref.watch(elementsProvider);
    return elements.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(localizedScienceError(error, isPersian: isPersian)),
        ),
      ),
      data: (data) => _LaboratoryWorkspace(elements: data, isPersian: isPersian),
    );
  }
}

class _LaboratoryWorkspace extends StatelessWidget {
  const _LaboratoryWorkspace({required this.elements, required this.isPersian});

  final List<ChemicalElement> elements;
  final bool isPersian;

  @override
  Widget build(BuildContext context) {
    final tabs = isPersian
        ? const ['استوکیومتری', 'محلول‌ها', 'گازها', 'اسید–باز', 'تبدیل واحد', 'ساختار ۲بعدی']
        : const ['Stoichiometry', 'Solutions', 'Gas laws', 'Acid–base', 'Unit conversion', '2D structures'];
    return DefaultTabController(
      length: 6,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(isPersian ? 'آزمایشگاه محاسباتی' : 'Computational laboratory', style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 5),
              Text(
                isPersian
                    ? 'ابزارهای دقیق و سبک برای محاسبات شیمی؛ نمودارها و ساختارها به‌صورت دوبعدی'
                    : 'Accurate, lightweight chemistry tools with 2D-only structures and plots',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
              ),
              const SizedBox(height: 14),
              TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                labelColor: ChemverseTheme.cyan,
                unselectedLabelColor: Theme.of(context).hintColor,
                indicatorColor: ChemverseTheme.cyan,
                tabs: [for (final tab in tabs) Tab(text: tab)],
              ),
            ]),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _StoichiometryPanel(elements: elements, isPersian: isPersian),
                _SolutionPanel(elements: elements, isPersian: isPersian),
                _GasPanel(isPersian: isPersian),
                _AcidBasePanel(isPersian: isPersian),
                _UnitConversionPanel(isPersian: isPersian),
                _Molecule2dPanel(isPersian: isPersian),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StoichiometryPanel extends StatefulWidget {
  const _StoichiometryPanel({required this.elements, required this.isPersian});
  final List<ChemicalElement> elements;
  final bool isPersian;

  @override
  State<_StoichiometryPanel> createState() => _StoichiometryPanelState();
}

class _StoichiometryPanelState extends State<_StoichiometryPanel> {
  final _equation = TextEditingController(text: 'H2 + O2 -> H2O');
  final Map<String, TextEditingController> _massInputs = {};
  EquationBalanceResult? _reaction;
  StoichiometryResult? _result;
  String? _error;

  @override
  void dispose() {
    _equation.dispose();
    for (final controller in _massInputs.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _disposeMassInputs() {
    for (final controller in _massInputs.values) {
      controller.dispose();
    }
    _massInputs.clear();
  }

  void _prepareReaction() {
    try {
      final balanced = ChemicalEquationBalancer(widget.elements).balance(_equation.text.trim());
      _disposeMassInputs();
      _massInputs.addEntries(
        balanced.reactants.map(
          (species) => MapEntry(species.formula, TextEditingController()),
        ),
      );
      setState(() {
        _reaction = balanced;
        _result = null;
        _error = null;
      });
    } catch (error) {
      _disposeMassInputs();
      setState(() {
        _reaction = null;
        _result = null;
        _error = localizedScienceError(error, isPersian: widget.isPersian);
      });
    }
  }

  void _calculate() {
    final reaction = _reaction;
    if (reaction == null) return;
    try {
      final masses = <String, double>{};
      for (final entry in _massInputs.entries) {
        final mass = double.tryParse(entry.value.text.trim());
        if (mass == null) throw FormatException('Enter a valid mass for ${entry.key}.');
        masses[entry.key] = mass;
      }
      final calculator = StoichiometryCalculator(MolarMassCalculator(widget.elements));
      final result = calculator.calculate(balancedReaction: reaction, reactantMassesGrams: masses);
      setState(() {
        _result = result;
        _error = null;
      });
    } catch (error) {
      setState(() {
        _result = null;
        _error = localizedScienceError(error, isPersian: widget.isPersian);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.isPersian;
    return _PanelScroll(children: [
      _ModuleIntro(
        icon: Icons.science_outlined,
        accent: ChemverseTheme.cyan,
        title: fa ? 'واکنش‌دهندهٔ محدودکننده و بازده نظری' : 'Limiting reagent & theoretical yield',
        description: fa ? 'واکنش را موازنه کن، جرم مواد اولیه را وارد کن و محصول نظری را محاسبه کن.' : 'Balance a reaction, enter available reactant masses, and calculate theoretical product amounts.',
      ),
      TextField(
        controller: _equation,
        textDirection: TextDirection.ltr,
        autocorrect: false,
        onChanged: (_) {
          if (_reaction != null || _massInputs.isNotEmpty || _result != null || _error != null) {
            _disposeMassInputs();
            setState(() {
              _reaction = null;
              _result = null;
              _error = null;
            });
          }
        },
        decoration: InputDecoration(labelText: fa ? 'معادلهٔ واکنش' : 'Reaction equation', hintText: 'H2 + O2 -> H2O'),
      ),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: _prepareReaction, icon: const Icon(Icons.rule_rounded), label: Text(fa ? 'موازنه و آماده‌سازی ورودی‌ها' : 'Balance and prepare inputs')),
      if (_reaction != null) ...[
        _ResultSurface(
          accent: ChemverseTheme.violet,
          title: fa ? 'معادلهٔ موازنه‌شده' : 'Balanced reaction',
          content: SelectableText(_reaction!.balancedEquation, textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: ChemverseTheme.violet)),
        ),
        Text(fa ? 'جرم در دسترس هر واکنش‌دهنده (گرم)' : 'Available mass of each reactant (g)', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
        for (final species in _reaction!.reactants)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: TextField(
              controller: _massInputs[species.formula],
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textDirection: TextDirection.ltr,
              onChanged: (_) => setState(() { _result = null; _error = null; }),
              decoration: InputDecoration(labelText: '${species.formula} · ${fa ? 'گرم' : 'g'}', hintText: species.formula == 'H2' ? '4.00' : (species.formula == 'O2' ? '32.00' : '0.00')),
            ),
          ),
        const SizedBox(height: 12),
        FilledButton.icon(onPressed: _calculate, icon: const Icon(Icons.calculate_rounded), label: Text(fa ? 'محاسبهٔ بازده نظری' : 'Calculate theoretical yield')),
      ],
      if (_error != null) _ErrorSurface(message: _error!),
      if (_result != null) ...[
        _ResultSurface(
          accent: const Color(0xFF76D6A4),
          title: fa ? 'واکنش‌دهندهٔ محدودکننده' : 'Limiting reactant',
          content: Text(_result!.limitingReactant, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: Color(0xFF76D6A4))),
        ),
        _ResultSurface(
          accent: ChemverseTheme.cyan,
          title: fa ? 'محصولات نظری' : 'Theoretical products',
          content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final product in _result!.theoreticalProducts)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Expanded(child: Text(product.formula, textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w800))),
                  Text('${product.amountMol.toStringAsFixed(5)} mol', textDirection: TextDirection.ltr),
                  const SizedBox(width: 10),
                  Text('${product.massGrams.toStringAsFixed(4)} g', textDirection: TextDirection.ltr, style: const TextStyle(color: ChemverseTheme.cyan, fontWeight: FontWeight.w800)),
                ]),
              ),
          ]),
        ),
        Text(fa ? 'مبنای محاسبه: بازده نظری با فرض واکنش کامل؛ واکنش‌های جانبی و خلوص نمونه در نظر گرفته نشده‌اند.' : 'Model: complete reaction and theoretical yield; side reactions and sample purity are not included.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
      ],
    ]);
  }
}

class _SolutionPanel extends StatefulWidget {
  const _SolutionPanel({required this.elements, required this.isPersian});
  final List<ChemicalElement> elements;
  final bool isPersian;

  @override
  State<_SolutionPanel> createState() => _SolutionPanelState();
}

class _SolutionPanelState extends State<_SolutionPanel> {
  final _moles = TextEditingController(text: '0.5');
  final _volume = TextEditingController(text: '1.0');
  final _stockM = TextEditingController(text: '2.0');
  final _aliquot = TextEditingController(text: '25');
  final _finalVolume = TextEditingController(text: '250');
  final _targetM = TextEditingController(text: '0.1');
  final _formula = TextEditingController(text: 'NaCl');
  double? _molarity;
  DilutionResult? _dilution;
  String? _error;
  String? _massResult;

  @override
  void initState() {
    super.initState();
    for (final controller in [_moles, _volume, _stockM, _aliquot, _finalVolume, _targetM, _formula]) {
      controller.addListener(_invalidateResults);
    }
  }

  void _invalidateResults() {
    if (!mounted || (_molarity == null && _dilution == null && _massResult == null && _error == null)) return;
    setState(() { _molarity = null; _dilution = null; _massResult = null; _error = null; });
  }

  @override
  void dispose() {
    for (final controller in [_moles, _volume, _stockM, _aliquot, _finalVolume, _targetM, _formula]) {
      controller.dispose();
    }
    super.dispose();
  }

  double _number(TextEditingController controller) {
    final value = double.tryParse(controller.text.trim());
    if (value == null || !value.isFinite) throw const FormatException('Enter a valid finite number.');
    return value;
  }

  void _calculateMolarity() {
    try {
      final result = SolutionCalculator.molarity(moles: _number(_moles), volumeLitres: _number(_volume));
      setState(() { _molarity = result; _dilution = null; _massResult = null; _error = null; });
    } catch (error) {
      setState(() { _molarity = null; _dilution = null; _massResult = null; _error = localizedScienceError(error, isPersian: widget.isPersian); });
    }
  }

  void _calculateDilution() {
    try {
      final result = SolutionCalculator.dilute(
        stockMolarity: _number(_stockM),
        stockVolumeLitres: _number(_aliquot) / 1000,
        finalVolumeLitres: _number(_finalVolume) / 1000,
      );
      setState(() { _dilution = result; _molarity = null; _massResult = null; _error = null; });
    } catch (error) {
      setState(() { _molarity = null; _dilution = null; _massResult = null; _error = localizedScienceError(error, isPersian: widget.isPersian); });
    }
  }

  void _calculatePreparationMass() {
    try {
      final molarMass = MolarMassCalculator(widget.elements).calculate(_formula.text.trim()).molarMass;
      final mass = SolutionCalculator.massForSolution(
        molarity: _number(_targetM),
        volumeLitres: _number(_finalVolume) / 1000,
        molarMassGramsPerMol: molarMass.toDouble(),
      );
      setState(() { _massResult = mass.toStringAsFixed(4); _molarity = null; _dilution = null; _error = null; });
    } catch (error) {
      setState(() { _molarity = null; _dilution = null; _massResult = null; _error = localizedScienceError(error, isPersian: widget.isPersian); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.isPersian;
    return _PanelScroll(children: [
      _ModuleIntro(icon: Icons.water_drop_outlined, accent: ChemverseTheme.cyan, title: fa ? 'محاسبات محلول' : 'Solution calculations', description: fa ? 'مولاریته، رقیق‌سازی و جرم مادهٔ لازم برای تهیهٔ محلول.' : 'Molarity, dilution, and solute mass required to prepare a solution.'),
      _SubsectionTitle(fa ? 'مولاریته' : 'Molarity'),
      _InputPair(first: _InputSpec(_moles, fa ? 'تعداد مول (mol)' : 'Amount (mol)'), second: _InputSpec(_volume, fa ? 'حجم (L)' : 'Volume (L)')),
      FilledButton.icon(onPressed: _calculateMolarity, icon: const Icon(Icons.calculate_rounded), label: Text(fa ? 'محاسبهٔ مولاریته' : 'Calculate molarity')),
      if (_molarity != null) _ResultSurface(accent: ChemverseTheme.cyan, title: fa ? 'غلظت مولاری' : 'Molar concentration', content: Text('${_molarity!.toStringAsPrecision(6)} mol·L⁻¹', textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: ChemverseTheme.cyan))),
      const Divider(height: 30),
      _SubsectionTitle(fa ? 'رقیق‌سازی' : 'Dilution'),
      _InputPair(first: _InputSpec(_stockM, fa ? 'غلظت محلول مادر (M)' : 'Stock concentration (M)'), second: _InputSpec(_aliquot, fa ? 'حجم برداشتی (mL)' : 'Aliquot volume (mL)')),
      _InputPair(first: _InputSpec(_finalVolume, fa ? 'حجم نهایی (mL)' : 'Final volume (mL)'), second: null),
      FilledButton.tonalIcon(onPressed: _calculateDilution, icon: const Icon(Icons.opacity_rounded), label: Text(fa ? 'محاسبهٔ رقیق‌سازی' : 'Calculate dilution')),
      if (_dilution != null) _ResultSurface(accent: ChemverseTheme.violet, title: fa ? 'غلظت نهایی و اختلاف حجم تا خط نشانه' : 'Final concentration & top-up volume difference', content: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${_dilution!.finalMolarity.toStringAsPrecision(6)} M', style: const TextStyle(fontSize: 20, color: ChemverseTheme.violet, fontWeight: FontWeight.w900)),
        Text('${(_dilution!.volumeDifferenceToFinalMarkLitres * 1000).toStringAsFixed(3)} mL ${fa ? 'اختلاف حجم تا حجم نهایی' : 'nominal difference to final mark'}'),
        const SizedBox(height: 5),
        Text(fa ? 'حلال را تا خط نشانهٔ حجم نهایی اضافه کنید؛ حجم‌های مایع هنگام اختلاط همیشه جمع‌پذیر نیستند.' : 'Add solvent to the final calibration mark; liquid volumes are not always additive on mixing.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.4)),
      ])),
      const Divider(height: 30),
      _SubsectionTitle(fa ? 'جرم لازم برای تهیهٔ محلول' : 'Solute mass for solution preparation'),
      TextField(controller: _formula, textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: fa ? 'فرمول ماده' : 'Solute formula', hintText: 'NaCl')),
      const SizedBox(height: 9),
      _InputPair(first: _InputSpec(_targetM, fa ? 'غلظت هدف (M)' : 'Target concentration (M)'), second: _InputSpec(_finalVolume, fa ? 'حجم نهایی (mL)' : 'Final volume (mL)')),
      FilledButton.tonalIcon(onPressed: _calculatePreparationMass, icon: const Icon(Icons.scale_outlined), label: Text(fa ? 'محاسبهٔ جرم ماده' : 'Calculate solute mass')),
      if (_massResult != null) _ResultSurface(accent: const Color(0xFF76D6A4), title: fa ? 'جرم مورد نیاز' : 'Required mass', content: Text('$_massResult g', textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFF76D6A4), fontSize: 22, fontWeight: FontWeight.w900))),
      if (_error != null) _ErrorSurface(message: _error!),
      Text(fa ? 'توجه: محاسبات فرض می‌کنند حجم نهایی محلول دقیقاً همان مقدار واردشده است؛ حجم‌ها لزوماً جمع‌پذیر نیستند.' : 'Note: calculations use the specified final solution volume; component volumes are not assumed to be additive.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
    ]);
  }
}

class _GasPanel extends StatefulWidget {
  const _GasPanel({required this.isPersian});
  final bool isPersian;

  @override
  State<_GasPanel> createState() => _GasPanelState();
}

class _GasPanelState extends State<_GasPanel> {
  final _pressure = TextEditingController(text: '101.325');
  final _volume = TextEditingController(text: '22.414');
  final _amount = TextEditingController(text: '1');
  final _temperature = TextEditingController(text: '273.15');
  GasVariable _target = GasVariable.pressure;
  double? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final controller in [_pressure, _volume, _amount, _temperature]) {
      controller.addListener(_invalidateResult);
    }
  }

  void _invalidateResult() {
    if (!mounted || (_result == null && _error == null)) return;
    setState(() { _result = null; _error = null; });
  }

  @override
  void dispose() {
    _pressure.dispose(); _volume.dispose(); _amount.dispose(); _temperature.dispose();
    super.dispose();
  }

  void _solve() {
    try {
      final controllers = <GasVariable, TextEditingController>{
        GasVariable.pressure: _pressure,
        GasVariable.volume: _volume,
        GasVariable.amount: _amount,
        GasVariable.temperature: _temperature,
      };
      final known = <GasVariable, double>{};
      for (final entry in controllers.entries) {
        if (entry.key == _target) continue;
        final value = double.tryParse(entry.value.text.trim());
        if (value == null) throw FormatException('Invalid ${entry.key.name} value.');
        known[entry.key] = value;
      }
      final result = IdealGasCalculator.solve(known: known, target: _target);
      setState(() { _result = result; _error = null; });
    } catch (error) {
      setState(() { _result = null; _error = localizedScienceError(error, isPersian: widget.isPersian); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.isPersian;
    final labels = fa
        ? {GasVariable.pressure: 'فشار (kPa)', GasVariable.volume: 'حجم (L)', GasVariable.amount: 'مقدار ماده (mol)', GasVariable.temperature: 'دما (K)'}
        : {GasVariable.pressure: 'Pressure (kPa)', GasVariable.volume: 'Volume (L)', GasVariable.amount: 'Amount (mol)', GasVariable.temperature: 'Temperature (K)'};
    final controllers = <GasVariable, TextEditingController>{
      GasVariable.pressure: _pressure,
      GasVariable.volume: _volume,
      GasVariable.amount: _amount,
      GasVariable.temperature: _temperature,
    };
    return _PanelScroll(children: [
      _ModuleIntro(icon: Icons.air_rounded, accent: ChemverseTheme.violet, title: fa ? 'قانون گاز ایده‌آل' : 'Ideal gas law', description: fa ? 'از PV = nRT استفاده کن؛ سه متغیر را وارد و متغیر چهارم را انتخاب کن.' : 'Use PV = nRT: enter three variables and select the fourth one to solve.'),
      DropdownButtonFormField<GasVariable>(
        value: _target,
        decoration: InputDecoration(labelText: fa ? 'متغیر مجهول' : 'Unknown variable'),
        items: [for (final variable in GasVariable.values) DropdownMenuItem(value: variable, child: Text(labels[variable]!))],
        onChanged: (value) => setState(() { _target = value ?? GasVariable.pressure; _result = null; _error = null; }),
      ),
      const SizedBox(height: 12),
      for (final variable in GasVariable.values)
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: TextField(
            controller: controllers[variable],
            enabled: variable != _target,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textDirection: TextDirection.ltr,
            decoration: InputDecoration(labelText: labels[variable], suffixIcon: variable == _target ? const Icon(Icons.calculate_outlined) : null),
          ),
        ),
      FilledButton.icon(onPressed: _solve, icon: const Icon(Icons.functions_rounded), label: Text(fa ? 'حل قانون گاز' : 'Solve ideal gas law')),
      if (_error != null) _ErrorSurface(message: _error!),
      if (_result != null) _ResultSurface(accent: ChemverseTheme.violet, title: labels[_target]!, content: Text(_result!.toStringAsPrecision(8), textDirection: TextDirection.ltr, style: const TextStyle(color: ChemverseTheme.violet, fontSize: 23, fontWeight: FontWeight.w900))),
      Text(fa ? 'ثابت گازها: R = 8.314462618 kPa·L·mol⁻¹·K⁻¹. دما باید بر حسب کلوین باشد.' : 'Gas constant: R = 8.314462618 kPa·L·mol⁻¹·K⁻¹. Temperature must be in kelvin.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
    ]);
  }
}

class _AcidBasePanel extends StatefulWidget {
  const _AcidBasePanel({required this.isPersian});
  final bool isPersian;

  @override
  State<_AcidBasePanel> createState() => _AcidBasePanelState();
}

enum _AcidBaseMode { strong, weak, buffer }

class _AcidBasePanelState extends State<_AcidBasePanel> {
  final _concentration = TextEditingController(text: '0.01');
  final _equivalents = TextEditingController(text: '1');
  final _weakConstant = TextEditingController(text: '1.8e-5');
  final _pKa = TextEditingController(text: '4.76');
  final _base = TextEditingController(text: '0.1');
  final _acid = TextEditingController(text: '0.1');
  bool _isAcid = true;
  _AcidBaseMode _mode = _AcidBaseMode.strong;
  double? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    for (final controller in [_concentration, _equivalents, _weakConstant, _pKa, _base, _acid]) {
      controller.addListener(_invalidateResult);
    }
  }

  void _invalidateResult() {
    if (!mounted || (_result == null && _error == null)) return;
    setState(() { _result = null; _error = null; });
  }

  @override
  void dispose() {
    _concentration.dispose(); _equivalents.dispose(); _weakConstant.dispose(); _pKa.dispose(); _base.dispose(); _acid.dispose();
    super.dispose();
  }

  void _calculate() {
    try {
      double read(TextEditingController controller) {
        final value = double.tryParse(controller.text.trim());
        if (value == null || !value.isFinite) throw const FormatException('Invalid numeric input.');
        return value;
      }
      final equivalents = int.tryParse(_equivalents.text.trim());
      if (_mode == _AcidBaseMode.strong && equivalents == null) throw const FormatException('Equivalent count must be a whole number.');
      final result = switch (_mode) {
        _AcidBaseMode.buffer => AcidBaseCalculator.bufferPh(
            pKa: read(_pKa),
            conjugateBaseConcentration: read(_base),
            acidConcentration: read(_acid),
          ),
        _AcidBaseMode.weak => AcidBaseCalculator.weakSolutionPh(
            concentrationMolPerLitre: read(_concentration),
            equilibriumConstant: read(_weakConstant),
            isAcid: _isAcid,
          ),
        _AcidBaseMode.strong => AcidBaseCalculator.strongSolutionPh(
            concentrationMolPerLitre: read(_concentration),
            isAcid: _isAcid,
            equivalentsPerFormulaUnit: equivalents!,
          ),
      };
      setState(() { _result = result; _error = null; });
    } catch (error) {
      setState(() { _result = null; _error = localizedScienceError(error, isPersian: widget.isPersian); });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.isPersian;
    return _PanelScroll(children: [
      _ModuleIntro(icon: Icons.science_rounded, accent: const Color(0xFF76D6A4), title: fa ? 'محاسبه‌گر اسید و باز' : 'Acid–base calculator', description: fa ? 'محاسبهٔ pH اسید یا باز قوی و برآورد pH بافر با رابطهٔ هندرسون–هاسلبالخ.' : 'Calculate strong acid/base pH or estimate buffer pH with Henderson–Hasselbalch.'),
      SegmentedButton<_AcidBaseMode>(
        showSelectedIcon: false,
        segments: [
          ButtonSegment(value: _AcidBaseMode.strong, label: Text(fa ? 'قوی' : 'Strong')),
          ButtonSegment(value: _AcidBaseMode.weak, label: Text(fa ? 'ضعیف' : 'Weak')),
          ButtonSegment(value: _AcidBaseMode.buffer, label: Text(fa ? 'بافر' : 'Buffer')),
        ],
        selected: {_mode},
        onSelectionChanged: (selection) => setState(() { _mode = selection.first; _result = null; _error = null; }),
      ),
      const SizedBox(height: 14),
      if (_mode != _AcidBaseMode.buffer) ...[
        SegmentedButton<bool>(
          segments: [ButtonSegment(value: true, label: Text(fa ? 'اسید' : 'Acid')), ButtonSegment(value: false, label: Text(fa ? 'باز' : 'Base'))],
          selected: {_isAcid},
          onSelectionChanged: (selection) => setState(() { _isAcid = selection.first; _result = null; _error = null; }),
        ),
        const SizedBox(height: 12),
        TextField(controller: _concentration, keyboardType: const TextInputType.numberWithOptions(decimal: true), textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: fa ? 'غلظت اولیه (mol/L)' : 'Initial concentration (mol/L)')),
        if (_mode == _AcidBaseMode.strong) ...[
          const SizedBox(height: 9),
          TextField(controller: _equivalents, keyboardType: TextInputType.number, textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: fa ? 'تعداد یون H⁺ یا OH⁻ به‌ازای هر فرمول' : 'H⁺ or OH⁻ equivalents per formula unit')),
        ],
        if (_mode == _AcidBaseMode.weak) ...[
          const SizedBox(height: 9),
          TextField(controller: _weakConstant, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: _isAcid ? 'Ka' : 'Kb')),
        ],
      ] else ...[
        TextField(controller: _pKa, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), textDirection: TextDirection.ltr, decoration: const InputDecoration(labelText: 'pKa')),
        const SizedBox(height: 9),
        _InputPair(first: _InputSpec(_base, fa ? 'غلظت باز مزدوج (M)' : 'Conjugate base (M)'), second: _InputSpec(_acid, fa ? 'غلظت اسید (M)' : 'Acid concentration (M)')),
      ],
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: _calculate, icon: const Icon(Icons.calculate_rounded), label: Text(fa ? 'محاسبهٔ pH' : 'Calculate pH')),
      if (_error != null) _ErrorSurface(message: _error!),
      if (_result != null) _ResultSurface(accent: const Color(0xFF76D6A4), title: 'pH', content: Text(_result!.toStringAsFixed(4), textDirection: TextDirection.ltr, style: const TextStyle(color: Color(0xFF76D6A4), fontSize: 28, fontWeight: FontWeight.w900))),
      Text(
        fa
            ? 'محدودیت مدل: اسید/باز قوی با تفکیک کامل، اسید/باز ضعیف به‌صورت تک‌پروتونی در آب و ۲۵°C، و بافر با تقریب هندرسون–هاسلبالخ محاسبه می‌شوند. فعالیت یونی و اثر دما لحاظ نشده‌اند.'
            : 'Model limits: strong electrolytes are fully dissociated; weak acids/bases are monoprotic aqueous equilibria at 25 °C; buffers use Henderson–Hasselbalch. Activity effects and temperature variation are not included.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
      ),
    ]);
  }
}

class _UnitConversionPanel extends StatefulWidget {
  const _UnitConversionPanel({required this.isPersian});

  final bool isPersian;

  @override
  State<_UnitConversionPanel> createState() => _UnitConversionPanelState();
}

class _UnitConversionPanelState extends State<_UnitConversionPanel> {
  final _input = TextEditingController(text: '1');
  UnitDimension _dimension = UnitDimension.mass;
  late ScientificUnit _from = ScientificUnitConverter.units.firstWhere((unit) => unit.id == 'g');
  late ScientificUnit _to = ScientificUnitConverter.units.firstWhere((unit) => unit.id == 'kg');
  double? _result;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  String _dimensionLabel(UnitDimension dimension, bool fa) => switch (dimension) {
        UnitDimension.mass => fa ? 'جرم' : 'Mass',
        UnitDimension.volume => fa ? 'حجم' : 'Volume',
        UnitDimension.pressure => fa ? 'فشار' : 'Pressure',
        UnitDimension.temperature => fa ? 'دما' : 'Temperature',
        UnitDimension.amount => fa ? 'مقدار ماده' : 'Amount of substance',
        UnitDimension.energy => fa ? 'انرژی' : 'Energy',
      };

  void _changeDimension(UnitDimension dimension) {
    final choices = ScientificUnitConverter.forDimension(dimension);
    setState(() {
      _dimension = dimension;
      _from = choices.first;
      _to = choices.length > 1 ? choices[1] : choices.first;
      _result = null;
      _error = null;
    });
  }

  void _convert() {
    try {
      final value = double.tryParse(_input.text.trim());
      if (value == null) {
        throw const FormatException('Enter a valid number.');
      }
      final converted = ScientificUnitConverter.convert(
        value: value,
        from: _from,
        to: _to,
      );
      setState(() {
        _result = converted;
        _error = null;
      });
    } catch (error) {
      setState(() {
        _result = null;
        _error = localizedScienceError(error, isPersian: widget.isPersian);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final fa = widget.isPersian;
    final choices = ScientificUnitConverter.forDimension(_dimension);
    return _PanelScroll(children: [
      _ModuleIntro(
        icon: Icons.swap_horiz_rounded,
        accent: ChemverseTheme.cyan,
        title: fa ? 'تبدیل واحدهای علمی' : 'Scientific unit converter',
        description: fa
            ? 'تبدیل واحدهای متداول شیمی با ضرایب ثابت و تبدیل دمای دارای مبدأ.'
            : 'Convert common chemistry units using fixed factors and affine temperature scales.',
      ),
      DropdownButtonFormField<UnitDimension>(
        value: _dimension,
        isExpanded: true,
        decoration: InputDecoration(labelText: fa ? 'کمیت فیزیکی' : 'Physical quantity'),
        items: [
          for (final dimension in UnitDimension.values)
            DropdownMenuItem(
              value: dimension,
              child: Text(_dimensionLabel(dimension, fa)),
            ),
        ],
        onChanged: (value) {
          if (value != null) _changeDimension(value);
        },
      ),
      TextField(
        controller: _input,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        textDirection: TextDirection.ltr,
        onChanged: (_) => setState(() { _result = null; _error = null; }),
        decoration: InputDecoration(labelText: fa ? 'مقدار ورودی' : 'Input value'),
      ),
      DropdownButtonFormField<ScientificUnit>(
        value: _from,
        isExpanded: true,
        decoration: InputDecoration(labelText: fa ? 'تبدیل از' : 'Convert from'),
        items: [
          for (final unit in choices)
            DropdownMenuItem(value: unit, child: Text(unit.symbol, textDirection: TextDirection.ltr)),
        ],
        onChanged: (value) => setState(() {
          _from = value ?? choices.first;
          _result = null;
          _error = null;
        }),
      ),
      Center(
        child: Icon(Icons.south_rounded, color: Theme.of(context).colorScheme.secondary),
      ),
      DropdownButtonFormField<ScientificUnit>(
        value: _to,
        isExpanded: true,
        decoration: InputDecoration(labelText: fa ? 'تبدیل به' : 'Convert to'),
        items: [
          for (final unit in choices)
            DropdownMenuItem(value: unit, child: Text(unit.symbol, textDirection: TextDirection.ltr)),
        ],
        onChanged: (value) => setState(() {
          _to = value ?? choices.first;
          _result = null;
          _error = null;
        }),
      ),
      FilledButton.icon(
        onPressed: _convert,
        icon: const Icon(Icons.calculate_rounded),
        label: Text(fa ? 'تبدیل کن' : 'Convert units'),
      ),
      if (_result != null)
        _ResultSurface(
          accent: ChemverseTheme.cyan,
          title: fa ? 'نتیجهٔ تبدیل' : 'Conversion result',
          content: SelectableText(
            '${_result!.toStringAsPrecision(9)} ${_to.symbol}',
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: ChemverseTheme.cyan,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      if (_error != null) _ErrorSurface(message: _error!),
      Text(
        fa
            ? 'دمای مطلق کمتر از صفر کلوین پذیرفته نمی‌شود. تبدیل‌ها بر پایهٔ ضرایب ثابت تعریف‌شده در برنامه انجام می‌شوند.'
            : 'Temperatures below absolute zero are rejected. Conversions use the fixed factors defined by the application.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).hintColor,
            ),
      ),
    ]);
  }
}

class _Molecule2dPanel extends StatefulWidget {
  const _Molecule2dPanel({required this.isPersian});
  final bool isPersian;

  @override
  State<_Molecule2dPanel> createState() => _Molecule2dPanelState();
}

class _Molecule2dPanelState extends State<_Molecule2dPanel> {
  late Molecule2D _selected = moleculeCatalog.first;

  @override
  Widget build(BuildContext context) {
    final fa = widget.isPersian;
    return _PanelScroll(children: [
      _ModuleIntro(icon: Icons.hub_outlined, accent: ChemverseTheme.violet, title: fa ? 'نمایشگر ساختار مولکولی دوبعدی' : '2D molecular structure viewer', description: fa ? 'رسم برداری سبک، بدون موتور سه‌بعدی، مدل‌های سنگین یا وابستگی گرافیکی خارجی.' : 'Lightweight vector drawings with no 3D engine, heavy models, or external graphics dependency.'),
      DropdownButtonFormField<Molecule2D>(
        value: _selected,
        isExpanded: true,
        decoration: InputDecoration(labelText: fa ? 'انتخاب مولکول' : 'Select molecule'),
        items: [for (final molecule in moleculeCatalog) DropdownMenuItem(value: molecule, child: Text('${molecule.name(fa)}  ·  ${molecule.formula}', textDirection: TextDirection.ltr, overflow: TextOverflow.ellipsis))],
        onChanged: (value) => setState(() => _selected = value ?? moleculeCatalog.first),
      ),
      const SizedBox(height: 12),
      Container(
        height: 260,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: LayoutBuilder(
            builder: (context, constraints) => InteractiveViewer(
              minScale: 0.8,
              maxScale: 2.5,
              boundaryMargin: const EdgeInsets.all(24),
              child: CustomPaint(
                size: Size(constraints.maxWidth, 260),
                painter: _MoleculePainter(_selected, Theme.of(context).brightness),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 13),
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(_selected.name(fa), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900))),
        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), decoration: BoxDecoration(color: ChemverseTheme.violet.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(11)), child: Text(_selected.formula, textDirection: TextDirection.ltr, style: const TextStyle(color: ChemverseTheme.violet, fontWeight: FontWeight.w900))),
      ]),
      const SizedBox(height: 5),
      Text(_selected.description(fa), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.55)),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        _LegendDot(color: const Color(0xFF77869A), label: fa ? 'کربن' : 'Carbon'),
        _LegendDot(color: const Color(0xFFE65E67), label: fa ? 'اکسیژن' : 'Oxygen'),
        _LegendDot(color: const Color(0xFF58A6F5), label: fa ? 'نیتروژن' : 'Nitrogen'),
        _LegendDot(color: const Color(0xFFF1F4F8), label: fa ? 'هیدروژن' : 'Hydrogen'),
      ]),
      Text(fa ? 'هندسه و طول پیوندها در این نمایش شماتیک هستند؛ ساختارها برای آموزش دوبعدی طراحی شده‌اند و مدل چگالی الکترونی یا خروجی محاسبات کوانتومی نیستند.' : 'Geometry and bond lengths are schematic. These are educational 2D drawings, not electron-density maps or quantum-chemical results.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor)),
    ]);
  }
}

class Molecule2D {
  const Molecule2D({required this.id, required this.formula, required this.nameFa, required this.nameEn, required this.descriptionFa, required this.descriptionEn, required this.atoms, required this.bonds});

  final String id;
  final String formula;
  final String nameFa;
  final String nameEn;
  final String descriptionFa;
  final String descriptionEn;
  final List<MoleculeAtom2D> atoms;
  final List<MoleculeBond2D> bonds;

  String name(bool persian) => persian ? nameFa : nameEn;
  String description(bool persian) => persian ? descriptionFa : descriptionEn;
}

class MoleculeAtom2D {
  const MoleculeAtom2D(this.symbol, this.x, this.y);
  final String symbol;
  final double x;
  final double y;
}

class MoleculeBond2D {
  const MoleculeBond2D(this.from, this.to, {this.order = 1});
  final int from;
  final int to;
  final int order;
}

const moleculeCatalog = <Molecule2D>[
  Molecule2D(id: 'water', formula: 'H₂O', nameFa: 'آب', nameEn: 'Water', descriptionFa: 'مولکول خمیده با دو پیوند کووالانسی O–H و زاویهٔ تقریبی ۱۰۴٫۵ درجه.', descriptionEn: 'Bent molecule with two O–H covalent bonds and an approximate 104.5° bond angle.', atoms: [MoleculeAtom2D('O', 50, 48), MoleculeAtom2D('H', 20, 88), MoleculeAtom2D('H', 80, 88)], bonds: [MoleculeBond2D(0, 1), MoleculeBond2D(0, 2)]),
  Molecule2D(id: 'carbon-dioxide', formula: 'CO₂', nameFa: 'کربن دی‌اکسید', nameEn: 'Carbon dioxide', descriptionFa: 'ساختار خطی O=C=O با دو پیوند دوگانهٔ کربن–اکسیژن.', descriptionEn: 'Linear O=C=O structure with two carbon–oxygen double bonds.', atoms: [MoleculeAtom2D('O', 14, 50), MoleculeAtom2D('C', 50, 50), MoleculeAtom2D('O', 86, 50)], bonds: [MoleculeBond2D(0, 1, order: 2), MoleculeBond2D(1, 2, order: 2)]),
  Molecule2D(id: 'ammonia', formula: 'NH₃', nameFa: 'آمونیاک', nameEn: 'Ammonia', descriptionFa: 'ساختار هرمی سه‌وجهی؛ نمایش دوبعدی، عمق مولکول را بازنمایی نمی‌کند.', descriptionEn: 'Trigonal-pyramidal molecular geometry; this 2D drawing does not encode depth.', atoms: [MoleculeAtom2D('N', 50, 46), MoleculeAtom2D('H', 18, 88), MoleculeAtom2D('H', 82, 88), MoleculeAtom2D('H', 50, 5)], bonds: [MoleculeBond2D(0, 1), MoleculeBond2D(0, 2), MoleculeBond2D(0, 3)]),
  Molecule2D(id: 'methane', formula: 'CH₄', nameFa: 'متان', nameEn: 'Methane', descriptionFa: 'چهار پیوند یگانهٔ C–H؛ آرایش واقعی چهاروجهی است و در اینجا تخت نمایش داده شده.', descriptionEn: 'Four C–H single bonds; the real geometry is tetrahedral but is drawn flat here.', atoms: [MoleculeAtom2D('C', 50, 48), MoleculeAtom2D('H', 15, 12), MoleculeAtom2D('H', 85, 12), MoleculeAtom2D('H', 15, 85), MoleculeAtom2D('H', 85, 85)], bonds: [MoleculeBond2D(0, 1), MoleculeBond2D(0, 2), MoleculeBond2D(0, 3), MoleculeBond2D(0, 4)]),
  Molecule2D(id: 'ethene', formula: 'C₂H₄', nameFa: 'اتن (اتیلن)', nameEn: 'Ethene (ethylene)', descriptionFa: 'دارای پیوند دوگانهٔ C=C؛ هر کربن هندسهٔ موضعی تقریباً مثلثی مسطح دارد.', descriptionEn: 'Contains a C=C double bond; each carbon has approximately trigonal-planar local geometry.', atoms: [MoleculeAtom2D('C', 36, 50), MoleculeAtom2D('C', 64, 50), MoleculeAtom2D('H', 15, 15), MoleculeAtom2D('H', 15, 85), MoleculeAtom2D('H', 85, 15), MoleculeAtom2D('H', 85, 85)], bonds: [MoleculeBond2D(0, 1, order: 2), MoleculeBond2D(0, 2), MoleculeBond2D(0, 3), MoleculeBond2D(1, 4), MoleculeBond2D(1, 5)]),
  Molecule2D(id: 'benzene', formula: 'C₆H₆', nameFa: 'بنزن', nameEn: 'Benzene', descriptionFa: 'حلقهٔ شش‌عضوی آروماتیک؛ پیوندها به‌شکل یکی‌درمیان رسم شده‌اند و رزونانس را به‌طور کامل نمایش نمی‌دهند.', descriptionEn: 'Six-membered aromatic ring; alternating bonds are a conventional drawing and do not fully depict resonance.', atoms: [MoleculeAtom2D('C', 50, 8), MoleculeAtom2D('C', 86, 29), MoleculeAtom2D('C', 86, 71), MoleculeAtom2D('C', 50, 92), MoleculeAtom2D('C', 14, 71), MoleculeAtom2D('C', 14, 29), MoleculeAtom2D('H', 50, 0), MoleculeAtom2D('H', 100, 21), MoleculeAtom2D('H', 100, 79), MoleculeAtom2D('H', 50, 100), MoleculeAtom2D('H', 0, 79), MoleculeAtom2D('H', 0, 21)], bonds: [MoleculeBond2D(0, 1, order: 2), MoleculeBond2D(1, 2), MoleculeBond2D(2, 3, order: 2), MoleculeBond2D(3, 4), MoleculeBond2D(4, 5, order: 2), MoleculeBond2D(5, 0), MoleculeBond2D(0, 6), MoleculeBond2D(1, 7), MoleculeBond2D(2, 8), MoleculeBond2D(3, 9), MoleculeBond2D(4, 10), MoleculeBond2D(5, 11)]),
];

class _MoleculePainter extends CustomPainter {
  _MoleculePainter(this.molecule, this.brightness);
  final Molecule2D molecule;
  final Brightness brightness;

  @override
  void paint(Canvas canvas, Size size) {
    final minX = molecule.atoms.map((atom) => atom.x).reduce((a, b) => a < b ? a : b);
    final maxX = molecule.atoms.map((atom) => atom.x).reduce((a, b) => a > b ? a : b);
    final minY = molecule.atoms.map((atom) => atom.y).reduce((a, b) => a < b ? a : b);
    final maxY = molecule.atoms.map((atom) => atom.y).reduce((a, b) => a > b ? a : b);
    final rangeX = (maxX - minX).abs().clamp(1.0, double.infinity).toDouble();
    final rangeY = (maxY - minY).abs().clamp(1.0, double.infinity).toDouble();
    final scale = math.min((size.width - 76) / rangeX, (size.height - 76) / rangeY).toDouble();
    final originX = (size.width - rangeX * scale) / 2 - minX * scale;
    final originY = (size.height - rangeY * scale) / 2 - minY * scale;
    Offset point(MoleculeAtom2D atom) => Offset(originX + atom.x * scale, originY + atom.y * scale);

    final bondPaint = Paint()..color = brightness == Brightness.dark ? const Color(0xFF90A1B8) : const Color(0xFF52647B);
    bondPaint..strokeWidth = 2.4..strokeCap = StrokeCap.round;
    for (final bond in molecule.bonds) {
      final start = point(molecule.atoms[bond.from]);
      final end = point(molecule.atoms[bond.to]);
      final vector = end - start;
      final length = vector.distance;
      if (length == 0) continue;
      final normal = Offset(-vector.dy / length, vector.dx / length);
      const gap = 4.2;
      final offsets = switch (bond.order) { 2 => [-gap, gap], 3 => [-gap * 1.5, 0.0, gap * 1.5], _ => [0.0] };
      for (final offset in offsets) {
        canvas.drawLine(start + normal * offset, end + normal * offset, bondPaint);
      }
    }

    for (final atom in molecule.atoms) {
      final center = point(atom);
      final color = _atomColor(atom.symbol, brightness);
      final radius = atom.symbol == 'H' ? 13.0 : 17.0;
      final fill = Paint()..color = color.withValues(alpha: brightness == Brightness.dark ? 0.22 : 0.14);
      final border = Paint()..color = color..style = PaintingStyle.stroke..strokeWidth = 1.8;
      canvas.drawCircle(center, radius, fill);
      canvas.drawCircle(center, radius, border);
      final textPainter = TextPainter(
        text: TextSpan(text: atom.symbol, style: TextStyle(color: brightness == Brightness.dark ? Colors.white : const Color(0xFF182437), fontSize: atom.symbol == 'H' ? 12 : 14, fontWeight: FontWeight.w900)),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, center - Offset(textPainter.width / 2, textPainter.height / 2));
    }
  }

  Color _atomColor(String symbol, Brightness brightness) => switch (symbol) {
        'O' => const Color(0xFFE65E67),
        'N' => const Color(0xFF58A6F5),
        'S' => const Color(0xFFE5B94F),
        'Cl' => const Color(0xFF54C78B),
        'H' => brightness == Brightness.dark ? const Color(0xFFE8EDF5) : const Color(0xFF52647B),
        _ => const Color(0xFF8493A8),
      };

  @override
  bool shouldRepaint(covariant _MoleculePainter oldDelegate) => oldDelegate.molecule != molecule || oldDelegate.brightness != brightness;
}

class _PanelScroll extends StatelessWidget {
  const _PanelScroll({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 30),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [for (var i = 0; i < children.length; i++) ...[if (i > 0) const SizedBox(height: 12), children[i]]]),
          ),
        ),
      );
}

class _ModuleIntro extends StatelessWidget {
  const _ModuleIntro({required this.icon, required this.accent, required this.title, required this.description});
  final IconData icon;
  final Color accent;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 5),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 45, height: 45, decoration: BoxDecoration(color: accent.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: accent)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.5))])),
        ]),
      );
}

class _SubsectionTitle extends StatelessWidget {
  const _SubsectionTitle(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900));
}

class _InputSpec {
  const _InputSpec(this.controller, this.label);
  final TextEditingController controller;
  final String label;
}

class _InputPair extends StatelessWidget {
  const _InputPair({required this.first, required this.second});
  final _InputSpec first;
  final _InputSpec? second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, constraints) {
        final children = [
          TextField(controller: first.controller, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: first.label)),
          if (second != null) TextField(controller: second!.controller, keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true), textDirection: TextDirection.ltr, decoration: InputDecoration(labelText: second!.label)),
        ];
        if (children.length == 1) return children.first;
        if (constraints.maxWidth < 520) return Column(children: [children[0], const SizedBox(height: 9), children[1]]);
        return Row(children: [Expanded(child: children[0]), const SizedBox(width: 9), Expanded(child: children[1])]);
      });
}

class _ResultSurface extends StatelessWidget {
  const _ResultSurface({required this.accent, required this.title, required this.content});
  final Color accent;
  final String title;
  final Widget content;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: accent.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(16), border: Border.all(color: accent.withValues(alpha: 0.25))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.labelLarge?.copyWith(color: Theme.of(context).hintColor)), const SizedBox(height: 7), content]),
      );
}

class _ErrorSurface extends StatelessWidget {
  const _ErrorSurface({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.redAccent.withValues(alpha: 0.25))), child: Text(message, style: const TextStyle(color: Colors.redAccent, fontSize: 12, height: 1.5)));
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;
  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 9, height: 9, decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.light
              ? const Color(0x55000000)
              : const Color(0x55FFFFFF),
        ),
      )), const SizedBox(width: 5), Text(label, style: Theme.of(context).textTheme.labelSmall)]);
}
