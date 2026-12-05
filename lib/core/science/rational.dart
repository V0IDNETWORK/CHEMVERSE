/// Exact rational arithmetic for stoichiometric linear algebra and decimal data.
/// No binary floating-point operation is used in the balancing path.
class Rational implements Comparable<Rational> {
  Rational(BigInt numerator, [BigInt? denominator])
      : numerator = _normalizedNumerator(numerator, denominator ?? BigInt.one),
        denominator = _normalizedDenominator(numerator, denominator ?? BigInt.one);

  factory Rational.fromInt(int value) => Rational(BigInt.from(value));

  factory Rational.fromDecimal(String value) {
    final normalized = value.trim();
    final match = RegExp(r'^([+-]?)(\d+)(?:\.(\d+))?$').firstMatch(normalized);
    if (match == null) {
      throw FormatException('Invalid decimal value: $value');
    }
    final sign = match.group(1) == '-' ? -1 : 1;
    final whole = match.group(2)!;
    final fraction = match.group(3) ?? '';
    final digits = BigInt.parse('$whole$fraction') * BigInt.from(sign);
    return Rational(digits, BigInt.from(10).pow(fraction.length));
  }

  final BigInt numerator;
  final BigInt denominator;

  static BigInt _gcd(BigInt a, BigInt b) {
    var x = a.abs();
    var y = b.abs();
    while (y != BigInt.zero) {
      final next = x % y;
      x = y;
      y = next;
    }
    return x == BigInt.zero ? BigInt.one : x;
  }

  static BigInt _normalizedNumerator(BigInt n, BigInt d) {
    if (d == BigInt.zero) throw ArgumentError.value(d, 'denominator');
    final sign = d.isNegative ? -BigInt.one : BigInt.one;
    return (n * sign) ~/ _gcd(n, d);
  }

  static BigInt _normalizedDenominator(BigInt n, BigInt d) {
    if (d == BigInt.zero) throw ArgumentError.value(d, 'denominator');
    return (d.abs()) ~/ _gcd(n, d);
  }

  /// Converts the exact fraction to binary floating point only at a numeric boundary.
  /// The rational itself remains unrounded; IEEE-754 precision is then explicit.
  double toDouble() => numerator.toDouble() / denominator.toDouble();

  bool get isZero => numerator == BigInt.zero;
  bool get isPositive => numerator > BigInt.zero;
  bool get isNegative => numerator < BigInt.zero;

  Rational operator +(Rational other) => Rational(
        numerator * other.denominator + other.numerator * denominator,
        denominator * other.denominator,
      );

  Rational operator -(Rational other) => Rational(
        numerator * other.denominator - other.numerator * denominator,
        denominator * other.denominator,
      );

  Rational operator *(Rational other) => Rational(
        numerator * other.numerator,
        denominator * other.denominator,
      );

  Rational operator /(Rational other) {
    if (other.isZero) throw StateError('Division by zero.');
    return Rational(numerator * other.denominator, denominator * other.numerator);
  }

  Rational operator -() => Rational(-numerator, denominator);

  @override
  int compareTo(Rational other) =>
      (numerator * other.denominator).compareTo(other.numerator * denominator);

  String toDecimalString({int places = 6, bool trimTrailingZeros = true}) {
    if (places < 0) throw ArgumentError.value(places, 'places', 'Must be non-negative.');
    final scale = BigInt.from(10).pow(places);
    final scaledNumerator = numerator.abs() * scale;
    var quotient = scaledNumerator ~/ denominator;
    final remainder = scaledNumerator % denominator;
    if (remainder * BigInt.from(2) >= denominator) quotient += BigInt.one;

    final whole = quotient ~/ scale;
    if (places == 0) return '${numerator.isNegative ? '-' : ''}$whole';
    final fractional = (quotient % scale).toString().padLeft(places, '0');
    final trimmed = trimTrailingZeros ? fractional.replaceFirst(RegExp(r'0+$'), '') : fractional;
    if (trimmed.isEmpty) return '${numerator.isNegative ? '-' : ''}$whole';
    return '${numerator.isNegative ? '-' : ''}$whole.$trimmed';
  }

  @override
  String toString() => denominator == BigInt.one
      ? numerator.toString()
      : '$numerator/$denominator';
}
