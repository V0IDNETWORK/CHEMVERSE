import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/chemverse_theme.dart';
import '../../core/widgets/section_heading.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({required this.isPersian, super.key});

  final bool isPersian;

  static const String _repositoryUrl = 'https://github.com/V0IDNETWORK';

  Future<void> _copy(BuildContext context, String value) async {
    try {
      await Clipboard.setData(ClipboardData(text: value));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isPersian ? 'کپی شد' : 'Copied to clipboard'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPersian ? 'کپی‌کردن متن ممکن نشد.' : 'Could not copy the text.',
          ),
        ),
      );
    }
  }

  Future<void> _openLink(BuildContext context, String value) async {
    try {
      final opened = await launchUrl(
        Uri.parse(value),
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isPersian ? 'باز کردن پیوند ممکن نشد.' : 'Could not open the link.',
            ),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPersian ? 'باز کردن پیوند ممکن نشد.' : 'Could not open the link.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final fa = isPersian;
    final sources = <_SourceReference>[
      _SourceReference(
        title: 'CIAAW · Standard Atomic Weights 2024',
        detail: fa
            ? 'وزن اتمی استاندارد، بازه‌ها و عدم‌قطعیت‌ها'
            : 'Standard atomic weights, intervals, and uncertainties',
        url: 'https://ciaaw.org/abridged-atomic-weights.htm',
      ),
      _SourceReference(
        title: 'IUPAC · Periodic Table of the Elements',
        detail: fa
            ? 'مرجع رسمی جدول تناوبی عناصر'
            : 'Authoritative periodic-table reference',
        url: 'https://iupac.org/what-we-do/periodic-table-of-elements/',
      ),
      _SourceReference(
        title: 'PubChem · PUG REST',
        detail: fa
            ? 'رابط جست‌وجو و دریافت اطلاعات ترکیبات'
            : 'Compound search and reference-data interface',
        url: 'https://pubchem.ncbi.nlm.nih.gov/docs/pug-rest',
      ),
      _SourceReference(
        title: 'NIST · Atomic Spectra Database',
        detail: fa
            ? 'خطوط طیفی اتمی و ترازهای انرژی'
            : 'Atomic spectral lines and energy levels',
        url: 'https://www.nist.gov/pml/atomic-spectra-database',
      ),
      _SourceReference(
        title: 'CODATA · Fundamental Physical Constants',
        detail: fa
            ? 'ثابت‌های بنیادی فیزیکی برای محاسبات علمی'
            : 'Fundamental constants used in scientific calculations',
        url: 'https://physics.nist.gov/cuu/Constants/',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeading(
                title: fa ? 'دربارهٔ CHEMVERSE' : 'About CHEMVERSE',
                subtitle: fa
                    ? 'یک میزکار علمی برای کاوش، محاسبه و یادگیری شیمی'
                    : 'A scientific workspace to explore, calculate, and learn chemistry',
              ),
              const SizedBox(height: 18),
              _ProjectHero(isPersian: fa),
              const SizedBox(height: 16),
              _CreatorCard(
                isPersian: fa,
                onOpenRepository: () => _openLink(context, _repositoryUrl),
                onCopy: () => _copy(context, _repositoryUrl),
              ),
              const SizedBox(height: 18),
              SectionHeading(
                title: fa ? 'دربارهٔ محصول' : 'Product mission',
                subtitle: fa
                    ? 'علم دقیق، تجربهٔ ساده و عملکرد سبک روی موبایل'
                    : 'Scientific rigor, clear interaction, and lightweight mobile performance',
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fa
                            ? 'CHEMVERSE برای تبدیل دستگاه شما به یک محیط یکپارچهٔ شیمی طراحی شده است: جدول تناوبی، موتورهای محاسباتی قطعی، ابزارهای آزمایشگاهی، ساختارهای مولکولی دوبعدی و منابع آموزشی.'
                            : 'CHEMVERSE is designed as an integrated chemistry workspace: a periodic table, deterministic calculation engines, laboratory tools, lightweight 2D molecular structures, and scientific learning resources.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _FeaturePill(label: fa ? 'فارسی و انگلیسی' : 'Persian & English'),
                          _FeaturePill(label: fa ? 'RTL و LTR' : 'RTL & LTR'),
                          _FeaturePill(label: fa ? 'حالت روشن و تاریک' : 'Light & dark themes'),
                          _FeaturePill(label: fa ? 'گرافیک دوبعدی سبک' : 'Lightweight 2D graphics'),
                          _FeaturePill(label: fa ? 'محاسبات آفلاین' : 'Offline calculations'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SectionHeading(
                title: fa ? 'منابع علمی' : 'Scientific references',
                subtitle: fa
                    ? 'پیوند مستقیم به منابع داده و مراجع علمی'
                    : 'Direct links to source datasets and scientific references',
              ),
              const SizedBox(height: 10),
              for (final source in sources)
                _SourceTile(
                  source: source,
                  onTap: () => _openLink(context, source.url),
                ),
              const SizedBox(height: 14),
              _Disclaimer(isPersian: fa),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'CHEMVERSE  ·  v0.9.0',
                  textDirection: TextDirection.ltr,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).hintColor,
                        letterSpacing: 1.1,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectHero extends StatelessWidget {
  const _ProjectHero({required this.isPersian});

  final bool isPersian;

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [Color(0xFF14243A), Color(0xFF11182D), Color(0xFF292044)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: ChemverseTheme.cyan.withValues(alpha: 0.24)),
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  colors: [ChemverseTheme.cyan, ChemverseTheme.violet],
                ),
              ),
              child: const Icon(
                Icons.science_rounded,
                color: Color(0xFF06111E),
                size: 31,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CHEMVERSE',
                    textDirection: TextDirection.ltr,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    isPersian
                        ? 'آزمایشگاه شیمی، در یک فضای هوشمند و سبک'
                        : 'A smart, lightweight chemistry workspace',
                    style: const TextStyle(
                      color: Color(0xFFC2CDE0),
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _CreatorCard extends StatelessWidget {
  const _CreatorCard({
    required this.isPersian,
    required this.onOpenRepository,
    required this.onCopy,
  });

  final bool isPersian;
  final VoidCallback onOpenRepository;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: ChemverseTheme.violet.withValues(alpha: 0.13),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: ChemverseTheme.violet,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isPersian ? 'سازندهٔ پروژه' : 'Project creator',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                color: Theme.of(context).hintColor,
                              ),
                        ),
                        const SizedBox(height: 3),
                        const SelectableText(
                          'Iliya Yousfvand',
                          textDirection: TextDirection.ltr,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _CreditRow(
                label: isPersian ? 'شناسهٔ توسعه‌دهنده' : 'Developer identity',
                value: 'ilianothing',
              ),
              _CreditRow(
                label: isPersian ? 'سازمان / هویت پروژه' : 'Organization / project identity',
                value: 'V0IDNETWORK',
              ),
              _CreditRow(
                label: isPersian ? 'مجوز پروژه' : 'Project license',
                value: isPersian ? 'هنوز انتخاب نشده' : 'Not selected yet',
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 9,
                runSpacing: 9,
                children: [
                  FilledButton.icon(
                    onPressed: onOpenRepository,
                    icon: const Icon(Icons.code_rounded, size: 18),
                    label: Text(isPersian ? 'مخزن GitHub' : 'GitHub repository'),
                    style: FilledButton.styleFrom(
                      backgroundColor: ChemverseTheme.cyan,
                      foregroundColor: const Color(0xFF06111E),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: onCopy,
                    icon: const Icon(Icons.copy_rounded, size: 17),
                    label: Text(isPersian ? 'کپی نشانی' : 'Copy repository URL'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const SelectableText(
                'https://github.com/V0IDNETWORK',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  color: ChemverseTheme.cyan,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
}

class _CreditRow extends StatelessWidget {
  const _CreditRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final labelWidget = Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).hintColor,
                  ),
            );
            final valueWidget = SelectableText(
              value,
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            );
            if (constraints.maxWidth < 430) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [labelWidget, const SizedBox(height: 3), valueWidget],
              );
            }
            return Row(
              children: [
                Expanded(child: labelWidget),
                const SizedBox(width: 12),
                valueWidget,
              ],
            );
          },
        ),
      );
}

class _SourceReference {
  const _SourceReference({
    required this.title,
    required this.detail,
    required this.url,
  });

  final String title;
  final String detail;
  final String url;
}

class _SourceTile extends StatelessWidget {
  const _SourceTile({required this.source, required this.onTap});

  final _SourceReference source;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                const Icon(Icons.menu_book_rounded, color: ChemverseTheme.cyan),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        source.title,
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        source.detail,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).hintColor,
                            ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        source.url,
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          color: ChemverseTheme.cyan,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.open_in_new_rounded, size: 17, color: Theme.of(context).hintColor),
              ],
            ),
          ),
        ),
      );
}

class _FeaturePill extends StatelessWidget {
  const _FeaturePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
          ),
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
        ),
      );
}

class _Disclaimer extends StatelessWidget {
  const _Disclaimer({required this.isPersian});

  final bool isPersian;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded, color: ChemverseTheme.cyan),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isPersian
                    ? 'CHEMVERSE وابسته به IUPAC، NIST، CIAAW یا PubChem نیست و از سوی آن‌ها تأیید یا گواهی نشده است. نام این سازمان‌ها فقط برای ارجاع علمی و معرفی منابع داده آمده است. اطلاعات علمی هر ماژول باید همراه با منبع و محدودیت‌های محاسباتی خود بررسی شود.'
                    : 'CHEMVERSE is not affiliated with, certified by, or officially endorsed by IUPAC, NIST, CIAAW, or PubChem. These organizations are referenced as scientific data sources only. Scientific outputs should be interpreted with each module’s cited sources and model limitations.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).hintColor,
                      height: 1.6,
                    ),
              ),
            ),
          ],
        ),
      );
}
