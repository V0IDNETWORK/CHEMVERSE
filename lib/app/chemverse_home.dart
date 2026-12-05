import 'package:material_ui/material_ui.dart';

import '../core/theme/chemverse_theme.dart';
import '../features/assistant/presentation/chemistry_assistant_screen.dart';
import '../features/calculators/presentation/scientific_tools_screen.dart';
import '../features/laboratory/presentation/advanced_laboratory_screen.dart';
import '../features/periodic_table/presentation/periodic_table_screen.dart';
import '../l10n/app_localizations.dart';
import 'screens/about_screen.dart';
import 'screens/dashboard_screen.dart';

enum _HomeMenuAction { locale, theme }

class ChemverseHome extends StatefulWidget {
  const ChemverseHome({
    required this.isPersian,
    required this.isDark,
    required this.onToggleLocale,
    required this.onToggleTheme,
    super.key,
  });

  final bool isPersian;
  final bool isDark;
  final VoidCallback onToggleLocale;
  final VoidCallback onToggleTheme;

  @override
  State<ChemverseHome> createState() => _ChemverseHomeState();
}

class _ChemverseHomeState extends State<ChemverseHome> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final labels = [
      localization.home,
      localization.periodicTable,
      localization.tools,
      localization.laboratory,
      localization.about,
    ];
    final compactLabels = widget.isPersian
        ? const ['خانه', 'جدول', 'ابزار', 'آزمایشگاه', 'درباره']
        : const ['Home', 'Periodic', 'Tools', 'Lab', 'About'];
    final pages = <Widget>[
      DashboardScreen(
        isPersian: widget.isPersian,
        onNavigate: _navigate,
        onToggleLocale: widget.onToggleLocale,
        onToggleTheme: widget.onToggleTheme,
      ),
      PeriodicTableScreen(isPersian: widget.isPersian),
      ScientificToolsScreen(isPersian: widget.isPersian),
      AdvancedLaboratoryScreen(isPersian: widget.isPersian),
      AboutScreen(isPersian: widget.isPersian),
    ];
    final screenWidth = MediaQuery.sizeOf(context).width;
    final wide = screenWidth >= 920;
    final compact = screenWidth < 390;

    return Directionality(
      textDirection: widget.isPersian ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: compact ? 8 : 22,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: compact ? 30 : 34,
                height: compact ? 30 : 34,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(11),
                  gradient: const LinearGradient(
                    colors: [ChemverseTheme.cyan, ChemverseTheme.violet],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: const Icon(Icons.science_rounded, color: Color(0xFF06111E), size: 21),
              ),
              SizedBox(width: compact ? 7 : 11),
              Text(
                'CHEMVERSE',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  letterSpacing: compact ? 0.7 : 1.2,
                  fontSize: compact ? 14 : 16,
                ),
              ),
              if (MediaQuery.sizeOf(context).width >= 390) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: ChemverseTheme.cyan.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text('BETA 0.9.0', style: TextStyle(fontSize: 9, color: ChemverseTheme.cyan, letterSpacing: 1)),
                ),
              ],
            ],
          ),
          actions: [
            IconButton(
              tooltip: localization.assistantTitle,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => ChemistryAssistantScreen(
                    onToggleLocale: widget.onToggleLocale,
                    onToggleTheme: widget.onToggleTheme,
                  ),
                ),
              ),
              icon: const Icon(Icons.auto_awesome_rounded),
            ),
            if (compact)
              PopupMenuButton<_HomeMenuAction>(
                tooltip: localization.moreOptions,
                onSelected: (action) {
                  switch (action) {
                    case _HomeMenuAction.locale:
                      widget.onToggleLocale();
                      break;
                    case _HomeMenuAction.theme:
                      widget.onToggleTheme();
                      break;
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _HomeMenuAction.locale,
                    child: Text(widget.isPersian
                        ? localization.switchToEnglish
                        : localization.switchToPersian),
                  ),
                  PopupMenuItem(
                    value: _HomeMenuAction.theme,
                    child: Text(widget.isDark
                        ? localization.switchToLightTheme
                        : localization.switchToDarkTheme),
                  ),
                ],
              )
            else ...[
              IconButton(
                tooltip: widget.isPersian
                    ? localization.switchToEnglish
                    : localization.switchToPersian,
                onPressed: widget.onToggleLocale,
                icon: const Icon(Icons.translate_rounded),
              ),
              IconButton(
                tooltip: widget.isDark
                    ? localization.switchToLightTheme
                    : localization.switchToDarkTheme,
                onPressed: widget.onToggleTheme,
                icon: Icon(widget.isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
              ),
            ],
            SizedBox(width: compact ? 4 : 12),
          ],
        ),
        body: Row(
          children: [
            if (wide)
              NavigationRail(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _navigate,
                labelType: NavigationRailLabelType.all,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                destinations: _destinations(labels),
              ),
            if (wide) const VerticalDivider(width: 1),
            Expanded(child: IndexedStack(index: _selectedIndex, children: pages)),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _navigate,
                destinations: [
                  NavigationDestination(icon: const Icon(Icons.grid_view_rounded), label: compactLabels[0]),
                  NavigationDestination(icon: const Icon(Icons.apps_rounded), label: compactLabels[1]),
                  NavigationDestination(icon: const Icon(Icons.calculate_rounded), label: compactLabels[2]),
                  NavigationDestination(icon: const Icon(Icons.science_outlined), label: compactLabels[3]),
                  NavigationDestination(icon: const Icon(Icons.info_outline_rounded), label: compactLabels[4]),
                ],
              ),
      ),
    );
  }

  List<NavigationRailDestination> _destinations(List<String> labels) => [
        NavigationRailDestination(icon: const Icon(Icons.grid_view_rounded), label: Text(labels[0])),
        NavigationRailDestination(icon: const Icon(Icons.apps_rounded), label: Text(labels[1])),
        NavigationRailDestination(icon: const Icon(Icons.calculate_rounded), label: Text(labels[2])),
        NavigationRailDestination(icon: const Icon(Icons.science_outlined), label: Text(labels[3])),
        NavigationRailDestination(icon: const Icon(Icons.info_outline_rounded), label: Text(labels[4])),
      ];

  void _navigate(int index) => setState(() => _selectedIndex = index);
}
