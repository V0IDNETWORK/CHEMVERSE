import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/science_error_localizer.dart';
import '../../core/theme/chemverse_theme.dart';
import '../../core/widgets/section_heading.dart';
import '../../features/learning/presentation/learning_studio_screen.dart';
import '../../features/periodic_table/data/element_providers.dart';
import '../../features/periodic_table/domain/element.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({
    required this.isPersian,
    required this.onNavigate,
    this.onToggleLocale,
    this.onToggleTheme,
    super.key,
  });

  final bool isPersian;
  final ValueChanged<int> onNavigate;
  final VoidCallback? onToggleLocale;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elements = ref.watch(elementsProvider);
    final theme = Theme.of(context);
    final text = isPersian;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 22, 24, 34),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroPanel(isPersian: text, onOpenTable: () => onNavigate(1)),
              const SizedBox(height: 24),
              elements.when(
                loading: () => const LinearProgressIndicator(),
                error: (error, stack) => _ErrorPanel(message: localizedScienceError(error, isPersian: text)),
                data: (data) => _StatsRow(elements: data, isPersian: text),
              ),
              const SizedBox(height: 30),
              SectionHeading(
                title: text ? 'آزمایشگاه علمی شما' : 'Your scientific workspace',
                subtitle: text ? 'ابزارهای اصلی، با محاسبات قطعی و داده‌های قابل ردیابی' : 'Core tools backed by deterministic computation and traceable data',
              ),
              const SizedBox(height: 14),
              LayoutBuilder(builder: (context, constraints) {
                final columns = constraints.maxWidth > 900 ? 3 : (constraints.maxWidth > 560 ? 2 : 1);
                return GridView.count(
                  crossAxisCount: columns,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  // Taller cards on phones prevent the icon, description, and
                  // action line from fighting for a 100px-high tile.
                  childAspectRatio: columns == 1 ? 1.4 : 1.9,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _WorkspaceCard(
                      icon: Icons.apps_rounded,
                      accent: ChemverseTheme.cyan,
                      title: text ? 'جدول تناوبی تعاملی' : 'Interactive periodic table',
                      description: text ? 'کاوش ۱۱۸ عنصر و مشاهدهٔ داده‌های مرجع' : 'Explore 118 elements and their reference data',
                      action: text ? 'باز کردن جدول' : 'Open table',
                      onTap: () => onNavigate(1),
                    ),
                    _WorkspaceCard(
                      icon: Icons.calculate_rounded,
                      accent: ChemverseTheme.violet,
                      title: text ? 'موتور محاسبات شیمی' : 'Chemistry computation engine',
                      description: text ? 'جرم مولی، پارسر فرمول و موازنهٔ دقیق' : 'Molar mass, formula parser, exact equation balancing',
                      action: text ? 'رفتن به ابزارها' : 'Open tools',
                      onTap: () => onNavigate(2),
                    ),
                    _WorkspaceCard(
                      icon: Icons.science_outlined,
                      accent: const Color(0xFF76D6A4),
                      title: text ? 'آزمایشگاه محاسباتی' : 'Computational laboratory',
                      description: text ? 'استوکیومتری، محلول‌ها، گازها، pH و مولکول‌های دوبعدی' : 'Stoichiometry, solutions, gases, pH, and 2D molecules',
                      action: text ? 'ورود به آزمایشگاه' : 'Open laboratory',
                      onTap: () => onNavigate(3),
                    ),
                    _WorkspaceCard(
                      icon: Icons.source_rounded,
                      accent: const Color(0xFFFFC36C),
                      title: text ? 'منشأ داده‌ها' : 'Scientific provenance',
                      description: text ? 'منابع مشخص و نمایش صریح داده‌های ناموجود' : 'Explicit sources and honest handling of missing values',
                      action: text ? 'دربارهٔ پروژه' : 'Project notes',
                      onTap: () => onNavigate(4),
                    ),
                    _WorkspaceCard(
                      icon: Icons.school_rounded,
                      accent: ChemverseTheme.mint,
                      title: text ? 'آکادمی شیمی' : 'Chemistry academy',
                      description: text ? 'آزمون‌های آفلاین و فلش‌کارت ۱۱۸ عنصر' : 'Offline quizzes and flashcards for all 118 elements',
                      action: text ? 'شروع یادگیری' : 'Start learning',
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute<void>(
                          builder: (_) => LearningStudioScreen(
                            onToggleLocale: onToggleLocale,
                            onToggleTheme: onToggleTheme,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 28),
              _FoundationNote(isPersian: text),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroPanel extends StatelessWidget {
  const _HeroPanel({required this.isPersian, required this.onOpenTable});

  final bool isPersian;
  final VoidCallback onOpenTable;

  @override
  Widget build(BuildContext context) {
    final text = isPersian;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = dark ? Colors.white : const Color(0xFF102039);
    final bodyColor = dark ? const Color(0xFFB7C4D9) : const Color(0xFF53627A);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: ChemverseTheme.cyan.withValues(alpha: 0.23)),
        gradient: LinearGradient(
          colors: dark
              ? const [Color(0xFF14243A), Color(0xFF11182D), Color(0xFF201C3B)]
              : const [Color(0xFFE8F8FA), Color(0xFFF0F1FC), Color(0xFFF4F0FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: LayoutBuilder(builder: (context, constraints) {
        final compact = constraints.maxWidth < 620;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.bolt_rounded, color: ChemverseTheme.cyan, size: 17),
                    const SizedBox(width: 7),
                    Text(text ? 'میز کار شیمی' : 'THE CHEMISTRY WORKSPACE', style: const TextStyle(color: ChemverseTheme.cyan, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                  ]),
                  const SizedBox(height: 17),
                  Text(
                    text ? 'از اتم تا واکنش،\nبا دقت علمی.' : 'From atoms to reactions,\nwith scientific rigor.',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(height: 1.18, color: titleColor),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    text ? 'یک هستهٔ آفلاین برای داده‌های عناصر و محاسبات قابل‌اعتماد؛ با معماری آمادهٔ گسترش به آزمایشگاه دیجیتال.' : 'An offline-first foundation for element data and reliable computation, designed to grow into a complete digital laboratory.',
                    style: TextStyle(color: bodyColor, height: 1.6),
                  ),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: onOpenTable,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(text ? 'کاوش جدول تناوبی' : 'Explore periodic table'),
                    style: FilledButton.styleFrom(
                      backgroundColor: ChemverseTheme.cyan,
                      foregroundColor: const Color(0xFF06111E),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
            if (!compact) ...[
              const SizedBox(width: 24),
              const Expanded(flex: 3, child: _AtomArtwork()),
            ],
          ],
        );
      }),
    );
  }
}

class _AtomArtwork extends StatelessWidget {
  const _AtomArtwork();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 210,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(width: 190, height: 190, decoration: BoxDecoration(shape: BoxShape.circle, color: ChemverseTheme.violet.withValues(alpha: 0.07))),
          for (var index = 0; index < 3; index++)
            Transform.rotate(
              angle: index * 1.047,
              child: Container(
                width: 170,
                height: 66,
                decoration: BoxDecoration(
                  border: Border.all(color: index == 1 ? ChemverseTheme.violet.withValues(alpha: 0.72) : ChemverseTheme.cyan.withValues(alpha: 0.68), width: 1.4),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          Container(width: 28, height: 28, decoration: const BoxDecoration(shape: BoxShape.circle, color: ChemverseTheme.cyan, boxShadow: [BoxShadow(color: ChemverseTheme.cyan, blurRadius: 24, spreadRadius: 2)])),
          const Positioned(top: 28, right: 52, child: _OrbitalDot(color: ChemverseTheme.violet)),
          const Positioned(bottom: 24, left: 48, child: _OrbitalDot(color: ChemverseTheme.cyan)),
        ],
      ),
    );
  }
}

class _OrbitalDot extends StatelessWidget {
  const _OrbitalDot({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(width: 11, height: 11, decoration: BoxDecoration(shape: BoxShape.circle, color: color, boxShadow: [BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 12)]));
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.elements, required this.isPersian});
  final List<ChemicalElement> elements;
  final bool isPersian;

  @override
  Widget build(BuildContext context) {
    final noWeight = elements.where((element) => !element.hasStandardAtomicWeight).length;
    return LayoutBuilder(builder: (context, constraints) {
      final columns = constraints.maxWidth > 900 ? 4 : 2;
      return GridView.count(
        crossAxisCount: columns,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: constraints.maxWidth < 420 ? 1.6 : (columns == 2 ? 2.0 : 2.7),
        children: [
          _MetricCard(value: '${elements.length}', label: isPersian ? 'عنصر در مجموعه' : 'Elements in dataset', icon: Icons.scatter_plot_rounded, color: ChemverseTheme.cyan),
          _MetricCard(value: '2', label: isPersian ? 'زبان رابط' : 'Interface languages', icon: Icons.translate_rounded, color: ChemverseTheme.violet),
          _MetricCard(value: isPersian ? 'آفلاین' : 'Offline', label: isPersian ? 'اجرای ابزارهای پایه بدون اینترنت' : 'Core tools run without internet', icon: Icons.offline_bolt_rounded, color: const Color(0xFF76D6A4)),
          _MetricCard(value: '$noWeight', label: isPersian ? 'بدون وزن استاندارد CIAAW' : 'Without CIAAW standard weight', icon: Icons.info_outline_rounded, color: const Color(0xFFFFC36C)),
        ],
      );
    });
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.value, required this.label, required this.icon, required this.color});
  final String value;
  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: [
            Container(width: 38, height: 38, decoration: BoxDecoration(color: color.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)), const SizedBox(height: 2), Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor))])),
          ],
        ),
      ),
    );
  }
}

