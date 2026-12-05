import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';
import '../../orbitals/presentation/orbital_atlas_card.dart';
import '../domain/element.dart';
import 'ion_electron_calculator_card.dart';
import 'periodic_table_controls.dart';
import 'spectrum_reference_card.dart';

class ElementList extends StatelessWidget {
  const ElementList({
    required this.isPersian,
    required this.elements,
    required this.selectedAtomicNumber,
    required this.comparisonNumbers,
    required this.onSelect,
    required this.onToggleComparison,
  });

  final bool isPersian;
  final List<ChemicalElement> elements;
  final int? selectedAtomicNumber;
  final Set<int> comparisonNumbers;
  final ValueChanged<ChemicalElement> onSelect;
  final ValueChanged<ChemicalElement> onToggleComparison;

  @override
  Widget build(BuildContext context) {
    if (elements.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Center(
            child: Text(
              isPersian ? 'عنصری با این جست‌وجو یا فیلتر پیدا نشد.' : 'No elements match this search or filter.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: elements.length,
          separatorBuilder: (context, index) => const Divider(height: 1, indent: 14, endIndent: 14),
          itemBuilder: (context, index) {
            final element = elements[index];
            final color = elementCategoryColor(element.category);
            final compared = comparisonNumbers.contains(element.atomicNumber);
            return ListTile(
              minVerticalPadding: 8,
              selected: selectedAtomicNumber == element.atomicNumber,
              selectedTileColor: ChemverseTheme.cyan.withValues(alpha: 0.07),
              leading: Container(
                width: 48,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('${element.atomicNumber}', style: TextStyle(fontSize: 9, color: color)),
                    Text(element.symbol, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 18, color: color, fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              title: Text(
                element.displayName(persian: isPersian),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${element.name} · ${localizedElementCategory(element.category, isPersian)} · ${isPersian ? 'دوره' : 'Period'} ${element.period} · ${isPersian ? 'گروه' : 'Group'} ${element.group ?? 'f'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              trailing: IconButton(
                tooltip: compared
                    ? (isPersian ? 'حذف از مقایسه' : 'Remove from comparison')
                    : (isPersian ? 'افزودن به مقایسه' : 'Add to comparison'),
                onPressed: () => onToggleComparison(element),
                icon: Icon(
                  compared ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded,
                  color: compared ? ChemverseTheme.cyan : Theme.of(context).hintColor,
                ),
              ),
              onTap: () => onSelect(element),
            );
          },
        ),
    );
  }
}

class ComparisonPanel extends StatelessWidget {
  const ComparisonPanel({
    required this.isPersian,
    required this.elements,
    required this.onRemove,
    required this.onClear,
  });

  final bool isPersian;
  final List<ChemicalElement> elements;
  final ValueChanged<ChemicalElement> onRemove;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      isPersian ? 'مقایسهٔ عناصر' : 'Element comparison',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  TextButton(
                    onPressed: onClear,
                    child: Text(isPersian ? 'پاک کردن' : 'Clear all'),
                  ),
                ],
              ),
              Text(
                isPersian
                    ? 'حداکثر ۴ عنصر · فقط ویژگی‌های هم‌تعریف و موجود مقایسه می‌شوند.'
                    : 'Up to four elements · only available properties with matching definitions are compared.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final element in elements)
                      Container(
                        width: 166,
                        margin: const EdgeInsetsDirectional.only(end: 9),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: elementCategoryColor(element.category).withValues(alpha: 0.4)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(element.symbol, textDirection: TextDirection.ltr, style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: elementCategoryColor(element.category))),
                                const Spacer(),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  constraints: const BoxConstraints.tightFor(width: 30, height: 30),
                                  padding: EdgeInsets.zero,
                                  tooltip: isPersian ? 'حذف' : 'Remove',
                                  onPressed: () => onRemove(element),
                                  icon: const Icon(Icons.close_rounded, size: 17),
                                ),
                              ],
                            ),
                            Text(element.displayName(persian: isPersian), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const Divider(height: 18),
                            CompareValue(label: isPersian ? 'عدد اتمی' : 'Atomic number', value: '${element.atomicNumber}'),
                            CompareValue(label: isPersian ? 'دوره' : 'Period', value: '${element.period}'),
                            CompareValue(label: isPersian ? 'گروه' : 'Group', value: '${element.group ?? 'f'}'),
                            CompareValue(label: isPersian ? 'بلوک' : 'Block', value: element.block.toUpperCase()),
                            CompareValue(
                              label: isPersian ? 'وزن اتمی استاندارد (Aᵣ)' : 'Standard atomic weight (Aᵣ)',
                              value: element.standardAtomicWeight ?? (isPersian ? 'تعیین نشده' : 'Not assigned'),
                            ),
                            if (element.representativeNuclideMassNumber != null)
                              CompareValue(
                                label: isPersian ? 'عدد جرمی نوکلید نماینده' : 'Representative nuclide mass number',
                                value: '[${element.representativeNuclideMassNumber}]',
                              ),
                            CompareValue(label: isPersian ? 'دسته' : 'Category', value: localizedElementCategory(element.category, isPersian)),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class CompareValue extends StatelessWidget {
  const CompareValue({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
            Text(value, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      );
}

class ElementDetails extends StatelessWidget {
  const ElementDetails({
    required this.element,
    required this.isPersian,
    required this.isCompared,
    required this.onToggleCompare,
    required this.onPrevious,
    required this.onNext,
  });

  final ChemicalElement element;
  final bool isPersian;
  final bool isCompared;
  final VoidCallback onToggleCompare;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final categoryColor = elementCategoryColor(element.category);
    final fields = <(String, String)>[
      (isPersian ? 'عدد اتمی' : 'Atomic number', '${element.atomicNumber}'),
      (isPersian ? 'گروه' : 'Group', element.group?.toString() ?? (isPersian ? 'سری بلوک f' : 'f-block series')),
      (isPersian ? 'دوره' : 'Period', '${element.period}'),
      (isPersian ? 'بلوک' : 'Block', element.block.toUpperCase()),
      (isPersian ? 'دسته' : 'Category', localizedElementCategory(element.category, isPersian)),
      (
        isPersian ? 'وزن اتمی استاندارد (Aᵣ)' : 'Standard atomic weight (Aᵣ)',
        element.standardAtomicWeight ?? (isPersian ? 'تعیین نشده' : 'Not assigned'),
      ),
      if (element.representativeNuclideMassNumber != null)
        (
          isPersian ? 'عدد جرمی نوکلید نماینده' : 'Representative nuclide mass number',
          '[${element.representativeNuclideMassNumber}]',
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 82,
                  height: 82,
                  decoration: BoxDecoration(
                    color: categoryColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: categoryColor.withValues(alpha: 0.55)),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('${element.atomicNumber}', style: TextStyle(color: categoryColor, fontSize: 11)),
                      Text(element.symbol, textDirection: TextDirection.ltr, style: TextStyle(color: categoryColor, fontSize: 32, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(element.displayName(persian: isPersian), style: Theme.of(context).textTheme.headlineSmall),
                      const SizedBox(height: 3),
                      Text('${element.name} · ${element.symbol}', textDirection: TextDirection.ltr, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).hintColor)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: categoryColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(30)),
                        child: Text(localizedElementCategory(element.category, isPersian), style: TextStyle(color: categoryColor, fontSize: 11, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth > 700 ? 3 : 2;
                return GridView.count(
                  crossAxisCount: columns,
                  childAspectRatio: columns == 2 ? 1.85 : 2.8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 9,
                  mainAxisSpacing: 8,
                  children: [
                    for (final field in fields)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(field.$1, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).hintColor)),
                            const SizedBox(height: 3),
                            Text(field.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.source_outlined, size: 16, color: Theme.of(context).hintColor),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    element.hasStandardAtomicWeight
                        ? '${element.massSource ?? ''} · ${isPersian ? 'بازیابی' : 'Retrieved'}: ${element.massRetrievedAt ?? '—'}'
                        : '${isPersian ? 'عدد جرمی نوکلید نماینده بر اساس جدول IUPAC' : 'Representative nuclide mass number per IUPAC'} · ${element.nuclideNumberEditionDate ?? '—'}; ${isPersian ? 'این مقدار وزن اتمی استاندارد نیست.' : 'This is not a standard atomic weight.'}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onToggleCompare,
              icon: Icon(isCompared ? Icons.remove_circle_outline_rounded : Icons.compare_arrows_rounded),
              label: Text(isCompared
                  ? (isPersian ? 'حذف از مقایسه' : 'Remove from comparison')
                  : (isPersian ? 'افزودن به مقایسه' : 'Add to comparison')),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onPrevious,
                    icon: const Icon(Icons.chevron_left_rounded),
                    label: Text(isPersian ? 'عنصر قبلی' : 'Previous'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onNext,
                    icon: const Icon(Icons.chevron_right_rounded),
                    label: Text(isPersian ? 'عنصر بعدی' : 'Next'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            NotYetAvailableNote(isPersian: isPersian),
            const SizedBox(height: 10),
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 12),
              childrenPadding: EdgeInsets.zero,
              leading: const Icon(Icons.hub_outlined),
              title: Text(isPersian ? 'کاوشگر اوربیتال دوبعدی' : '2D orbital atlas'),
              subtitle: Text(isPersian ? 'مدل شماتیک s، p، d و f' : 'Schematic s, p, d, and f shapes'),
              children: [OrbitalAtlasCard(isPersian: isPersian)],
            ),
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 12),
              childrenPadding: EdgeInsets.zero,
              leading: const Icon(Icons.bolt_outlined),
              title: Text(isPersian ? 'محاسبه‌گر تعداد الکترون یون' : 'Ion electron-count calculator'),
              subtitle: Text(isPersian ? 'محاسبه از روی بار انتخابی، بدون ادعای پایداری یون' : 'Charge-based count only; no stability claim'),
              children: [
                IonElectronCalculatorCard(
                  element: element,
                  isPersian: isPersian,
                ),
              ],
            ),
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 12),
              childrenPadding: EdgeInsets.zero,
              leading: const Icon(Icons.multiline_chart_rounded),
              title: Text(isPersian ? 'طیف نشری اتمی' : 'Atomic emission spectrum'),
              subtitle: Text(isPersian ? 'دادهٔ طیفی آفلاین هنوز در CHEMVERSE گردآوری نشده است' : 'No curated offline line data is bundled yet'),
              children: [SpectrumReferenceCard(isPersian: isPersian)],
            ),
          ],
        ),
      ),
    );
  }
}

