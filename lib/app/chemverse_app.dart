import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/theme/chemverse_theme.dart';
import '../l10n/app_localizations.dart';
import 'chemverse_home.dart';

class ChemverseApp extends StatefulWidget {
  const ChemverseApp({super.key});

  @override
  State<ChemverseApp> createState() => _ChemverseAppState();
}

class _ChemverseAppState extends State<ChemverseApp> {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  Locale _locale = const Locale('fa');
  ThemeMode _themeMode = ThemeMode.dark;
  bool _settingsReady = false;

  @override
  void initState() {
    super.initState();
    unawaited(_restoreSettings());
  }

  Future<void> _restoreSettings() async {
    try {
      final localeCode = await _preferences.getString('chemverse.locale');
      final themeName = await _preferences.getString('chemverse.theme');
      if (!mounted) return;
      setState(() {
        if (localeCode == 'en' || localeCode == 'fa') {
          _locale = Locale(localeCode!);
        }
        if (themeName == 'light') _themeMode = ThemeMode.light;
        if (themeName == 'dark') _themeMode = ThemeMode.dark;
        _settingsReady = true;
      });
    } catch (_) {
      if (mounted) setState(() => _settingsReady = true);
    }
  }

  void _toggleLocale() {
    final next = _locale.languageCode == 'fa' ? const Locale('en') : const Locale('fa');
    setState(() => _locale = next);
    unawaited(_savePreference('chemverse.locale', next.languageCode));
  }

  void _toggleTheme() {
    final next = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    setState(() => _themeMode = next);
    unawaited(_savePreference('chemverse.theme', next == ThemeMode.dark ? 'dark' : 'light'));
  }

  Future<void> _savePreference(String key, String value) async {
    try {
      await _preferences.setString(key, value);
    } catch (_) {
      // UI preferences are non-critical. Keep the active session usable even
      // when a platform's local preferences service is unavailable.
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CHEMVERSE',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      theme: ChemverseTheme.light(),
      darkTheme: ChemverseTheme.dark(),
      themeMode: _themeMode,
      home: _settingsReady
          ? ChemverseHome(
              isPersian: _locale.languageCode == 'fa',
              isDark: _themeMode == ThemeMode.dark,
              onToggleLocale: _toggleLocale,
              onToggleTheme: _toggleTheme,
            )
          : const _ChemverseLoadingScreen(),
    );
  }
}

class _ChemverseLoadingScreen extends StatelessWidget {
  const _ChemverseLoadingScreen();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  gradient: const LinearGradient(
                    colors: [ChemverseTheme.cyan, ChemverseTheme.violet],
                  ),
                ),
                child: const Icon(
                  Icons.science_rounded,
                  color: Color(0xFF06111E),
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'CHEMVERSE',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2,
                    ),
              ),
              const SizedBox(height: 20),
              const SizedBox(
                width: 110,
                child: LinearProgressIndicator(minHeight: 3),
              ),
            ],
          ),
        ),
      );
}
