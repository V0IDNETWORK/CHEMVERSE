import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/science_error_localizer.dart';
import '../../../core/theme/chemverse_theme.dart';
import '../../../core/widgets/section_heading.dart';
import '../../equation_balancer/domain/equation_balancer.dart';
import '../../periodic_table/data/element_providers.dart';
import '../../periodic_table/domain/element.dart';
import '../domain/molar_mass_calculator.dart';

class ScientificToolsScreen extends ConsumerStatefulWidget {
  const ScientificToolsScreen({required this.isPersian, super.key});
  final bool isPersian;

  @override
  ConsumerState<ScientificToolsScreen> createState() => _ScientificToolsScreenState();
}

class _ScientificToolsScreenState extends ConsumerState<ScientificToolsScreen> {
  final _formulaController = TextEditingController(text: 'H2SO4');
  final _equationController = TextEditingController(text: 'H2 + O2 -> H2O');
  MolarMassResult? _molarResult;
  EquationBalanceResult? _balanceResult;
  String? _molarError;
  String? _balanceError;

  @override
  void dispose() {
    _formulaController.dispose();
    _equationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elements = ref.watch(elementsProvider);
    final isPersian = widget.isPersian;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SectionHeading(
              title: isPersian ? 'موتور محاسبات شیمی' : 'Chemistry computation engine',
              subtitle: isPersian ? 'محاسبات قطعی؛ بدون اتکا به مدل زبانی' : 'Deterministic scientific calculations — no LLM in the computation path',
            ),
            const SizedBox(height: 18),
            elements.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, stack) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(localizedScienceError(error, isPersian: isPersian)),
                ),
              ),
              data: (data) => LayoutBuilder(builder: (context, constraints) {
                final wide = constraints.maxWidth > 780;
                final molarCard = _MolarMassCard(
                  isPersian: isPersian,
                  controller: _formulaController,
                  result: _molarResult,
                  error: _molarError,
                  onCalculate: () => _calculateMass(data),
                  onInputChanged: (_) {
                    if (_molarResult != null || _molarError != null) {
                      setState(() { _molarResult = null; _molarError = null; });
                    }
                  },
                );
                final equationCard = _EquationCard(
                  isPersian: isPersian,
                  controller: _equationController,
                  result: _balanceResult,
                  error: _balanceError,
                  onBalance: () => _balance(data),
                  onInputChanged: (_) {
                    if (_balanceResult != null || _balanceError != null) {
                      setState(() { _balanceResult = null; _balanceError = null; });
                    }
                  },
                );
                if (wide) {
                  return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: molarCard),
                    const SizedBox(width: 16),
                    Expanded(child: equationCard),
                  ]);
                }
                return Column(children: [molarCard, const SizedBox(height: 16), equationCard]);
              }),
            ),
            const SizedBox(height: 16),
            _AccuracyNotice(isPersian: isPersian),
          ]),
        ),
      ),
    );
  }

  void _calculateMass(List<ChemicalElement> elements) {
    try {
      final calculator = MolarMassCalculator(elements);
      final result = calculator.calculate(_formulaController.text.trim());
      setState(() {
        _molarResult = result;
        _molarError = null;
      });
    } catch (error) {
      setState(() {
        _molarResult = null;
        _molarError = localizedScienceError(error, isPersian: widget.isPersian);
      });
    }
  }

  void _balance(List<ChemicalElement> elements) {
    try {
      final balancer = ChemicalEquationBalancer(elements);
      final result = balancer.balance(_equationController.text.trim());
      setState(() {
        _balanceResult = result;
        _balanceError = null;
      });
    } catch (error) {
      setState(() {
        _balanceResult = null;
        _balanceError = localizedScienceError(error, isPersian: widget.isPersian);
      });
    }
  }
}

class _MolarMassCard extends StatelessWidget {
  const _MolarMassCard({required this.isPersian, required this.controller, required this.result, required this.error, required this.onCalculate, required this.onInputChanged});
  final bool isPersian;
  final TextEditingController controller;
  final MolarMassResult? result;
  final String? error;
  final VoidCallback onCalculate;
  final ValueChanged<String> onInputChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _ToolTitle(icon: Icons.scale_rounded, accent: ChemverseTheme.cyan, title: isPersian ? 'محاسبه‌گر جرم مولی' : 'Molar mass calculator', subtitle: isPersian ? 'پارسر گروه‌های تودرتو و آب‌پوش‌ها' : 'Nested groups and hydrate notation'),
          const SizedBox(height: 18),
          TextField(
            controller: controller,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            onChanged: onInputChanged,
            decoration: InputDecoration(hintText: 'Ca(OH)2  ·  CuSO4·5H2O', labelText: isPersian ? 'فرمول شیمیایی' : 'Chemical formula'),
          ),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: onCalculate, icon: const Icon(Icons.calculate_rounded), label: Text(isPersian ? 'محاسبهٔ جرم مولی' : 'Calculate molar mass'))),
          if (error != null) ...[
            const SizedBox(height: 14),
            _ErrorMessage(message: error!),
          ],
          if (result != null) ...[
            const SizedBox(height: 17),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: ChemverseTheme.cyan.withValues(alpha: 0.09), borderRadius: BorderRadius.circular(15), border: Border.all(color: ChemverseTheme.cyan.withValues(alpha: 0.3))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isPersian ? 'جرم مولی محاسبه‌شده' : 'Calculated molar mass', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).hintColor)),
                const SizedBox(height: 5),
                Text('${result!.molarMass.toDecimalString(places: 6)} g·mol⁻¹', textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: ChemverseTheme.cyan, fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(height: 12),
            Text(isPersian ? 'سهم هر عنصر' : 'Element contributions', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            for (final item in result!.contributions)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(children: [
                  Container(width: 34, height: 30, alignment: Alignment.center, decoration: BoxDecoration(color: ChemverseTheme.cyan.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(8)), child: Text(item.symbol, style: const TextStyle(fontWeight: FontWeight.w800, color: ChemverseTheme.cyan))),
                  const SizedBox(width: 9),
                  Expanded(child: Text('${item.atomCount} × ${item.atomicWeight.toDecimalString(places: 6)}', textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall)),
                  Text(item.totalMass.toDecimalString(places: 6), textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                ]),
              ),
          ],
        ]),
      ),
    );
  }
}

