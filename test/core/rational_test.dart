import 'package:chemverse/core/science/rational.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizes and adds rational values exactly', () {
    final half = Rational.fromInt(1) / Rational.fromInt(2);
    final third = Rational(BigInt.one, BigInt.from(3));
    expect((half + third).toString(), '5/6');
  });

  test('converts decimal source values without binary floating point', () {
    expect(Rational.fromDecimal('15.999').toDecimalString(places: 3), '15.999');
  });

  test('converts an exact rational to double without decimal-string rounding', () {
    final value = Rational.fromDecimal('1.234567890123456789');
    expect(value.toDouble(), closeTo(1.2345678901234567, 1e-15));
    expect(value.toString(), '1234567890123456789/1000000000000000000');
  });

  test('rejects negative display precision', () {
    expect(() => Rational.fromInt(1).toDecimalString(places: -1), throwsArgumentError);
  });
}
