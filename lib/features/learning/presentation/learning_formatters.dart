/// Presentation-only helpers shared by Persian and English learning screens.
String learningDigits(Object value, {required bool isPersian}) {
  final latin = value.toString();
  if (!isPersian) return latin;

  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  return latin.replaceAllMapped(RegExp(r'\d'), (match) {
    return persianDigits[int.parse(match.group(0)!)];
  });
}