class _WorkspaceCard extends StatelessWidget {
  const _WorkspaceCard({required this.icon, required this.accent, required this.title, required this.description, required this.action, required this.onTap});
  final IconData icon;
  final Color accent;
  final String title;
  final String description;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Row(children: [Container(width: 42, height: 42, decoration: BoxDecoration(color: accent.withValues(alpha: 0.13), borderRadius: BorderRadius.circular(13)), child: Icon(icon, color: accent)), const Spacer(), Icon(Icons.north_east_rounded, color: Theme.of(context).hintColor, size: 18)]),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text(description, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).hintColor, height: 1.45)),
            const SizedBox(height: 12),
            Text(action, style: TextStyle(color: accent, fontWeight: FontWeight.w700, fontSize: 12)),
          ]),
        ),
      ),
    );
  }
}

class _FoundationNote extends StatelessWidget {
  const _FoundationNote({required this.isPersian});
  final bool isPersian;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).dividerColor)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.verified_outlined, color: ChemverseTheme.cyan),
        const SizedBox(width: 12),
        Expanded(child: Text(isPersian ? 'دادهٔ موجود، دادهٔ گمشده و جرم نمایندهٔ یک ایزوتوپ به‌صورت جداگانه نگهداری می‌شوند. نسخهٔ فعلی، زیرساخت اولیه است و هنوز ادعای تکمیل همهٔ ماژول‌های محصول را ندارد.' : 'Available data, missing data, and representative isotope mass numbers are stored separately. This release is the initial foundation; it does not claim that every product module is complete.', style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6, color: Theme.of(context).hintColor))),
      ]),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message});
  final String message;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(message)));
}
