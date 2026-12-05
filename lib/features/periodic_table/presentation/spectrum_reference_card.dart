import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SpectrumReferenceCard extends StatelessWidget {
  const SpectrumReferenceCard({required this.isPersian, super.key});
  final bool isPersian;

  static final Uri _nistLinesForm = Uri.parse(
    'https://pml.nist.gov/PhysRefData/ASD/lines_form.html',
  );

  Future<void> _openNist(BuildContext context) async {
    final opened = await launchUrl(
      _nistLinesForm,
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isPersian
                ? 'امکان باز کردن صفحهٔ NIST وجود نداشت.'
                : 'Could not open the NIST page.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isPersian
                  ? 'خطوط طیفیِ تأییدشده برای این عنصر هنوز به مجموعه‌دادهٔ آفلاین برنامه وارد نشده‌اند. هیچ خط یا شدت ساختگی نمایش داده نمی‌شود.'
                  : 'Evaluated spectral lines for this element have not yet been curated into the offline dataset. No synthetic line positions or intensities are shown.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: () => _openNist(context),
                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                label: Text(
                  isPersian
                      ? 'باز کردن پایگاه طیف اتمی NIST'
                      : 'Open NIST Atomic Spectra Database',
                ),
              ),
            ),
          ],
        ),
      );
}
