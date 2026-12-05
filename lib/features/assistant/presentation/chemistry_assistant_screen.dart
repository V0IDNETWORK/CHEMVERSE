import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/foundation.dart' show FlutterError, FlutterErrorDetails;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/chemverse_theme.dart';
import '../../../l10n/app_localizations.dart';
import '../../periodic_table/data/element_providers.dart';
import '../domain/assistant_models.dart';
import '../domain/chemistry_assistant_engine.dart';

enum _AssistantMenuAction { locale, theme, clear }

class ChemistryAssistantScreen extends ConsumerStatefulWidget {
  const ChemistryAssistantScreen({
    required this.onToggleLocale,
    required this.onToggleTheme,
    super.key,
  });

  final VoidCallback onToggleLocale;
  final VoidCallback onToggleTheme;

  @override
  ConsumerState<ChemistryAssistantScreen> createState() =>
      _ChemistryAssistantScreenState();
}

class _ChemistryAssistantScreenState
    extends ConsumerState<ChemistryAssistantScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatEntry> _entries = [];
  ChemistryAssistantEngine? _engine;
  bool _sending = false;

  bool get _isPersian =>
      Localizations.localeOf(context).languageCode == 'fa';

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    final elementsAsync = ref.watch(elementsProvider);
    final isPersian = Localizations.localeOf(context).languageCode == 'fa';
    final compact = MediaQuery.sizeOf(context).width < 430;

    return Directionality(
      textDirection: isPersian ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: compact ? 8 : 16,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(localization.assistantTitle),
              Text(
                localization.assistantSubtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).hintColor,
                      fontWeight: FontWeight.normal,
                    ),
              ),
            ],
          ),
          actions: compact
              ? [
                  PopupMenuButton<_AssistantMenuAction>(
                    tooltip: localization.moreOptions,
                    onSelected: (action) {
                      switch (action) {
                        case _AssistantMenuAction.locale:
                          widget.onToggleLocale();
                          break;
                        case _AssistantMenuAction.theme:
                          widget.onToggleTheme();
                          break;
                        case _AssistantMenuAction.clear:
                          if (_entries.isNotEmpty) unawaited(_confirmClear());
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _AssistantMenuAction.locale,
                        child: Text(isPersian
                            ? localization.switchToEnglish
                            : localization.switchToPersian),
                      ),
                      PopupMenuItem(
                        value: _AssistantMenuAction.theme,
                        child: Text(Theme.of(context).brightness == Brightness.dark
                            ? localization.switchToLightTheme
                            : localization.switchToDarkTheme),
                      ),
                      PopupMenuItem(
                        value: _AssistantMenuAction.clear,
                        enabled: _entries.isNotEmpty,
                        child: Text(localization.assistantClearChat),
                      ),
                    ],
                  ),
                  const SizedBox(width: 4),
                ]
              : [
                  IconButton(
                    tooltip: isPersian
                        ? localization.switchToEnglish
                        : localization.switchToPersian,
                    onPressed: widget.onToggleLocale,
                    icon: const Icon(Icons.translate_rounded),
                  ),
                  IconButton(
                    tooltip: Theme.of(context).brightness == Brightness.dark
                        ? localization.switchToLightTheme
                        : localization.switchToDarkTheme,
                    onPressed: widget.onToggleTheme,
                    icon: Icon(
                      Theme.of(context).brightness == Brightness.dark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                    ),
                  ),
                  IconButton(
                    tooltip: localization.assistantClearChat,
                    onPressed: _entries.isEmpty ? null : _confirmClear,
                    icon: const Icon(Icons.delete_sweep_outlined),
                  ),
                  const SizedBox(width: 4),
                ],
        ),
        body: SafeArea(
          child: elementsAsync.when(
            data: (elements) {
              _engine ??= ChemistryAssistantEngine(elements);
              return _buildConversation(context, localization);
            },
            loading: () => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 14),
                  Text(localization.assistantLoadingData),
                ],
              ),
            ),
            error: (error, stackTrace) => _AssistantLoadError(
              title: localization.assistantDataError,
              retryLabel: localization.assistantRetry,
              onRetry: () => ref.invalidate(elementsProvider),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConversation(
    BuildContext context,
    AppLocalizations localization,
  ) {
    final isPersian = _isPersian;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxWidth = constraints.maxWidth >= 1000 ? 880.0 : 760.0;
              return Center(
                child: SizedBox(
                  width: maxWidth,
                  child: _entries.isEmpty
                      ? _WelcomePanel(
                          localization: localization,
                          isPersian: isPersian,
                          onPrompt: _sendPrompt,
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                          itemCount: _entries.length,
                          itemBuilder: (context, index) => _ChatBubble(
                            entry: _entries[index],
                            isPersian: isPersian,
                            localization: localization,
                          ),
                        ),
                ),
              );
            },
          ),
        ),
        _Composer(
          controller: _inputController,
          localization: localization,
          isPersian: isPersian,
          sending: _sending,
          onSend: _sendCurrent,
        ),
      ],
    );
  }

  void _sendCurrent() {
    _sendPrompt(_inputController.text);
  }

  void _sendPrompt(String rawPrompt) {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty || _sending || _engine == null) return;

    setState(() {
      _sending = true;
      _entries.add(_ChatEntry.user(prompt));
    });
    _inputController.clear();

    // The current assistant is local and deterministic. Yield one frame so
    // the user's message appears immediately before the calculation runs.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final response = _answerSafely(prompt);
      setState(() {
        _entries.add(_ChatEntry.assistant(response));
        _sending = false;
      });
      _scrollToEnd();
    });
    _scrollToEnd();
  }

  ChemistryAssistantReply _answerSafely(String prompt) {
    try {
      return _engine!.answer(prompt);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'CHEMVERSE chemistry assistant',
          context: ErrorDescription('while answering a local chemistry request'),
        ),
      );
      return const ChemistryAssistantReply(
        kind: AssistantReplyKind.error,
        titleEn: 'The calculation could not be completed',
        titleFa: 'محاسبه کامل نشد',
        summaryEn: 'The request exposed an unexpected internal error. No scientific result has been returned; check the input or try a supported calculation format.',
        summaryFa: 'در پردازش درخواست خطای داخلی پیش‌بینی‌نشده رخ داد. هیچ نتیجهٔ علمی ارائه نشده است؛ ورودی را بررسی کن یا از قالب محاسباتی پشتیبانی‌شده استفاده کن.',
      );
    }
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final position = _scrollController.position;
      unawaited(
        _scrollController.animateTo(
          position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        ),
      );
    });
  }

  Future<void> _confirmClear() async {
    final localization = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(localization.assistantClearConfirm),
        content: Text(localization.assistantClearConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(localization.assistantCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(localization.assistantConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      setState(_entries.clear);
    }
  }
}

class _ChatEntry {
  const _ChatEntry._({this.userText, this.reply})
      : assert((userText == null) != (reply == null));

  factory _ChatEntry.user(String text) => _ChatEntry._(userText: text);
  factory _ChatEntry.assistant(ChemistryAssistantReply reply) =>
      _ChatEntry._(reply: reply);

  final String? userText;
  final ChemistryAssistantReply? reply;
  bool get isUser => userText != null;
}

class _WelcomePanel extends StatelessWidget {
  const _WelcomePanel({
    required this.localization,
    required this.isPersian,
    required this.onPrompt,
  });

  final AppLocalizations localization;
  final bool isPersian;
  final ValueChanged<String> onPrompt;

  @override
  Widget build(BuildContext context) {
    final prompts = [
      (localization.assistantExampleMass, 'molar mass H2SO4'),
      (localization.assistantExampleBalance, 'balance H2 + O2 -> H2O'),
      (localization.assistantExamplePh, 'pH strong acid C=0.01'),
      (localization.assistantExampleGas,
          'gas P=101.325 kPa V=22.4 L n=1 mol T=? K'),
      (localization.assistantExampleElement, isPersian ? 'عنصر آهن' : 'element iron'),
      (localization.assistantExampleConcept,
          isPersian ? 'استوکیومتری' : 'explain stoichiometry'),
      (localization.assistantExampleBuffer,
          isPersian ? 'بافر pKa=4.76 باز=0.1 اسید=0.1' : 'buffer pKa=4.76 base=0.1 acid=0.1'),
      (localization.assistantExampleMolarity,
          isPersian ? 'غلظت مولی n=۰٫۵ mol V=۲۵۰ mL' : 'molarity n=0.5 mol V=250 mL'),
      (localization.assistantExampleStoichiometry,
          'stoich H2 + O2 -> H2O; H2=4 g; O2=32 g'),
      (localization.assistantExampleConversion,
          isPersian ? 'تبدیل ۲۵ mL به L' : 'convert 25 mL to L'),
      (localization.assistantExampleAmount,
          isPersian ? 'مول H2O جرم=۳۶ g' : 'moles H2O mass=36 g'),
      (localization.assistantExamplePhoton,
          isPersian ? 'فوتون طول موج=۵۰۰ nm' : 'photon wavelength=500 nm'),
      (localization.assistantExamplePreparation,
          isPersian ? 'تهیه محلول H2SO4 C=۰٫۵ M V=۲۵۰ mL' : 'prepare solution H2SO4 C=0.5 M V=250 mL'),
      (localization.assistantExampleEmpirical,
          isPersian ? 'فرمول تجربی C=۴۰٪ H=۶٫۷٪ O=۵۳٫۳٪' : 'empirical formula C=40% H=6.7% O=53.3%'),
      (localization.assistantExampleComposition,
          isPersian ? 'درصد ترکیب H2O' : 'percent composition H2O'),
      (localization.assistantExampleMolecularFormula,
          isPersian
              ? 'فرمول مولکولی empirical=CH2O M=۱۸۰٫۱۶ g/mol'
              : 'molecular formula empirical=CH2O M=180.16 g/mol'),
      (localization.assistantExampleGibbs,
          isPersian
              ? 'انرژی آزاد گیبس ΔH=-۹۲٫۲ kJ/mol ΔS=-۱۹۸ J/mol/K T=۲۹۸٫۱۵ K'
              : 'gibbs free energy ΔH=-92.2 kJ/mol ΔS=-198 J/mol/K T=298.15 K'),
      (localization.assistantExampleCalorimetry,
          isPersian
              ? 'گرماسنجی m=۱۰۰ g c=۴٫۱۸۴ J/g/K ΔT=۱۰ K'
              : 'calorimetry m=100 g c=4.184 J/g/K deltaT=10 K'),
      (localization.assistantExampleBeerLambert,
          isPersian
              ? 'قانون بیر–لامبرت A=۰٫۵ epsilon=۱۰۰۰ L/mol/cm path=۱ cm concentration=?'
              : 'beer-lambert A=0.5 epsilon=1000 L/mol/cm path=1 cm concentration=?'),
    ];
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(18, 28, 18, 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [ChemverseTheme.cyan, ChemverseTheme.violet],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: ChemverseTheme.cyan.withValues(alpha: 0.2),
                    blurRadius: 30,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: const Icon(
                Icons.science_rounded,
                size: 38,
                color: Color(0xFF06111E),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            localization.assistantWelcomeTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            localization.assistantWelcomeBody,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.hintColor,
              height: 1.7,
            ),
          ),
          const SizedBox(height: 22),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 9,
            runSpacing: 9,
            children: [
              _CapabilityChip(
                icon: Icons.calculate_outlined,
                label: localization.molarMass,
              ),
              _CapabilityChip(
                icon: Icons.balance_rounded,
                label: localization.balanceEquation,
              ),
              _CapabilityChip(
                icon: Icons.science_outlined,
                label: localization.laboratory,
              ),
              _CapabilityChip(
                icon: Icons.menu_book_rounded,
                label: localization.academy,
              ),
            ],
          ),
          const SizedBox(height: 28),
          Text(
            isPersian ? 'برای شروع یکی را انتخاب کن' : 'Try a request',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
            textAlign: isPersian ? TextAlign.right : TextAlign.left,
          ),
          const SizedBox(height: 12),
          ...prompts.map(
            (prompt) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _PromptTile(
                label: prompt.$1,
                onTap: () => onPrompt(prompt.$2),
              ),
            ),
          ),
          const SizedBox(height: 12),
          _DisclaimerCard(text: localization.assistantDisclaimer),
        ],
      ),
    );
  }
}

