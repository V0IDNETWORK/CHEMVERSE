import 'element.dart';

class IonElectronResult {
  const IonElectronResult({
    required this.atomicNumber,
    required this.charge,
    required this.electronCount,
    required this.symbol,
  });

  final int atomicNumber;
  final int charge;
  final int electronCount;
  final String symbol;

  static IonElectronResult calculate(ChemicalElement element, int charge) {
    if (charge.abs() > 3) {
      throw ArgumentError.value(charge, 'charge', 'Supported charge range is -3 to +3.');
    }
    final electrons = element.atomicNumber - charge;
    if (electrons < 0) {
      throw ArgumentError.value(charge, 'charge', 'Electron count cannot be negative.');
    }
    return IonElectronResult(
      atomicNumber: element.atomicNumber,
      charge: charge,
      electronCount: electrons,
      symbol: '${element.symbol}${_chargeSuffix(charge)}',
    );
  }

  static String _chargeSuffix(int charge) {
    if (charge == 0) return '';
    final superscriptDigits = <String, String>{
      '1': '¹',
      '2': '²',
      '3': '³',
    };
    final magnitude = charge.abs();
    final sign = charge > 0 ? '⁺' : '⁻';
    return '${magnitude == 1 ? '' : superscriptDigits['$magnitude']}$sign';
  }
}
