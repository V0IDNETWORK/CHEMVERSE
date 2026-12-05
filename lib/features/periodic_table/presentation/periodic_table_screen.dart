import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vector_math/vector_math_64.dart' show Matrix4;

import '../../../core/localization/science_error_localizer.dart';
import '../../../core/widgets/section_heading.dart';
import '../data/element_providers.dart';
import '../domain/element.dart';
import '../domain/element_catalog.dart';
import 'periodic_table_controls.dart';
import 'periodic_table_element_views.dart';
import 'periodic_table_grid.dart';

class PeriodicTableScreen extends ConsumerStatefulWidget {
  const PeriodicTableScreen({required this.isPersian, super.key});
  final bool isPersian;

  @override
  ConsumerState<PeriodicTableScreen> createState() =>
      _PeriodicTableScreenState();
}

class _PeriodicTableScreenState extends ConsumerState<PeriodicTableScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TransformationController _tableTransformation =
      TransformationController();

  int? _selectedAtomicNumber = 6;
  String _query = '';
  ElementFilter _filter = ElementFilter.all;
  int? _groupFilter;
  int? _periodFilter;
  String? _blockFilter;
  bool? _listModeOverride;
  final Set<int> _comparisonNumbers = <int>{};

  @override
  void dispose() {
    _searchController.dispose();
    _tableTransformation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final elementsValue = ref.watch(elementsProvider);
    final datasetValue = ref.watch(elementDatasetProvider);
    final isPersian = widget.isPersian;
    final isPhone = MediaQuery.sizeOf(context).width < 600;
    final useListMode = _listModeOverride ?? isPhone;

    return elementsValue.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(localizedScienceError(error, isPersian: isPersian)),
        ),
      ),
      data: (elements) {
        final dataset = datasetValue.asData?.value;
        final visibleElements = ElementCatalog.filter(
          elements,
          query: _query,
          category: _filter,
          group: _groupFilter,
          period: _periodFilter,
          block: _blockFilter,
        );
        final selected = _findElement(elements, _selectedAtomicNumber);
        final comparisonElements = elements
            .where((element) => _comparisonNumbers.contains(element.atomicNumber))
            .toList(growable: false)
          ..sort((a, b) => a.atomicNumber.compareTo(b.atomicNumber));

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(isPhone ? 12 : 22, 16, isPhone ? 12 : 22, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1500),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeading(
                    title: isPersian ? 'جدول تناوبی عناصر' : 'Periodic table of elements',
                    subtitle: isPersian
                        ? '۱۱۸ عنصر · جست‌وجو، فیلتر و مقایسه با داده‌های قابل ردیابی'
                        : '118 elements · search, filter, and compare traceable reference data',
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    textInputAction: TextInputAction.search,
                    onChanged: (value) => setState(
                      () => _query = ElementCatalog.normalizeSearch(value),
                    ),
                    decoration: InputDecoration(
                      hintText: isPersian
                          ? 'نام فارسی، نام انگلیسی، نماد، یون یا عدد اتمی'
                          : 'Persian/English name, symbol, ion, or atomic number',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: isPersian ? 'پاک کردن' : 'Clear search',
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilterStrip(
                    isPersian: isPersian,
                    selected: _filter,
                    elements: elements,
                    onSelected: (filter) => setState(() => _filter = filter),
                  ),
                  const SizedBox(height: 8),
                  TableAttributeFilters(
                    isPersian: isPersian,
                    group: _groupFilter,
                    period: _periodFilter,
                    block: _blockFilter,
                    onGroupChanged: (value) => setState(() => _groupFilter = value),
                    onPeriodChanged: (value) => setState(() => _periodFilter = value),
                    onBlockChanged: (value) => setState(() => _blockFilter = value),
                    onClear: () => setState(() {
                      _groupFilter = null;
                      _periodFilter = null;
                      _blockFilter = null;
                    }),
                  ),
                  const SizedBox(height: 12),
                  CatalogSummary(
                    isPersian: isPersian,
                    shownCount: visibleElements.length,
                    nonmetalCount: ElementCatalog.nonmetalCount(elements),
                    totalCount: elements.length,
                  ),
                  if (dataset != null) ...[
                    const SizedBox(height: 8),
                    DatasetProvenanceCard(dataset: dataset, isPersian: isPersian),
                  ],
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: [
                          ButtonSegment<bool>(
                            value: false,
                            icon: const Icon(Icons.grid_view_rounded, size: 17),
                            label: Text(isPersian ? 'جدول' : 'Table'),
                          ),
                          ButtonSegment<bool>(
                            value: true,
                            icon: const Icon(Icons.view_list_rounded, size: 17),
                            label: Text(isPersian ? 'فهرست' : 'List'),
                          ),
                        ],
                        selected: {useListMode},
                        onSelectionChanged: (selection) => setState(
                          () => _listModeOverride = selection.first,
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _comparisonNumbers.isEmpty
                            ? null
                            : () => _showComparisonDialog(
                                  comparisonElements,
                                  isPersian,
                                ),
                        icon: const Icon(Icons.compare_arrows_rounded, size: 18),
                        label: Text(
                          isPersian
                              ? 'مقایسه (${_comparisonNumbers.length}/4)'
                              : 'Compare (${_comparisonNumbers.length}/4)',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (useListMode)
                    ElementList(
                      isPersian: isPersian,
                      elements: visibleElements,
                      selectedAtomicNumber: _selectedAtomicNumber,
                      comparisonNumbers: _comparisonNumbers,
                      onSelect: (element) => _selectElement(
                        element,
                        openSheet: isPhone,
                        allElements: elements,
                      ),
                      onToggleComparison: _toggleComparison,
                    )
                  else
                    PeriodicGrid(
                      isPersian: isPersian,
                      elements: elements,
                      visibleNumbers: visibleElements
                          .map((element) => element.atomicNumber)
                          .toSet(),
                      selectedAtomicNumber: _selectedAtomicNumber,
                      transformationController: _tableTransformation,
                      onSelect: (element) => _selectElement(
                        element,
                        openSheet: isPhone,
                        allElements: elements,
                      ),
                      onZoomIn: () => _zoomTable(1.18),
                      onZoomOut: () => _zoomTable(0.85),
                      onReset: _resetTableView,
                    ),
                  if (comparisonElements.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    ComparisonPanel(
                      isPersian: isPersian,
                      elements: comparisonElements,
                      onRemove: (element) => _toggleComparison(element),
                      onClear: () => setState(_comparisonNumbers.clear),
                    ),
                  ],
                  if (!isPhone && selected != null) ...[
                    const SizedBox(height: 18),
                    ElementDetails(
                      element: selected,
                      isPersian: isPersian,
                      isCompared: _comparisonNumbers.contains(selected.atomicNumber),
                      onToggleCompare: () => _toggleComparison(selected),
                      onPrevious: selected.atomicNumber > 1
                          ? () => _selectElement(
                                _findElement(elements, selected!.atomicNumber - 1)!,
                                allElements: elements,
                              )
                          : null,
                      onNext: selected.atomicNumber < 118
                          ? () => _selectElement(
                                _findElement(elements, selected!.atomicNumber + 1)!,
                                allElements: elements,
                              )
                          : null,
                    ),
                  ],
                  const SizedBox(height: 14),
                  DataNote(isPersian: isPersian),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _selectElement(
    ChemicalElement element, {
    bool openSheet = false,
    required List<ChemicalElement> allElements,
  }) {
    setState(() => _selectedAtomicNumber = element.atomicNumber);
    if (openSheet) {
      _showElementSheet(element, allElements);
    }
  }

  void _showElementSheet(
    ChemicalElement element,
    List<ChemicalElement> allElements,
  ) {
    final index = element.atomicNumber - 1;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.86,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
          child: ElementDetails(
            element: element,
            isPersian: widget.isPersian,
            isCompared: _comparisonNumbers.contains(element.atomicNumber),
            onToggleCompare: () {
              _toggleComparison(element);
              Navigator.of(sheetContext).pop();
            },
            onPrevious: index > 0
                ? () {
                    Navigator.of(sheetContext).pop();
                    _selectElement(
                      allElements[index - 1],
                      openSheet: true,
                      allElements: allElements,
                    );
                  }
                : null,
            onNext: index < allElements.length - 1
                ? () {
                    Navigator.of(sheetContext).pop();
                    _selectElement(
                      allElements[index + 1],
                      openSheet: true,
                      allElements: allElements,
                    );
                  }
                : null,
          ),
        ),
      ),
    );
  }

  void _toggleComparison(ChemicalElement element) {
    if (_comparisonNumbers.contains(element.atomicNumber)) {
      setState(() => _comparisonNumbers.remove(element.atomicNumber));
      return;
    }
    if (_comparisonNumbers.length >= 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isPersian
                ? 'برای مقایسه حداکثر ۴ عنصر انتخاب می‌شود.'
                : 'You can compare up to four elements at a time.',
          ),
        ),
      );
      return;
    }
    setState(() => _comparisonNumbers.add(element.atomicNumber));
  }

  void _zoomTable(double factor) {
    final matrix = _tableTransformation.value.clone();
    final currentScale = matrix.getMaxScaleOnAxis();
    final targetScale = (currentScale * factor).clamp(0.65, 2.5);
    final actualFactor = targetScale / currentScale;
    matrix.scale(actualFactor);
    _tableTransformation.value = matrix;
  }

  void _resetTableView() {
    _tableTransformation.value = Matrix4.identity();
  }

  void _showComparisonDialog(
    List<ChemicalElement> elements,
    bool isPersian,
  ) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => FractionallySizedBox(
        heightFactor: 0.82,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ComparisonPanel(
            isPersian: isPersian,
            elements: elements,
            onRemove: (element) {
              _toggleComparison(element);
              Navigator.of(sheetContext).pop();
            },
            onClear: () {
              setState(_comparisonNumbers.clear);
              Navigator.of(sheetContext).pop();
            },
          ),
        ),
      ),
    );
  }
}

ChemicalElement? _findElement(List<ChemicalElement> elements, int? number) {
  if (number == null) return null;
  for (final element in elements) {
    if (element.atomicNumber == number) return element;
  }
  return null;
}

