import 'assistant_models.dart';

class ChemistryKnowledgeEntry {
  const ChemistryKnowledgeEntry({
    required this.id,
    required this.aliasesEn,
    required this.aliasesFa,
    required this.titleEn,
    required this.titleFa,
    required this.summaryEn,
    required this.summaryFa,
    required this.steps,
    this.notesEn = const [],
    this.notesFa = const [],
    this.sources = const [],
  });

  final String id;
  final List<String> aliasesEn;
  final List<String> aliasesFa;
  final String titleEn;
  final String titleFa;
  final String summaryEn;
  final String summaryFa;
  final List<AssistantStep> steps;
  final List<String> notesEn;
  final List<String> notesFa;
  final List<AssistantSource> sources;

  bool matches(String normalizedQuery) {
    return aliasesEn.any(normalizedQuery.contains) ||
        aliasesFa.any(normalizedQuery.contains);
  }

  ChemistryAssistantReply toReply() => ChemistryAssistantReply(
        kind: AssistantReplyKind.explanation,
        titleEn: titleEn,
        titleFa: titleFa,
        summaryEn: summaryEn,
        summaryFa: summaryFa,
        steps: steps,
        notesEn: notesEn,
        notesFa: notesFa,
        sources: sources,
      );
}

/// A small, reviewed offline glossary. It intentionally answers only concepts
/// represented here; unknown scientific claims are not generated or guessed.
class ChemistryKnowledgeBase {
  ChemistryKnowledgeBase._();

  static const _goldBook = AssistantSource(
    labelEn: 'IUPAC Gold Book',
    labelFa: 'کتاب طلایی IUPAC',
    url: 'https://goldbook.iupac.org/',
  );
  static const _codata = AssistantSource(
    labelEn: 'NIST — Fundamental Physical Constants',
    labelFa: 'NIST — ثابت‌های بنیادی فیزیکی',
    url: 'https://physics.nist.gov/cuu/Constants/',
  );
  static const _webbook = AssistantSource(
    labelEn: 'NIST Chemistry WebBook',
    labelFa: 'کتاب وب شیمی NIST',
    url: 'https://webbook.nist.gov/chemistry/',
  );

