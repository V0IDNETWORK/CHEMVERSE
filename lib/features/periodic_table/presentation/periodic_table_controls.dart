import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';
import '../domain/element.dart';
import '../domain/element_catalog.dart';
import '../domain/element_dataset.dart';

class FilterStrip extends StatelessWidget {
  const FilterStrip({
    required this.isPersian,
    required this.selected,
    required this.elements,
    required this.onSelected,
  });

  final bool isPersian;
  final ElementFilter selected;
  final List<ChemicalElement> elements;
  final ValueChanged<ElementFilter> onSelected;

  static const _filters = ElementFilter.values;

  String _label(ElementFilter filter) {
    if (!isPersian) {
      return switch (filter) {
        ElementFilter.all => 'All',
        ElementFilter.metals => 'Metals',
        ElementFilter.nonmetals => 'Nonmetals',
        ElementFilter.metalloids => 'Metalloids',
        ElementFilter.halogens => 'Halogens',
        ElementFilter.nobleGases => 'Noble gases',
        ElementFilter.lanthanides => 'Lanthanoids',
        ElementFilter.actinides => 'Actinoids',
      };
    }
    return switch (filter) {
      ElementFilter.all => 'همه',
      ElementFilter.metals => 'فلزها',
      ElementFilter.nonmetals => 'نافلزها',
      ElementFilter.metalloids => 'شبه‌فلزها',
      ElementFilter.halogens => 'هالوژن‌ها',
      ElementFilter.nobleGases => 'گازهای نجیب',
      ElementFilter.lanthanides => 'لانتانیدها',
      ElementFilter.actinides => 'اکتینیدها',
    };
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final filter in _filters)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 7),
                child: FilterChip(
                  selected: selected == filter,
                  showCheckmark: false,
                  label: Text(
                    '${_label(filter)} · ${ElementCatalog.countForFilter(elements, filter)}',
                  ),
                  onSelected: (_) => onSelected(filter),
                  visualDensity: VisualDensity.compact,
                ),
              ),
          ],
        ),
      );
}

class CatalogSummary extends StatelessWidget {
  const CatalogSummary({
    required this.isPersian,
    required this.shownCount,
    required this.nonmetalCount,
    required this.totalCount,
  });

  final bool isPersian;
  final int shownCount;
  final int nonmetalCount;
  final int totalCount;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          SummaryPill(
            icon: Icons.scatter_plot_rounded,
            label: isPersian
                ? '$shownCount از $totalCount عنصر'
                : '$shownCount of $totalCount elements',
          ),
          SummaryPill(
            icon: Icons.eco_outlined,
            label: isPersian
                ? '$nonmetalCount نافلز در طرح آموزشی CHEMVERSE'
                : '$nonmetalCount nonmetals · CHEMVERSE teaching scheme',
          ),
        ],
      );
}

class SummaryPill extends StatelessWidget {
  const SummaryPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: ChemverseTheme.cyan),
            const SizedBox(width: 6),
            Text(label, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      );
}

Color elementCategoryColor(String category) => switch (category) {
      'Alkali metal' => const Color(0xFFF1AD63),
      'Alkaline earth metal' => const Color(0xFFDBCF73),
      'Transition metal' => const Color(0xFF82B6F8),
      'Post-transition metal' => const Color(0xFF77CFC1),
      'Metalloid' => const Color(0xFFB99AF4),
      'Nonmetal' => const Color(0xFF7BD39A),
      'Halogen' => const Color(0xFFE58CA5),
      'Noble gas' => const Color(0xFF67C6E9),
      'Lanthanide' || 'Actinide' => const Color(0xFFC49BDB),
      _ => ChemverseTheme.cyan,
    };

String localizedElementCategory(String category, bool isPersian) {
  if (!isPersian) return category;
  return switch (category) {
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

class TableAttributeFilters extends StatelessWidget {
  const TableAttributeFilters({
    required this.isPersian,
    required this.group,
    required this.period,
    required this.block,
    required this.onGroupChanged,
    required this.onPeriodChanged,
    required this.onBlockChanged,
    required this.onClear,
  });

  final bool isPersian;
  final int? group;
  final int? period;
  final String? block;
  final ValueChanged<int?> onGroupChanged;
  final ValueChanged<int?> onPeriodChanged;
  final ValueChanged<String?> onBlockChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _CompactIntFilter(
            label: isPersian ? 'گروه' : 'Group',
            allLabel: isPersian ? 'همه' : 'All',
            value: group,
            first: 1,
            last: 18,
            onChanged: onGroupChanged,
          ),
          _CompactIntFilter(
            label: isPersian ? 'دوره' : 'Period',
            allLabel: isPersian ? 'همه' : 'All',
            value: period,
            first: 1,
            last: 7,
            onChanged: onPeriodChanged,
          ),
          SizedBox(
            width: 112,
            child: InputDecorator(
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                labelText: isPersian ? 'بلوک' : 'Block',
                border: const OutlineInputBorder(),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: block ?? 'all',
                  items: [
                    DropdownMenuItem(value: 'all', child: Text(isPersian ? 'همه' : 'All')),
                    for (final item in const ['s', 'p', 'd', 'f'])
                      DropdownMenuItem(value: item, child: Text(item.toUpperCase())),
                  ],
                  onChanged: (value) => onBlockChanged(value == 'all' ? null : value),
                ),
              ),
            ),
          ),
          TextButton.icon(
            onPressed: group == null && period == null && block == null ? null : onClear,
            icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
            label: Text(isPersian ? 'پاک‌کردن' : 'Clear'),
          ),
        ],
      );
}

class _CompactIntFilter extends StatelessWidget {
  const _CompactIntFilter({
    required this.label,
    required this.value,
    required this.allLabel,
    required this.first,
    required this.last,
    required this.onChanged,
  });

  final String label;
  final int? value;
  final String allLabel;
  final int first;
  final int last;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 104,
        child: InputDecorator(
          decoration: InputDecoration(
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              value: value ?? 0,
              items: [
                DropdownMenuItem(value: 0, child: Text(allLabel)),
                for (var number = first; number <= last; number++)
                  DropdownMenuItem(value: number, child: Text('$number')),
              ],
              onChanged: (next) => onChanged(next == 0 ? null : next),
            ),
          ),
        ),
      );
}

class DatasetProvenanceCard extends StatelessWidget {
  const DatasetProvenanceCard({
    required this.dataset,
    required this.isPersian,
    super.key,
  });

  final ElementDataset dataset;
  final bool isPersian;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.28),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ChemverseTheme.cyan.withValues(alpha: 0.14)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(Icons.verified_outlined, size: 16, color: ChemverseTheme.cyan),
                Text(
                  isPersian
                      ? 'نسخهٔ داده ${dataset.version} · به‌روزرسانی ${dataset.updatedAt}'
                      : 'Dataset ${dataset.version} · updated ${dataset.updatedAt}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  isPersian
                      ? '${dataset.sources.length} منبع ثبت‌شده'
                      : '${dataset.sources.length} recorded sources',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).hintColor),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              isPersian
                  ? 'قرارداد جدول: لانتان و اکتینیم در گروه ۳ و بلوک d؛ ردیف‌های Ce–Lu و Th–Lr در بلوک f. جایگاه گروه ۳ میان قراردادهای پذیرفته‌شده محل اختلاف است.'
                  : dataset.classificationNote,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).hintColor,
                    height: 1.35,
                  ),
            ),
          ],
        ),
      );
}