class _CapabilityChip extends StatelessWidget {
  const _CapabilityChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Chip(
        avatar: Icon(icon, size: 16, color: ChemverseTheme.cyan),
        label: Text(label),
        visualDensity: VisualDensity.compact,
        side: BorderSide(color: Theme.of(context).dividerColor),
        backgroundColor: Theme.of(context).cardColor,
      );
}

class _PromptTile extends StatelessWidget {
  const _PromptTile({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                const Icon(Icons.arrow_outward_rounded,
                    size: 17, color: ChemverseTheme.cyan),
                const SizedBox(width: 11),
                Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right_rounded,
                    color: Theme.of(context).hintColor),
              ],
            ),
          ),
        ),
      );
}

class _DisclaimerCard extends StatelessWidget {
  const _DisclaimerCard({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: ChemverseTheme.amber.withValues(alpha: 0.08),
          border: Border.all(color: ChemverseTheme.amber.withValues(alpha: 0.25)),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded,
                color: ChemverseTheme.amber, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.55),
              ),
            ),
          ],
        ),
      );
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.entry,
    required this.isPersian,
    required this.localization,
  });

  final _ChatEntry entry;
  final bool isPersian;
  final AppLocalizations localization;

  @override
  Widget build(BuildContext context) {
    final isUser = entry.isUser;
    final theme = Theme.of(context);
    final reply = entry.reply;
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width < 560
              ? MediaQuery.sizeOf(context).width * 0.91
              : 680,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: isUser
                ? ChemverseTheme.cyan.withValues(
                    alpha: theme.brightness == Brightness.dark ? 0.13 : 0.10,
                  )
                : theme.cardColor,
            borderRadius: BorderRadius.circular(18).copyWith(
              bottomRight: isUser ? const Radius.circular(5) : null,
              bottomLeft: !isUser ? const Radius.circular(5) : null,
            ),
            border: Border.all(
              color: isUser
                  ? ChemverseTheme.cyan.withValues(alpha: 0.27)
                  : theme.dividerColor,
            ),
          ),
          child: isUser
              ? SelectableText(
                  entry.userText!,
                  textDirection: isPersian ? TextDirection.rtl : TextDirection.ltr,
                  style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
                )
              : _AssistantReplyView(
                  reply: reply!,
                  isPersian: isPersian,
                  localization: localization,
                ),
        ),
      ),
    );
  }
}