  static const List<ChemistryKnowledgeEntry> entries = [
    ChemistryKnowledgeEntry(
      id: 'mole',
      aliasesEn: ['mole', 'amount of substance', 'avogadro constant'],
      aliasesFa: ['مول', 'عدد آووگادرو', 'مقدار ماده'],
      titleEn: 'The mole and amount of substance',
      titleFa: 'مول و مقدار ماده',
      summaryEn: 'The mole is the SI unit for amount of substance. One mole contains exactly 6.02214076 × 10²³ specified elementary entities.',
      summaryFa: 'مول یکای SI برای مقدار ماده است. یک مول دقیقاً شامل 6.02214076 × 10²³ موجودیت بنیادیِ مشخص‌شده است.',
      steps: [
        AssistantStep(
          titleEn: 'Particle count',
          titleFa: 'تعداد ذرات',
          bodyEn: 'For a known amount n, multiply by the Avogadro constant to obtain the number of entities.',
          bodyFa: 'برای مقدار مادهٔ n، آن را در ثابت آووگادرو ضرب کن تا تعداد موجودیت‌ها به‌دست آید.',
          formula: 'N = n × Nₐ',
        ),
        AssistantStep(
          titleEn: 'Mass conversion',
          titleFa: 'تبدیل جرم',
          bodyEn: 'Use the molar mass M of the substance to convert between mass and amount of substance.',
          bodyFa: 'برای تبدیل جرم و مقدار ماده از جرم مولی M ماده استفاده کن.',
          formula: 'n = m / M',
        ),
      ],
      sources: [_goldBook, _codata],
    ),
    ChemistryKnowledgeEntry(
      id: 'molarity',
      aliasesEn: ['molarity', 'molar concentration', 'concentration'],
      aliasesFa: ['مولاریته', 'غلظت مولی', 'غلظت'],
      titleEn: 'Molar concentration (molarity)',
      titleFa: 'غلظت مولی (مولاریته)',
      summaryEn: 'Molar concentration is the amount of dissolved substance divided by the final volume of solution. Its common unit is mol·L⁻¹.',
      summaryFa: 'غلظت مولی از تقسیم مقدار مادهٔ حل‌شونده بر حجم نهایی محلول به‌دست می‌آید. یکای رایج آن mol·L⁻¹ است.',
      steps: [
        AssistantStep(
          titleEn: 'Identify amount and volume',
          titleFa: 'تعیین مقدار ماده و حجم',
          bodyEn: 'Convert the amount to moles and the final solution volume to litres.',
          bodyFa: 'مقدار ماده را به مول و حجم نهایی محلول را به لیتر تبدیل کن.',
        ),
        AssistantStep(
          titleEn: 'Calculate concentration',
          titleFa: 'محاسبهٔ غلظت',
          bodyEn: 'Divide the number of moles by the final solution volume.',
          bodyFa: 'تعداد مول را بر حجم نهایی محلول تقسیم کن.',
          formula: 'c = n / V',
        ),
      ],
      notesEn: ['Do not use solvent volume in place of final solution volume.'],
      notesFa: ['حجم حلال را به‌جای حجم نهایی محلول قرار نده.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'stoichiometry',
      aliasesEn: ['stoichiometry', 'limiting reagent', 'limiting reactant', 'theoretical yield'],
      aliasesFa: ['استوکیومتری', 'واکنش دهنده محدودکننده', 'واکنش‌دهندهٔ محدودکننده', 'بازده نظری'],
      titleEn: 'Stoichiometry and limiting reagent',
      titleFa: 'استوکیومتری و واکنش‌دهندهٔ محدودکننده',
      summaryEn: 'Stoichiometry uses the balanced chemical equation to relate reactant and product amounts through mole ratios.',
      summaryFa: 'استوکیومتری با استفاده از معادلهٔ موازنه‌شده، مقدار واکنش‌دهنده‌ها و فرآورده‌ها را از طریق نسبت مولی به هم مرتبط می‌کند.',
      steps: [
        AssistantStep(
          titleEn: 'Balance the equation',
          titleFa: 'موازنهٔ معادله',
          bodyEn: 'Use the smallest whole-number coefficients that conserve every element and total charge.',
          bodyFa: 'ضرایب صحیحِ کمینه‌ای را پیدا کن که تعداد همهٔ اتم‌ها و بار کل را حفظ کنند.',
        ),
        AssistantStep(
          titleEn: 'Convert to moles',
          titleFa: 'تبدیل به مول',
          bodyEn: 'Convert each supplied reactant quantity to moles using its molar mass, solution concentration, or gas relation as appropriate.',
          bodyFa: 'مقدار هر واکنش‌دهنده را با جرم مولی، غلظت محلول یا رابطهٔ گازها به مول تبدیل کن.',
        ),
        AssistantStep(
          titleEn: 'Find the limiting reagent',
          titleFa: 'یافتن واکنش‌دهندهٔ محدودکننده',
          bodyEn: 'Compare available moles divided by their stoichiometric coefficients. The smallest ratio limits the reaction extent.',
          bodyFa: 'مول موجود هر واکنش‌دهنده را بر ضریب استوکیومتری آن تقسیم کن؛ کوچک‌ترین نسبت، واکنش را محدود می‌کند.',
          formula: 'ξₘₐₓ = min(nᵢ / νᵢ)',
        ),
      ],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'ph',
      aliasesEn: ['ph', 'pH scale', 'acidity', 'basicity'],
      aliasesFa: ['پی اچ', 'اسیدیته', 'بازی بودن', 'مقیاس پی اچ'],
      titleEn: 'pH and acidity',
      titleFa: 'pH و اسیدیته',
      summaryEn: 'In the ideal dilute-solution treatment, pH is the negative base-10 logarithm of hydrogen-ion activity; introductory calculations often approximate activity by concentration.',
      summaryFa: 'در مدل محلول رقیق ایده‌آل، pH منفی لگاریتم پایهٔ ۱۰ فعالیت یون هیدروژن است؛ در محاسبات مقدماتی معمولاً فعالیت با غلظت تقریب زده می‌شود.',
      steps: [
        AssistantStep(
          titleEn: 'Understand the definition',
          titleFa: 'درک تعریف',
          bodyEn: 'The rigorous definition uses activity, not concentration. The concentration approximation is most suitable for sufficiently dilute solutions.',
          bodyFa: 'تعریف دقیق از فعالیت استفاده می‌کند، نه غلظت. تقریب غلظت برای محلول‌های به‌اندازهٔ کافی رقیق مناسب‌تر است.',
          formula: 'pH = −log₁₀(aH⁺)',
        ),
        AssistantStep(
          titleEn: 'At 25 °C',
          titleFa: 'در دمای ۲۵ درجهٔ سلسیوس',
          bodyEn: 'For dilute aqueous solutions, pH + pOH is approximately 14 when the activity product of water is represented by its 25 °C value.',
          bodyFa: 'برای محلول‌های آبی رقیق، در دمای ۲۵ درجهٔ سلسیوس و با فرض متداول، مجموع pH و pOH تقریباً ۱۴ است.',
          formula: 'pH + pOH ≈ 14',
        ),
      ],
      notesEn: ['Concentrated solutions, non-aqueous solvents, and temperature changes require additional treatment.'],
      notesFa: ['محلول‌های غلیظ، حلال‌های غیرآبی و تغییر دما به مدل دقیق‌تری نیاز دارند.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'redox',
      aliasesEn: ['redox', 'oxidation reduction', 'oxidation number'],
      aliasesFa: ['اکسایش کاهش', 'اکسایش-کاهش', 'عدد اکسایش', 'ردوکس'],
      titleEn: 'Oxidation–reduction (redox)',
      titleFa: 'واکنش‌های اکسایش–کاهش',
      summaryEn: 'A redox reaction involves electron transfer or, more generally, a change in oxidation states. Oxidation increases oxidation state; reduction decreases it.',
      summaryFa: 'واکنش اکسایش–کاهش با انتقال الکترون یا به‌طور کلی تغییر عدد اکسایش همراه است. در اکسایش عدد اکسایش افزایش و در کاهش عدد اکسایش کاهش می‌یابد.',
      steps: [
        AssistantStep(
          titleEn: 'Track oxidation states',
          titleFa: 'ردیابی عددهای اکسایش',
          bodyEn: 'Assign oxidation states using consistent rules, then identify which species is oxidized and which is reduced.',
          bodyFa: 'عددهای اکسایش را با قواعد سازگار تعیین کن و سپس گونهٔ اکسیدشونده و کاهش‌یابنده را مشخص کن.',
        ),
        AssistantStep(
          titleEn: 'Identify electron roles',
          titleFa: 'شناسایی نقش الکترون‌ها',
          bodyEn: 'The reducing agent is oxidized; the oxidizing agent is reduced.',
          bodyFa: 'عامل کاهنده اکسید می‌شود و عامل اکسنده کاهش می‌یابد.',
        ),
      ],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'electronegativity',
      aliasesEn: ['electronegativity', 'pauling scale'],
      aliasesFa: ['الکترونگاتیوی', 'الکترونگاتیویته', 'مقیاس پاولینگ'],
      titleEn: 'Electronegativity',
      titleFa: 'الکترونگاتیوی',
      summaryEn: 'Electronegativity describes the tendency of an atom in a chemical bond to attract shared electron density. Values depend on the chosen scale, such as Pauling.',
      summaryFa: 'الکترونگاتیوی تمایل یک اتم در پیوند شیمیایی برای جذب چگالی الکترونی مشترک را توصیف می‌کند. مقدار آن به مقیاس انتخابی، مانند مقیاس پاولینگ، وابسته است.',
      steps: [
        AssistantStep(
          titleEn: 'Compare on one scale',
          titleFa: 'مقایسه در یک مقیاس',
          bodyEn: 'Only compare values reported on the same electronegativity scale.',
          bodyFa: 'فقط مقادیری را با هم مقایسه کن که در یک مقیاس الکترونگاتیوی گزارش شده‌اند.',
        ),
        AssistantStep(
          titleEn: 'Use trends carefully',
          titleFa: 'استفادهٔ محتاطانه از روندها',
          bodyEn: 'Electronegativity generally increases across a period and decreases down a group, with exceptions and scale-dependent details.',
          bodyFa: 'الکترونگاتیوی به‌طور کلی در یک دوره افزایش و در یک گروه از بالا به پایین کاهش می‌یابد؛ البته استثناها و جزئیات وابسته به مقیاس وجود دارند.',
        ),
      ],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'ideal-gas',
      aliasesEn: ['ideal gas', 'ideal gas law', 'gas equation'],
      aliasesFa: ['گاز ایده آل', 'گاز ایده‌آل', 'قانون گازها', 'معادله گاز'],
      titleEn: 'Ideal gas law',
      titleFa: 'قانون گاز ایده‌آل',
      summaryEn: 'The ideal gas model relates pressure, volume, amount of substance, and absolute temperature. Real gases deviate when intermolecular effects and molecular volume become important.',
      summaryFa: 'مدل گاز ایده‌آل فشار، حجم، مقدار ماده و دمای مطلق را به هم مرتبط می‌کند. گازهای واقعی در شرایطی که اثر نیروهای بین‌مولکولی و حجم مولکول‌ها مهم شود، از این مدل فاصله می‌گیرند.',
      steps: [
        AssistantStep(
          titleEn: 'Use consistent units',
          titleFa: 'استفاده از یکاهای سازگار',
          bodyEn: 'With R = 8.314462618 kPa·L·mol⁻¹·K⁻¹, use pressure in kPa, volume in litres, amount in moles, and temperature in kelvin.',
          bodyFa: 'با R = 8.314462618 kPa·L·mol⁻¹·K⁻¹، فشار را بر حسب kPa، حجم را بر حسب لیتر، مقدار ماده را بر حسب مول و دما را بر حسب کلوین وارد کن.',
          formula: 'PV = nRT',
        ),
      ],
      notesEn: ['This model is an approximation; check whether the gas is sufficiently dilute for the conditions.'],
      notesFa: ['این مدل تقریبی است؛ بررسی کن که گاز در شرایط موردنظر به‌اندازهٔ کافی رقیق باشد.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'equilibrium',
      aliasesEn: ['chemical equilibrium', 'equilibrium constant', 'le chatelier'],
      aliasesFa: ['تعادل شیمیایی', 'ثابت تعادل', 'اصل لوشاتلیه'],
      titleEn: 'Chemical equilibrium',
      titleFa: 'تعادل شیمیایی',
      summaryEn: 'At dynamic equilibrium, forward and reverse reaction rates are equal. Concentrations remain constant in time, but reactions continue microscopically.',
      summaryFa: 'در تعادل پویا، سرعت واکنش رفت و برگشت برابر است. غلظت‌ها با زمان ثابت می‌مانند، اما واکنش‌ها در مقیاس میکروسکوپی ادامه دارند.',
      steps: [
        AssistantStep(
          titleEn: 'Write the equilibrium expression',
          titleFa: 'نوشتن عبارت تعادل',
          bodyEn: 'For aA + bB ⇌ cC + dD, build K from activities (or concentration approximations) with stoichiometric exponents.',
          bodyFa: 'برای واکنش aA + bB ⇌ cC + dD، عبارت K را از فعالیت‌ها (یا تقریب غلظت) با توان‌های استوکیومتری بساز.',
          formula: 'K = a(C)^c a(D)^d / [a(A)^a a(B)^b]',
        ),
        AssistantStep(
          titleEn: 'Compare Q with K',
          titleFa: 'مقایسهٔ Q و K',
          bodyEn: 'Q < K indicates net forward progress; Q > K indicates net reverse progress; Q = K indicates equilibrium.',
          bodyFa: 'اگر Q < K باشد پیشرفت خالص به سمت رفت، اگر Q > K باشد پیشرفت خالص به سمت برگشت و اگر Q = K باشد سامانه در تعادل است.',
        ),
      ],
      sources: [_goldBook, _webbook],
    ),
    ChemistryKnowledgeEntry(
      id: 'spectroscopy',
      aliasesEn: ['spectroscopy', 'emission spectrum', 'absorption spectrum', 'photon energy'],
      aliasesFa: ['طیف سنجی', 'طیف‌سنجی', 'طیف نشری', 'طیف جذبی', 'انرژی فوتون'],
      titleEn: 'Spectroscopy and photons',
      titleFa: 'طیف‌سنجی و فوتون‌ها',
      summaryEn: 'Spectroscopy studies how matter interacts with electromagnetic radiation. Emission records radiation released by a system; absorption records radiation removed from an incident beam.',
      summaryFa: 'طیف‌سنجی برهم‌کنش ماده با تابش الکترومغناطیسی را بررسی می‌کند. طیف نشری تابش گسیل‌شده و طیف جذبی تابش جذب‌شده از پرتو فرودی را ثبت می‌کند.',
      steps: [
        AssistantStep(
          titleEn: 'Connect wavelength and frequency',
          titleFa: 'ارتباط طول موج و بسامد',
          bodyEn: 'For electromagnetic radiation in vacuum, wavelength and frequency are inversely proportional.',
          bodyFa: 'برای تابش الکترومغناطیسی در خلأ، طول موج و بسامد با هم نسبت وارون دارند.',
          formula: 'c = λν',
        ),
        AssistantStep(
          titleEn: 'Calculate photon energy',
          titleFa: 'محاسبهٔ انرژی فوتون',
          bodyEn: 'Photon energy is proportional to frequency and inversely proportional to wavelength in vacuum.',
          bodyFa: 'انرژی فوتون با بسامد نسبت مستقیم و با طول موج در خلأ نسبت وارون دارد.',
          formula: 'E = hν = hc / λ',
        ),
      ],
      notesEn: ['A line list is not a complete spectrum under every temperature, pressure, or excitation condition.'],
      notesFa: ['فهرست خطوط طیفی، طیف کامل در همهٔ دماها، فشارها یا شرایط برانگیزش نیست.'],
      sources: [_goldBook, _codata],
    ),
    ChemistryKnowledgeEntry(
      id: 'vsepr',
      aliasesEn: ['vsepr', 'molecular geometry', 'electron pair repulsion'],
      aliasesFa: ['وی اس ای پی آر', 'هندسه مولکولی', 'دافعه جفت الکترون', 'هندسه مولکول'],
      titleEn: 'VSEPR and molecular geometry',
      titleFa: 'VSEPR و هندسهٔ مولکولی',
      summaryEn: 'The valence-shell electron-pair repulsion model estimates molecular shape by arranging electron domains around a central atom to reduce repulsions. It is a qualitative model, not a quantum-mechanical calculation.',
      summaryFa: 'مدل دافعهٔ جفت الکترون لایهٔ ظرفیت، شکل مولکول را با آرایش ناحیه‌های الکترونی پیرامون اتم مرکزی و کاهش دافعه تخمین می‌زند. این مدل کیفی است و محاسبهٔ مکانیک کوانتومی محسوب نمی‌شود.',
      steps: [
        AssistantStep(
          titleEn: 'Count electron domains',
          titleFa: 'شمارش ناحیه‌های الکترونی',
          bodyEn: 'Count bonding regions and lone pairs around the central atom. A single, double, or triple bond is treated as one domain in the basic model.',
          bodyFa: 'ناحیه‌های پیوندی و جفت‌های ناپیوندی اتم مرکزی را بشمار. در مدل پایه، پیوند یگانه، دوگانه یا سه‌گانه هرکدام یک ناحیه محسوب می‌شوند.',
        ),
        AssistantStep(
          titleEn: 'Separate electron geometry from molecular shape',
          titleFa: 'تفکیک هندسهٔ الکترونی از شکل مولکولی',
          bodyEn: 'Electron geometry includes lone pairs; molecular shape describes the positions of atoms only. Lone pairs often compress adjacent bond angles.',
          bodyFa: 'هندسهٔ الکترونی جفت‌های ناپیوندی را هم دربرمی‌گیرد؛ شکل مولکولی فقط جایگاه اتم‌ها را توصیف می‌کند. جفت‌های ناپیوندی معمولاً زاویه‌های پیوند مجاور را کاهش می‌دهند.',
        ),
      ],
      notesEn: ['VSEPR is most useful for qualitative introductory predictions. It does not provide exact bond angles for every molecule.'],
      notesFa: ['VSEPR برای پیش‌بینی کیفی در آموزش مقدماتی مفید است و زاویهٔ دقیق پیوند را برای همهٔ مولکول‌ها تعیین نمی‌کند.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'calorimetry',
      aliasesEn: ['calorimetry', 'heat capacity', 'specific heat capacity', 'heat equation'],
      aliasesFa: ['گرماسنجی', 'گرمای ویژه', 'ظرفیت گرمایی ویژه', 'معادله گرما'],
      titleEn: 'Calorimetry and specific heat capacity',
      titleFa: 'گرماسنجی و ظرفیت گرمایی ویژه',
      summaryEn: 'In a simple constant-specific-heat model, heat transfer is q = mcΔT. The sign follows the chosen system convention: positive q means heat enters the sample, while negative q means heat leaves it.',
      summaryFa: 'در مدل ساده با گرمای ویژهٔ ثابت، گرمای مبادله‌شده از رابطهٔ q = mcΔT به‌دست می‌آید. علامت از قرارداد سامانه پیروی می‌کند: q مثبت یعنی گرما وارد نمونه و q منفی یعنی گرما از نمونه خارج می‌شود.',
      steps: [
        AssistantStep(
          titleEn: 'Identify the sample properties',
          titleFa: 'مشخص‌کردن خواص نمونه',
          bodyEn: 'Use sample mass, a specific heat capacity appropriate to the material and temperature interval, and the sample temperature change.',
          bodyFa: 'جرم نمونه، گرمای ویژهٔ متناسب با ماده و بازهٔ دمایی، و تغییر دمای نمونه را مشخص کن.',
        ),
        AssistantStep(
          titleEn: 'Apply the constant-c model',
          titleFa: 'اعمال مدل گرمای ویژهٔ ثابت',
          bodyEn: 'Multiply mass by specific heat and temperature change after converting to consistent units.',
          bodyFa: 'پس از تبدیل یکاها به مقادیر سازگار، جرم را در گرمای ویژه و تغییر دما ضرب کن.',
          formula: 'q = mcΔT',
        ),
      ],
      notesEn: ['This simplified equation does not include phase changes, heat loss, calorimeter heat capacity, or temperature-dependent specific heat.'],
      notesFa: ['این رابطهٔ ساده تغییر فاز، اتلاف گرما، ظرفیت گرمایی خود کالریمتر یا وابستگی گرمای ویژه به دما را لحاظ نمی‌کند.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'beer-lambert',
      aliasesEn: ['beer lambert', 'beer-lambert law', 'absorbance', 'molar absorptivity'],
      aliasesFa: ['قانون بیر لامبرت', 'قانون بیر–لامبرت', 'جذب نوری', 'ضریب جذب مولی'],
      titleEn: 'Beer–Lambert law',
      titleFa: 'قانون بیر–لامبرت',
      summaryEn: 'For a homogeneous absorbing sample under suitable optical conditions, absorbance is proportional to path length and concentration. Absorbance is logarithmic in the ratio of incident to transmitted radiant power.',
      summaryFa: 'برای نمونهٔ همگنِ جاذب در شرایط نوری مناسب، جذب با طول مسیر و غلظت متناسب است. جذب از نسبت لگاریتمی توان تابشی فرودی به عبوری تعریف می‌شود.',
      steps: [
        AssistantStep(
          titleEn: 'Absorbance definition',
          titleFa: 'تعریف جذب',
          bodyEn: 'A is the base-10 logarithm of incident intensity divided by transmitted intensity.',
          bodyFa: 'A لگاریتم پایهٔ ۱۰ نسبت شدت فرودی به شدت عبوری است.',
          formula: 'A = log₁₀(I₀ / I)',
        ),
        AssistantStep(
          titleEn: 'Concentration relationship',
          titleFa: 'رابطه با غلظت',
          bodyEn: 'With ε in L·mol⁻¹·cm⁻¹, path length l in cm, and concentration c in mol·L⁻¹, absorbance is dimensionless.',
          bodyFa: 'با ε بر حسب L·mol⁻¹·cm⁻¹، طول مسیر l بر حسب cm و غلظت c بر حسب mol·L⁻¹، جذب بی‌بُعد است.',
          formula: 'A = εlc',
        ),
      ],
      notesEn: ['Linearity can fail through chemical equilibria, high concentrations, polychromatic radiation, stray light, scattering, or instrumental effects.'],
      notesFa: ['تعامل‌های شیمیایی، غلظت بالا، تابش چندفام، نور سرگردان، پراکندگی یا اثرهای دستگاهی می‌توانند خطی‌بودن را نقض کنند.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'gibbs-energy',
      aliasesEn: ['gibbs free energy', 'free energy', 'spontaneity', 'reaction gibbs energy'],
      aliasesFa: ['انرژی آزاد گیبس', 'انرژی آزاد', 'خودبه خودی بودن واکنش', 'انرژی گیبس واکنش'],
      titleEn: 'Gibbs free energy',
      titleFa: 'انرژی آزاد گیبس',
      summaryEn: 'Gibbs energy is a thermodynamic state function. For a change at constant temperature and pressure, ΔG = ΔH − TΔS. Its sign indicates thermodynamic driving direction under the stated conditions, not reaction speed.',
      summaryFa: 'انرژی گیبس تابع حالت ترمودینامیکی است. برای تغییری در دما و فشار ثابت، ΔG = ΔH − TΔS. علامت آن جهت پیشروی ترمودینامیکی را در شرایط اعلام‌شده نشان می‌دهد، نه سرعت واکنش را.',
      steps: [
        AssistantStep(
          titleEn: 'Relate enthalpy and entropy',
          titleFa: 'ارتباط آنتالپی و آنتروپی',
          bodyEn: 'At constant temperature and pressure, combine the enthalpy and entropy changes.',
          bodyFa: 'در دما و فشار ثابت، تغییرات آنتالپی و آنتروپی را با هم ترکیب کن.',
          formula: 'ΔG = ΔH − TΔS',
        ),
        AssistantStep(
          titleEn: 'Interpret carefully',
          titleFa: 'تفسیر با دقت',
          bodyEn: 'ΔG < 0 indicates a thermodynamically favorable forward change under the specified conditions; ΔG = 0 at equilibrium. It says nothing by itself about kinetics.',
          bodyFa: 'ΔG < 0 نشان‌دهندهٔ پیشروی مطلوب ترمودینامیکی در شرایط مشخص است؛ در تعادل ΔG = 0. این کمیت به‌تنهایی دربارهٔ سینتیک چیزی نمی‌گوید.',
        ),
      ],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'chemical-kinetics',
      aliasesEn: ['chemical kinetics', 'reaction rate', 'rate law', 'arrhenius equation', 'activation energy'],
      aliasesFa: ['سینتیک شیمیایی', 'سرعت واکنش', 'قانون سرعت', 'معادله آرنیوس', 'انرژی فعال سازی'],
      titleEn: 'Chemical kinetics and rate laws',
      titleFa: 'سینتیک شیمیایی و قانون سرعت',
      summaryEn: 'Chemical kinetics studies reaction rates and mechanisms. A rate law is established experimentally for a reaction; its exponents must not generally be copied from the stoichiometric coefficients of an overall equation.',
      summaryFa: 'سینتیک شیمیایی سرعت و سازوکار واکنش‌ها را بررسی می‌کند. قانون سرعت برای یک واکنش به‌صورت تجربی تعیین می‌شود و توان‌های آن را معمولاً نمی‌توان از ضرایب استوکیومتری معادلهٔ کلی برداشت کرد.',
      steps: [
        AssistantStep(
          titleEn: 'Use an experimental rate law',
          titleFa: 'استفاده از قانون سرعت تجربی',
          bodyEn: 'Determine reaction orders from experiments unless the mechanism and elementary-step status justify a direct molecularity interpretation.',
          bodyFa: 'مرتبه‌های واکنش را از آزمایش تعیین کن، مگر آنکه سازوکار و ابتدایی‌بودن گام واکنش تفسیر مستقیم مولکولی را توجیه کند.',
          formula: 'rate = k[A]ᵐ[B]ⁿ',
        ),
        AssistantStep(
          titleEn: 'Temperature dependence',
          titleFa: 'وابستگی به دما',
          bodyEn: 'The Arrhenius model describes a common temperature dependence of a rate constant.',
          bodyFa: 'مدل آرنیوس یکی از وابستگی‌های رایج ثابت سرعت به دما را توصیف می‌کند.',
          formula: 'k = A exp(−Eₐ / RT)',
        ),
      ],
      notesEn: ['A catalyst changes the reaction pathway and rate but does not change the equilibrium constant at a fixed temperature.'],
      notesFa: ['کاتالیزگر مسیر و سرعت واکنش را تغییر می‌دهد، اما در دمای ثابت ثابت تعادل را تغییر نمی‌دهد.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'titration',
      aliasesEn: ['titration', 'equivalence point', 'end point', 'acid base titration'],
      aliasesFa: ['تیتر کردن', 'تیتراسیون', 'نقطه هم ارزی', 'نقطه پایانی', 'تیتراسیون اسید باز'],
      titleEn: 'Titration and equivalence point',
      titleFa: 'تیتراسیون و نقطهٔ هم‌ارزی',
      summaryEn: 'Titration determines an analyte amount by reacting it with a solution of known concentration. The equivalence point is defined by reaction stoichiometry; the observed endpoint is an experimental signal and may differ slightly.',
      summaryFa: 'تیتراسیون مقدار آنالیت را با واکنش‌دادن آن با محلولی با غلظت معلوم تعیین می‌کند. نقطهٔ هم‌ارزی بر اساس استوکیومتری واکنش تعریف می‌شود؛ نقطهٔ پایانی یک نشانهٔ تجربی است و ممکن است اندکی تفاوت داشته باشد.',
      steps: [
        AssistantStep(
          titleEn: 'Write the balanced reaction',
          titleFa: 'نوشتن واکنش موازنه‌شده',
          bodyEn: 'Use the stoichiometric coefficients to relate titrant and analyte amounts at equivalence.',
          bodyFa: 'در نقطهٔ هم‌ارزی، از ضرایب استوکیومتری برای ارتباط مقدار تیترکننده و آنالیت استفاده کن.',
        ),
        AssistantStep(
          titleEn: 'Distinguish endpoint from equivalence',
          titleFa: 'تفکیک نقطهٔ پایانی و هم‌ارزی',
          bodyEn: 'An indicator or instrument detects an endpoint; method selection and calibration help limit endpoint error.',
          bodyFa: 'شناساگر یا دستگاه نقطهٔ پایانی را تشخیص می‌دهد؛ انتخاب روش و کالیبراسیون به کاهش خطای نقطهٔ پایانی کمک می‌کند.',
        ),
      ],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'buffer',
      aliasesEn: ['buffer solution', 'buffer capacity', 'buffer pH'],
      aliasesFa: ['محلول بافر', 'ظرفیت بافری', 'بافر'],
      titleEn: 'Buffer solutions',
      titleFa: 'محلول‌های بافر',
      summaryEn: 'A buffer resists a pH change when limited acid or base is added, commonly through a weak acid and its conjugate base or a weak base and its conjugate acid.',
      summaryFa: 'بافر در برابر تغییر pH هنگام افزودن مقدار محدودی اسید یا باز مقاومت می‌کند؛ معمولاً از اسید ضعیف و باز مزدوج آن یا باز ضعیف و اسید مزدوج آن تشکیل می‌شود.',
      steps: [
        AssistantStep(
          titleEn: 'Use the conjugate pair',
          titleFa: 'استفاده از زوج مزدوج',
          bodyEn: 'A buffer requires appreciable amounts of both members of a conjugate acid–base pair.',
          bodyFa: 'بافر به مقدار قابل‌توجهی از هر دو عضو یک زوج اسید–باز مزدوج نیاز دارد.',
        ),
        AssistantStep(
          titleEn: 'Estimate buffer pH',
          titleFa: 'برآورد pH بافر',
          bodyEn: 'For an ideal dilute buffer, the Henderson–Hasselbalch relation is a useful approximation.',
          bodyFa: 'برای بافر رقیق ایده‌آل، رابطهٔ هندرسون–هاسلبالخ تقریب مفیدی است.',
          formula: 'pH = pKa + log₁₀([A⁻]/[HA])',
        ),
      ],
      notesEn: ['The approximation uses concentrations in place of activities and is less reliable for concentrated or strongly non-ideal solutions.'],
      notesFa: ['این تقریب به‌جای فعالیت از غلظت استفاده می‌کند و برای محلول‌های غلیظ یا به‌شدت ناایده‌آل اطمینان کمتری دارد.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'dilution',
      aliasesEn: ['dilution', 'dilute a solution', 'dilution equation'],
      aliasesFa: ['رقیق سازی', 'رقیق‌سازی', 'رقیق کردن'],
      titleEn: 'Solution dilution',
      titleFa: 'رقیق‌سازی محلول',
      summaryEn: 'For an ideal dilution with no solute loss or reaction, the amount of solute is conserved while the final solution volume increases and concentration decreases.',
      summaryFa: 'در رقیق‌سازی ایده‌آل و بدون اتلاف یا واکنش مادهٔ حل‌شونده، مقدار ماده ثابت می‌ماند؛ حجم نهایی محلول افزایش و غلظت کاهش می‌یابد.',
      steps: [
        AssistantStep(
          titleEn: 'Use conservation of solute',
          titleFa: 'استفاده از پایستگی مادهٔ حل‌شونده',
          bodyEn: 'The initial and final amounts of solute are equal.',
          bodyFa: 'مقدار مادهٔ حل‌شونده پیش و پس از رقیق‌سازی برابر است.',
          formula: 'C₁V₁ = C₂V₂',
        ),
        AssistantStep(
          titleEn: 'Keep units consistent',
          titleFa: 'یکاها را سازگار نگه دار',
          bodyEn: 'Use the same concentration units and the same volume units on both sides of the equation.',
          bodyFa: 'در دو طرف معادله از یکای یکسان برای غلظت و یکای یکسان برای حجم استفاده کن.',
        ),
      ],
      notesEn: ['The equation assumes the amount of solute is conserved. Volume contraction or expansion on mixing does not justify treating solvent-addition volume as exactly V₂ − V₁.'],
      notesFa: ['این رابطه فرض می‌کند مقدار مادهٔ حل‌شونده ثابت است. انقباض یا انبساط حجمی هنگام اختلاط اجازه نمی‌دهد حجم حلال افزوده‌شده را دقیقاً برابر V₂ − V₁ بگیریم.'],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'empirical-formula',
      aliasesEn: ['empirical formula', 'simplest formula', 'molecular formula'],
      aliasesFa: ['فرمول تجربی', 'فرمول ساده', 'فرمول مولکولی'],
      titleEn: 'Empirical and molecular formulas',
      titleFa: 'فرمول تجربی و فرمول مولکولی',
      summaryEn: 'An empirical formula gives the simplest whole-number ratio of atoms. A molecular formula gives the actual atom counts in a molecule and is an integer multiple of the empirical formula when the compound is molecular.',
      summaryFa: 'فرمول تجربی ساده‌ترین نسبت عدد صحیح اتم‌ها را نشان می‌دهد. فرمول مولکولی تعداد واقعی اتم‌ها در مولکول را بیان می‌کند و برای ترکیب‌های مولکولی مضرب صحیحی از فرمول تجربی است.',
      steps: [
        AssistantStep(
          titleEn: 'Find the empirical ratio',
          titleFa: 'یافتن نسبت تجربی',
          bodyEn: 'Convert each element mass to amount of substance, divide by the smallest mole amount, and reduce to small whole numbers.',
          bodyFa: 'جرم هر عنصر را به مقدار ماده تبدیل کن، بر کمترین مقدار مولی تقسیم کن و نسبت را به اعداد صحیح کوچک کاهش بده.',
        ),
        AssistantStep(
          titleEn: 'Do not confuse the two formulas',
          titleFa: 'این دو فرمول را اشتباه نگیر',
          bodyEn: 'A molar mass or molecular-mass measurement is needed to determine the molecular-formula multiplier.',
          bodyFa: 'برای تعیین ضریب فرمول مولکولی به اندازه‌گیری جرم مولی یا جرم مولکولی نیاز است.',
        ),
      ],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'mass-composition',
      aliasesEn: ['percent composition', 'mass composition', 'mass fraction'],
      aliasesFa: ['درصد ترکیب', 'درصد جرمی', 'کسر جرمی'],
      titleEn: 'Mass percent composition',
      titleFa: 'درصد ترکیب جرمی',
      summaryEn: 'Mass percent composition reports the fraction of a compound’s total mass contributed by each element. It is calculated from the formula and the selected atomic-weight values.',
      summaryFa: 'درصد ترکیب جرمی سهم هر عنصر از جرم کل ترکیب را گزارش می‌کند. این مقدار از روی فرمول و وزن‌های اتمی انتخاب‌شده محاسبه می‌شود.',
      steps: [
        AssistantStep(
          titleEn: 'Calculate the formula mass',
          titleFa: 'محاسبهٔ جرم فرمولی',
          bodyEn: 'Sum the atomic-weight contribution of every atom in the formula.',
          bodyFa: 'سهم وزن اتمی همهٔ اتم‌های موجود در فرمول را جمع کن.',
        ),
        AssistantStep(
          titleEn: 'Calculate each element share',
          titleFa: 'محاسبهٔ سهم هر عنصر',
          bodyEn: 'Divide the total mass contribution of an element by the formula mass, then multiply by 100%.',
          bodyFa: 'سهم جرمی کل هر عنصر را بر جرم فرمولی تقسیم و در ۱۰۰٪ ضرب کن.',
          formula: '% element = (element mass contribution / formula mass) × 100%',
        ),
      ],
      sources: [_goldBook],
    ),
    ChemistryKnowledgeEntry(
      id: 'bonding',
      aliasesEn: ['chemical bond', 'ionic bond', 'covalent bond', 'bond polarity'],
      aliasesFa: ['پیوند شیمیایی', 'پیوند یونی', 'پیوند کووالانسی', 'قطبیت پیوند'],
      titleEn: 'Chemical bonding',
      titleFa: 'پیوند شیمیایی',
      summaryEn: 'Ionic and covalent bonding are useful models for describing chemical interactions. Many real bonds have mixed ionic and covalent character.',
      summaryFa: 'پیوند یونی و کووالانسی مدل‌هایی کاربردی برای توصیف برهم‌کنش‌های شیمیایی هستند. بسیاری از پیوندهای واقعی هر دو ویژگی یونی و کووالانسی را دارند.',
      steps: [
        AssistantStep(
          titleEn: 'Ionic model',
          titleFa: 'مدل یونی',
          bodyEn: 'The ionic model emphasizes electrostatic attraction between oppositely charged ions.',
          bodyFa: 'مدل یونی بر جاذبهٔ الکترواستاتیکی میان یون‌های با بار مخالف تأکید می‌کند.',
        ),
        AssistantStep(
          titleEn: 'Covalent model',
          titleFa: 'مدل کووالانسی',
          bodyEn: 'The covalent model emphasizes shared electron density between bonded atoms.',
          bodyFa: 'مدل کووالانسی بر چگالی الکترونی مشترک میان اتم‌های پیوندخورده تأکید می‌کند.',
        ),
      ],
      sources: [_goldBook],
    ),
  ];

  static ChemistryKnowledgeEntry? find(String normalizedQuery) {
    for (final entry in entries) {
      if (entry.matches(normalizedQuery)) return entry;
    }
    return null;
  }
}
