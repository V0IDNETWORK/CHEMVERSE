import 'package:material_ui/material_ui.dart';

import '../domain/element.dart';
import '../domain/ion_electron_calculator.dart';

class IonElectronCalculatorCard extends StatefulWidget {
  const IonElectronCalculatorCard({
    required this.element,
    required this.isPersian,
    super.key,
  });

  final ChemicalElement element;
  final bool isPersian;

  @override
  State<IonElectronCalculatorCard> createState() =>
      _IonElectronCalculatorCardState();
}

class _IonElectronCalculatorCardState extends State<IonElectronCalculatorCard> {
  int _charge = 1;

  @override
  Widget build(BuildContext context) {
    final result = IonElectronResult.calculate(widget.element, _charge);
    final isPersian = widget.isPersian;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isPersian ? 'بار یون فرضی' : 'Hypothetical ion charge',
            style: Theme.of(context).textTheme.labelMedium,
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<int>(
            value: _charge,
            decoration: InputDecoration(
              isDense: true,
              labelText: isPersian ? 'بار الکتریکی' : 'Electric charge',
              border: const OutlineInputBorder(),
            ),
            items: [
              for (var charge = -3; charge <= 3; charge++)
                DropdownMenuItem<int>(
                  value: charge,
                  child: Text(_chargeLabel(charge)),
                ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _charge = value);
            },
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isPersian ? 'گونهٔ محاسباتی' : 'Calculated species',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).hintColor,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        result.symbol,
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      isPersian ? 'تعداد الکترون' : 'Electron count',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: Theme.of(context).hintColor,
                          ),
                    ),
                    Text(
                      '${result.electronCount}',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isPersian
                ? 'این ابزار فقط رابطهٔ تعداد الکترون = عدد اتمی − بار را محاسبه می‌کند؛ وجود، پایداری یا رایج‌بودن این یون را تأیید نمی‌کند. شعاع یونی و آرایش الکترونی یون در دادهٔ فعلی موجود نیست.'
                : 'This tool only calculates electrons = atomic number − charge. It does not establish that this ion exists, is stable, or is common. Ionic radii and ion electron configurations are not included in the current dataset.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).hintColor,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }

  String _chargeLabel(int charge) {
    if (charge == 0) return '0';
    return '${charge > 0 ? '+' : '−'}${charge.abs()}';
  }
}