class _EquationCard extends StatelessWidget {
  const _EquationCard({required this.isPersian, required this.controller, required this.result, required this.error, required this.onBalance, required this.onInputChanged});
  final bool isPersian;
  final TextEditingController controller;
  final EquationBalanceResult? result;
  final String? error;
  final VoidCallback onBalance;
  final ValueChanged<String> onInputChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _ToolTitle(icon: Icons.functions_rounded, accent: ChemverseTheme.violet, title: isPersian ? 'موازنه‌گر معادله' : 'Chemical equation balancer', subtitle: isPersian ? 'جبر خطی دقیق با ضرایب صحیح' : 'Exact rational linear algebra with integer coefficients'),
          const SizedBox(height: 18),
          TextField(
            controller: controller,
            textDirection: TextDirection.ltr,
            autocorrect: false,
            onChanged: onInputChanged,
            minLines: 2,
            maxLines: 3,
            decoration: InputDecoration(hintText: 'Fe + O2 -> Fe2O3', labelText: isPersian ? 'معادلهٔ واکنش' : 'Reaction equation'),
          ),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity, child: FilledButton.icon(onPressed: onBalance, icon: const Icon(Icons.balance_rounded), label: Text(isPersian ? 'موازنه کن' : 'Balance equation'), style: FilledButton.styleFrom(backgroundColor: ChemverseTheme.violet, foregroundColor: Colors.white))),
          if (error != null) ...[
            const SizedBox(height: 14),
            _ErrorMessage(message: error!),
          ],
          if (result != null) ...[
            const SizedBox(height: 17),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: ChemverseTheme.violet.withValues(alpha: 0.10), borderRadius: BorderRadius.circular(15), border: Border.all(color: ChemverseTheme.violet.withValues(alpha: 0.35))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(isPersian ? 'معادلهٔ موازنه‌شده' : 'Balanced equation', style: Theme.of(context).textTheme.labelMedium?.copyWith(color: Theme.of(context).hintColor)),
                const SizedBox(height: 9),
                SelectableText(result!.balancedEquation, textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ChemverseTheme.violet, fontWeight: FontWeight.w900)),
              ]),
            ),
            const SizedBox(height: 13),
            Text(isPersian ? 'بررسی پایستگی اتم‌ها' : 'Atom conservation check', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 7),
            for (final entry in result!.elementCounts.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Expanded(child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w800))),
                  Text('${entry.value.$1}  ${isPersian ? 'در برابر' : 'vs'}  ${entry.value.$2}', textDirection: TextDirection.ltr, style: TextStyle(color: entry.value.$1 == entry.value.$2 ? const Color(0xFF76D6A4) : Colors.redAccent, fontWeight: FontWeight.w700)),
                ]),
              ),
          ],
        ]),
      ),
    );
  }
}

class _ToolTitle extends StatelessWidget {
  const _ToolTitle({required this.icon, required this.accent, required this.title, required this.subtitle});
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  @override
  Widget build(BuildContext context) => Row(children: [
        Container(width: 43, height: 43, decoration: BoxDecoration(color: accent.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: accent)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: Theme.of(context).textTheme.titleLarge), const SizedBox(height: 3), Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor))])),
      ]);
}

class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Container(width: double.infinity, padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: Colors.redAccent.withValues(alpha: 0.25))), child: Text(message, style: const TextStyle(color: Colors.redAccent, fontSize: 12, height: 1.5)));
}

class _AccuracyNotice extends StatelessWidget {
  const _AccuracyNotice({required this.isPersian});
  final bool isPersian;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: Theme.of(context).dividerColor)),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.rule_rounded, color: ChemverseTheme.cyan),
          const SizedBox(width: 10),
          Expanded(child: Text(isPersian
              ? 'پارسر از پرانتز و کروشهٔ تودرتو و نماد آب‌پوش (·) پشتیبانی می‌کند. برای بارهای چندظرفیتی از نگارش صریح مانند Fe^3+ استفاده کنید. موازنه‌گر فقط زمانی جواب مثبتِ صحیح پیدا کند نتیجه می‌دهد؛ واکنش‌های چندراه‌حلیِ پیچیده ممکن است به تجزیهٔ مستقل نیاز داشته باشند.'
              : 'The parser supports nested parentheses/brackets and hydrate dots (·). Write multivalent charges explicitly, e.g. Fe^3+. The balancer returns a result only when it finds a positive integer solution; complex multi-solution systems may need to be split into independent reactions.', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.55))),
        ]),
      );
}
