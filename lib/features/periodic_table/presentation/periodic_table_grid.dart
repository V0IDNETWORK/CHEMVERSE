import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';
import '../domain/element.dart';
import 'periodic_table_controls.dart';

class PeriodicGrid extends StatelessWidget {
  const PeriodicGrid({
    required this.isPersian,
    required this.elements,
    required this.visibleNumbers,
    required this.selectedAtomicNumber,
    required this.transformationController,
    required this.onSelect,
    required this.onZoomIn,
    required this.onZoomOut,
    required this.onReset,
  });

  final bool isPersian;
  final List<ChemicalElement> elements;
  final Set<int> visibleNumbers;
  final int? selectedAtomicNumber;
  final TransformationController transformationController;
  final ValueChanged<ChemicalElement> onSelect;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final byPosition = <String, ChemicalElement>{
      for (final element in elements)
        '${element.tableRow}-${element.tableColumn}': element,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    isPersian
                        ? 'جدول استاندارد · گروه‌ها ۱ تا ۱۸'
                        : 'Standard table · groups 1–18',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                IconButton(
                  tooltip: isPersian ? 'کوچک‌نمایی' : 'Zoom out',
                  visualDensity: VisualDensity.compact,
                  onPressed: onZoomOut,
                  icon: const Icon(Icons.remove_rounded, size: 19),
                ),
                IconButton(
                  tooltip: isPersian ? 'بزرگ‌نمایی' : 'Zoom in',
                  visualDensity: VisualDensity.compact,
                  onPressed: onZoomIn,
                  icon: const Icon(Icons.add_rounded, size: 19),
                ),
                IconButton(
                  tooltip: isPersian ? 'بازنشانی بزرگ‌نمایی' : 'Reset zoom',
                  visualDensity: VisualDensity.compact,
                  onPressed: onReset,
                  icon: const Icon(Icons.fit_screen_rounded, size: 18),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 430,
            width: double.infinity,
            child: InteractiveViewer(
              transformationController: transformationController,
              constrained: false,
              alignment: Alignment.topLeft,
              minScale: 0.65,
              maxScale: 2.5,
              panEnabled: true,
              scaleEnabled: true,
              boundaryMargin: const EdgeInsets.all(70),
              child: Directionality(
                // Periodic-table group geometry is scientifically LTR even
                // when surrounding Persian content is RTL.
                textDirection: TextDirection.ltr,
                child: _gridContent(byPosition, context),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Text(
              isPersian
                  ? 'برای حرکت، جدول را بکشید؛ برای بزرگ‌نمایی از دو انگشت استفاده کنید. ردیف‌های Ln و An به سری‌های f اشاره دارند.'
                  : 'Pan the table to move; pinch with two fingers to zoom. Ln and An rows represent the f-block series.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).hintColor,
                    height: 1.45,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _gridContent(
    Map<String, ChemicalElement> byPosition,
    BuildContext context,
  ) {
    const cellWidth = 51.0;
    const cellHeight = 59.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 34),
              for (var group = 1; group <= 18; group++)
                SizedBox(
                  width: cellWidth,
                  child: Center(
                    child: Text(
                      '$group',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).hintColor,
                            fontSize: 9,
                          ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 3),
          for (var row = 1; row <= 9; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 34,
                    height: cellHeight,
                    child: Center(
                      child: Text(
                        switch (row) {
                          8 => 'Ln',
                          9 => 'An',
                          _ => 'P$row',
                        },
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: ChemverseTheme.cyan,
                              fontWeight: FontWeight.w700,
                              fontSize: 9,
                            ),
                      ),
                    ),
                  ),
                  for (var group = 1; group <= 18; group++)
                    SizedBox(
                      width: cellWidth,
                      height: cellHeight,
                      child: Padding(
                        padding: const EdgeInsets.all(2),
                        child: ElementTile(
                          element: byPosition['$row-$group'],
                          isPersian: isPersian,
                          isVisible: byPosition['$row-$group'] == null ||
                              visibleNumbers.contains(
                                byPosition['$row-$group']!.atomicNumber,
                              ),
                          isSelected: byPosition['$row-$group']?.atomicNumber ==
                              selectedAtomicNumber,
                          onTap: onSelect,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ElementTile extends StatelessWidget {
  const ElementTile({
    required this.element,
    required this.isPersian,
    required this.isVisible,
    required this.isSelected,
    required this.onTap,
  });

  final ChemicalElement? element;
  final bool isPersian;
  final bool isVisible;
  final bool isSelected;
  final ValueChanged<ChemicalElement> onTap;

  @override
  Widget build(BuildContext context) {
    final item = element;
    if (item == null) return const SizedBox.shrink();
    final color = elementCategoryColor(item.category);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 120),
      opacity: isVisible ? 1 : 0.18,
      child: Semantics(
        button: true,
        label: isPersian
            ? '${item.nameFa}، نماد ${item.symbol}، عدد اتمی ${item.atomicNumber}، گروه ${item.group ?? 'f'}، دوره ${item.period}'
            : '${item.name}, ${item.symbol}, atomic number ${item.atomicNumber}, group ${item.group ?? 'f-block'}, period ${item.period}',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onTap(item),
            borderRadius: BorderRadius.circular(8),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 130),
              padding: const EdgeInsets.fromLTRB(3, 3, 3, 2),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isSelected ? 0.25 : 0.10),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected
                      ? ChemverseTheme.cyan
                      : color.withValues(alpha: 0.45),
                  width: isSelected ? 1.5 : 0.7,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: ChemverseTheme.cyan.withValues(alpha: 0.12),
                          blurRadius: 8,
                        ),
                      ]
                    : null,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.atomicNumber}',
                    style: TextStyle(
                      fontSize: 8,
                      color: isSelected ? ChemverseTheme.cyan : Theme.of(context).hintColor,
                      height: 1,
                    ),
                  ),
                  const Spacer(),
                  Center(
                    child: Text(
                      item.symbol,
                      textDirection: TextDirection.ltr,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: isSelected ? ChemverseTheme.cyan : color,
                        height: 1,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    isPersian ? item.nameFa : item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: isPersian ? TextDirection.rtl : TextDirection.ltr,
                    style: TextStyle(
                      fontSize: 7,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.76),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