class _AssistantReplyView extends StatelessWidget {
  const _AssistantReplyView({
    required this.reply,
    required this.isPersian,
    required this.localization,
  });

  final ChemistryAssistantReply reply;
  final bool isPersian;
  final AppLocalizations localization;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: ChemverseTheme.cyan.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.science_rounded,
                  color: ChemverseTheme.cyan, size: 18),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                reply.title(isPersian),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            _ReplyKindBadge(kind: reply.kind, isPersian: isPersian),
            IconButton(
              tooltip: localization.assistantCopy,
              visualDensity: VisualDensity.compact,
              onPressed: () => _copyReply(context),
              icon: const Icon(Icons.copy_rounded, size: 17),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SelectableText(
          reply.summary(isPersian),
          textDirection: isPersian ? TextDirection.rtl : TextDirection.ltr,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.65,
            fontWeight: reply.kind == AssistantReplyKind.calculation
                ? FontWeight.w700
                : FontWeight.normal,
          ),
        ),
        if (reply.steps.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            localization.assistantSteps,
            style: theme.textTheme.labelLarge?.copyWith(
              color: ChemverseTheme.cyan,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          ...reply.steps.map((step) => _StepTile(step: step, isPersian: isPersian)),
        ],
        if (reply.notes(isPersian).isNotEmpty) ...[
          const SizedBox(height: 13),
          Text(
            localization.assistantNotes,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.hintColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          ...reply.notes(isPersian).map(
            (note) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  '),
                  Expanded(
                    child: Text(
                      note,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        if (reply.sources.isNotEmpty) ...[
          const SizedBox(height: 13),
          Text(
            localization.assistantSources,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.hintColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 5),
          ...reply.sources.map(
            (source) => Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => _openSource(source.url),
                icon: const Icon(Icons.open_in_new_rounded, size: 14),
                label: Text(source.label(isPersian)),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  visualDensity: VisualDensity.compact,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _copyReply(BuildContext context) async {
    final lines = <String>[
      reply.title(isPersian),
      reply.summary(isPersian),
      ...reply.steps.map((step) => [
            step.title(isPersian),
            step.body(isPersian),
            if (step.formula != null) step.formula!,
          ].join('\n')),
      ...reply.notes(isPersian),
    ];
    try {
      await Clipboard.setData(ClipboardData(text: lines.join('\n\n')));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.assistantCopied)),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.assistantCopyFailed)),
      );
    }
  }

  Future<void> _openSource(String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https') return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // A source link is helpful but not required for the offline calculation.
    }
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.isPersian});
  final AssistantStep step;
  final bool isPersian;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor.withValues(alpha: 0.58),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            step.title(isPersian),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            step.body(isPersian),
            style: theme.textTheme.bodySmall?.copyWith(height: 1.55),
          ),
          if (step.formula != null) ...[
            const SizedBox(height: 8),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: ChemverseTheme.cyan.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: SelectableText(
                  step.formula!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReplyKindBadge extends StatelessWidget {
  const _ReplyKindBadge({required this.kind, required this.isPersian});
  final AssistantReplyKind kind;
  final bool isPersian;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (kind) {
      AssistantReplyKind.calculation =>
        (isPersian ? 'محاسبه' : 'CALC', const Color(0xFF48C9A2)),
      AssistantReplyKind.explanation =>
        (isPersian ? 'آموزش' : 'LEARN', ChemverseTheme.cyan),
      AssistantReplyKind.element =>
        (isPersian ? 'عنصر' : 'ELEMENT', ChemverseTheme.violet),
      AssistantReplyKind.clarification =>
        (isPersian ? 'راهنما' : 'GUIDE', const Color(0xFFDAA84D)),
      AssistantReplyKind.unsupported || AssistantReplyKind.error =>
        (isPersian ? 'محدودیت' : 'NOTICE', const Color(0xFFE28B68)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w900,
              letterSpacing: isPersian ? 0 : 0.6,
            ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({
    required this.controller,
    required this.localization,
    required this.isPersian,
    required this.sending,
    required this.onSend,
  });

  final TextEditingController controller;
  final AppLocalizations localization;
  final bool isPersian;
  final bool sending;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.fromLTRB(
        14,
        10,
        14,
        (10 + MediaQuery.viewInsetsOf(context).bottom.clamp(0.0, 12.0)).toDouble(),
      ),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 880),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 4,
                      textDirection:
                          isPersian ? TextDirection.rtl : TextDirection.ltr,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                      decoration: InputDecoration(
                        hintText: localization.assistantInputHint,
                        filled: true,
                        fillColor: theme.cardColor,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: BorderSide(color: theme.dividerColor),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(18),
                          borderSide: const BorderSide(
                            color: ChemverseTheme.cyan,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  SizedBox(
                    height: 50,
                    width: 52,
                    child: FilledButton(
                      onPressed: sending ? null : onSend,
                      style: FilledButton.styleFrom(
                        backgroundColor: ChemverseTheme.cyan,
                        foregroundColor: const Color(0xFF06111E),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: EdgeInsets.zero,
                      ),
                      child: sending
                          ? const SizedBox(
                              width: 19,
                              height: 19,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF06111E),
                              ),
                            )
                          : const Icon(Icons.arrow_upward_rounded),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              Text(
                localization.assistantDisclaimer,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.hintColor,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AssistantLoadError extends StatelessWidget {
  const _AssistantLoadError({
    required this.title,
    required this.retryLabel,
    required this.onRetry,
  });

  final String title;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 42, color: ChemverseTheme.amber),
              const SizedBox(height: 12),
              Text(title, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(retryLabel),
              ),
            ],
          ),
        ),
      );
}
