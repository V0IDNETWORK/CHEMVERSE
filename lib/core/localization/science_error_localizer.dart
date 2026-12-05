import '../../features/calculators/domain/chemical_formula_parser.dart';
import '../../features/calculators/domain/molar_mass_calculator.dart';
import '../../features/equation_balancer/domain/equation_balancer.dart';

/// Keeps domain-layer exceptions language-neutral while presenting a useful
/// localized message at the Flutter boundary.
String localizedScienceError(Object error, {required bool isPersian}) {
  if (!isPersian) return error.toString();

  if (error is ElementMassUnavailableException) {
    return 'وزن اتمی استاندارد برای عنصر ${error.symbol} در داده‌های CIAAW موجود نیست. برای محاسبهٔ دقیق، ایزوتوپ مشخصی انتخاب کنید.';
  }
  if (error is FormulaParseException) {
    final message = error.message.toLowerCase();
    late final String detail;
    if (message.contains('unknown element symbol')) {
      detail = 'نماد یک عنصر ناشناخته است.';
    } else if (message.contains('missing closing bracket')) {
      detail = 'یکی از پرانتزها یا کروشه‌ها بسته نشده است.';
    } else if (message.contains('unexpected closing bracket')) {
      detail = 'پرانتز یا کروشهٔ اضافی یا ناسازگار وجود دارد.';
    } else if (message.contains('count must be positive')) {
      detail = 'تعداد اتم‌ها یا گروه‌ها باید عدد صحیح مثبت باشد.';
    } else if (message.contains('hydrate')) {
      detail = 'بخش آب‌پوش یا ضریب آن نامعتبر است.';
    } else if (message.contains('empty')) {
      detail = 'فرمول یا یکی از بخش‌های آن خالی است.';
    } else {
      detail = 'ساختار فرمول شیمیایی معتبر نیست.';
    }
    final position = error.position;
    return position == null ? detail : '$detail محل خطا: نویسهٔ ${position + 1}.';
  }
  if (error is EquationBalanceException) {
    final message = error.message.toLowerCase();
    if (message.contains('arrow')) return 'پیکان واکنش پیدا نشد. از →، ->، ⇌ یا = استفاده کنید.';
    if (message.contains('both reactants')) return 'هر دو سمت واکنش‌دهنده و فرآورده باید وارد شوند.';
    if (message.contains('empty reaction')) return 'یکی از اجزای معادله خالی است.';
    if (message.contains('repeated species')) return 'یک ماده در یک سمت چند بار تکرار شده است؛ ضرایب آن را با هم جمع کنید.';
    if (message.contains('positive integer')) return 'ضرایب ورودی باید اعداد صحیح مثبت باشند.';
    if (message.contains('several independent')) return 'این واکنش جواب‌های مستقل متعددی دارد؛ واکنش را به مراحل مستقل تقسیم کنید.';
    if (message.contains('could not find')) return 'برای این معادله جواب صحیحِ مثبت پیدا نشد؛ فرمول‌ها، بارها و فرآورده‌ها را بررسی کنید.';
    if (message.contains('conservation')) return 'بررسی نهایی بقای اتم‌ها یا بار الکتریکی ناموفق بود.';
    return 'معادلهٔ شیمیایی قابل موازنه نیست. فرمول‌ها و بارها را بررسی کنید.';
  }
  if (error is FormatException) {
    return 'قالب یکی از ورودی‌ها معتبر نیست. از نمادهای شیمیایی و اعداد معتبر استفاده کنید.';
  }
  if (error is ArgumentError) {
    return 'یک یا چند مقدار ورودی نامعتبر است. واحد، بازه و مثبت‌بودن مقادیر را بررسی کنید.';
  }
  if (error is StateError) {
    return 'این محاسبه در وضعیت فعلی قابل انجام نیست.';
  }
  return 'محاسبه انجام نشد. ورودی‌ها و محدودیت‌های علمی این ابزار را بررسی کنید.';
}
