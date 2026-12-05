import 'package:chemverse/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/chemverse_theme.dart';
import '../../periodic_table/domain/element.dart';
import 'learning_formatters.dart';

class LearningFlashcardsPanel extends StatelessWidget {
  const LearningFlashcardsPanel({
    required this.isPersian,
    required this.element,
    required this.cardNumber,
    required this.totalCards,
    required this.revealed,
    required this.onBack,
    required this.onReveal,
    required this.onPrevious,
    required this.onNext,
    super.key,
  });

  final bool isPersian;
  final ChemicalElement element;
  final int cardNumber;
  final int totalCards;
  final bool revealed;
  final VoidCallback onBack;
  final VoidCallback onReveal;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(context)!;
    return Column(
      children: [
        Row(
          children: [
            IconButton.filledTonal(
              tooltip: localization.back,
              onPressed: onBack,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            const Spacer(),
            Text(
              '${learningDigits(cardNumber, isPersian: isPersian)}/'
              '${learningDigits(totalCards, isPersian: isPersian)}',
              textDirection: TextDirection.ltr,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Semantics(
          button: true,
          label: localization.tapToRevealDetails,
          onTap: onReveal,
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: onReveal,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Container(
                  key: ValueKey('${element.atomicNumber}-$revealed'),
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 300),
                  padding: const EdgeInsets.all(26),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: revealed
                          ? const [Color(0xFF142C38), Color(0xFF17243A)]
                          : const [Color(0xFF171A36), Color(0xFF14243A)],
                    ),
                    border: Border.all(
                      color: ChemverseTheme.cyan.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Center(
                    child: revealed
                        ? _RevealedElement(
                            element: element,
                            isPersian: isPersian,
                            localization: localization,
                          )
                        : _HiddenElement(
                            element: element,
                            isPersian: isPersian,
                            localization: localization,
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: cardNumber == 1 ? null : onPrevious,
                icon: const Icon(Icons.chevron_left_rounded),
                label: Text(localization.previous),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: onNext,
                icon: const Icon(Icons.chevron_right_rounded),
                label: Text(
                  cardNumber == totalCards
                      ? localization.restartDeck
                      : localization.next,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RevealedElement extends StatelessWidget {
  const _RevealedElement({
    required this.element,
    required this.isPersian,
    required this.localization,
  });

  final ChemicalElement element;
  final bool isPersian;
  final AppLocalizations localization;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            element.displayName(persian: isPersian),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            element.name,
            style: const TextStyle(color: Color(0xFFB7C4D9)),
          ),
          const SizedBox(height: 20),
          _FlashcardFact(
            label: localization.atomicNumber,
            value: learningDigits(element.atomicNumber, isPersian: isPersian),
          ),
          _FlashcardFact(
            label: localization.periodicGroup,
            value: element.group == null
                ? localization.fBlockSeries
                : learningDigits(element.group!, isPersian: isPersian),
          ),
          _FlashcardFact(
            label: localization.period,
            value: learningDigits(element.period, isPersian: isPersian),
          ),
          _FlashcardFact(
            label: localization.elementBlock,
            value: element.block.toUpperCase(),
          ),
        ],
      );
}

class _HiddenElement extends StatelessWidget {
  const _HiddenElement({
    required this.element,
    required this.isPersian,
    required this.localization,
  });

  final ChemicalElement element;
  final bool isPersian;
  final AppLocalizations localization;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            learningDigits(element.atomicNumber, isPersian: isPersian),
            style: const TextStyle(
              color: ChemverseTheme.cyan,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            element.symbol,
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 76,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            localization.elementNamePrompt,
            style: const TextStyle(color: Color(0xFFB7C4D9)),
          ),
          const SizedBox(height: 18),
          Text(
            localization.revealAnswer,
            style: const TextStyle(
              color: ChemverseTheme.cyan,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      );
}

class _FlashcardFact extends StatelessWidget {
  const _FlashcardFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(color: Color(0xFFB7C4D9)),
              ),
            ),
            Text(
              value,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      );
}