class NotYetAvailableNote extends StatelessWidget {
  const NotYetAvailableNote({required this.isPersian});
  final bool isPersian;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline_rounded, color: Theme.of(context).hintColor, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isPersian
                    ? 'نمایهٔ فعلی شامل هویت و دادهٔ وزن اتمی است. شعاع‌ها، ایزوتوپ‌ها، پیکربندی الکترونی، یون‌ها و خطوط طیفی تا زمان ورود دادهٔ معتبر با منبع مستقل، «در دسترس نیستند» محسوب می‌شوند.'
                    : 'This seed profile currently contains identity and atomic-weight data. Radii, isotopes, electron configurations, ions, and spectral lines remain unavailable until imported from separately verified sources.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
              ),
            ),
          ],
        ),
      );
}

class DataNote extends StatelessWidget {
  const DataNote({required this.isPersian});
  final bool isPersian;

  @override
  Widget build(BuildContext context) => Text(
        isPersian
            ? 'وزن‌های اتمی بر پایهٔ CIAAW 2024 هستند. برای عناصر فاقد وزن استاندارد، عدد جرمی نوکلید نماینده جداگانه برچسب می‌خورد و در محاسبات جرم مولی استفاده نمی‌شود. در قرارداد این جدول، La و Ac در گروه ۳ و بلوک d قرار دارند و ردیف‌های Ce–Lu و Th–Lr در بلوک f هستند؛ جایگاه گروه ۳ در منابع یکسان نیست. طبقه‌بندی نافلزها نیز بر اساس طرح آموزشی CHEMVERSE است.'
            : 'Atomic weights follow CIAAW 2024. A representative nuclide mass number is labelled separately and is never used for molar-mass calculations. In this table convention La and Ac occupy group 3 in the d block, while Ce–Lu and Th–Lr continue in the f-block rows; group-3 membership is not uniform across all periodic-table conventions. Nonmetal counting follows the declared CHEMVERSE teaching scheme.',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).hintColor,
              height: 1.5,
            ),
      );
}
