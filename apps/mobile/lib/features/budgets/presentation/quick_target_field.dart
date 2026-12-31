import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/semantics_ids.dart';
import '../../../core/speech.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money_view/money_view_provider.dart';

/// One line to type or say (ADR-0041). Speech becomes text in the field,
/// where it can be corrected; [onLine] gets it when it is done.
class QuickTargetField extends ConsumerStatefulWidget {
  const QuickTargetField({super.key, required this.onLine});

  final ValueChanged<String> onLine;

  @override
  ConsumerState<QuickTargetField> createState() => _QuickTargetFieldState();
}

class _QuickTargetFieldState extends ConsumerState<QuickTargetField> {
  final _line = TextEditingController();
  late final _speech = ref.read(speechProvider);
  var _listening = false;
  var _failed = false;

  @override
  void dispose() {
    if (_listening) _speech.stop();
    _line.dispose();
    super.dispose();
  }

  void _send() {
    final text = _line.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    widget.onLine(text);
  }

  Future<void> _listen() async {
    final before = _line.text;
    FocusScope.of(context).unfocus();
    // One language: a goal is read once, with nothing to tell two readings by.
    final languages = [
      speechLanguages(
        AppLocalizations.of(context).localeName,
        currency: ref.read(moneyViewProvider).currency,
      ).first,
    ];
    setState(() {
      _listening = true;
      _failed = false;
      _line.clear();
    });
    String? said;
    var failed = false;
    try {
      said = (await _speech.listen(
        languages,
        onHeard: (words) {
          if (mounted && _listening) _line.text = words;
        },
      )).firstOrNull;
    } on SpeechFailed {
      failed = true;
    }
    if (!mounted) return;
    final line = said?.trim() ?? '';
    setState(() {
      _listening = false;
      _failed = failed;
      _line.text = line.isEmpty ? before : line;
    });
    if (line.isNotEmpty) _send();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final voice = ref.watch(speechAvailableProvider).value ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Semantics(
          identifier: SemanticsIds.targetQuickInput,
          child: TextField(
            controller: _line,
            readOnly: _listening,
            minLines: 2,
            maxLines: 4,
            maxLength: 300,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: _listening ? l10n.voiceListening : l10n.targetQuickHint,
              hintMaxLines: 3,
              counterText: '',
              contentPadding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
              suffixIcon: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    if (voice)
                      Semantics(
                        container: true,
                        identifier: SemanticsIds.targetQuickMicButton,
                        child: IconButton.filled(
                          icon: Icon(
                            _listening ? Icons.stop_rounded : Icons.mic_none,
                          ),
                          tooltip: _listening
                              ? l10n.voiceStop
                              : l10n.voiceStart,
                          style: IconButton.styleFrom(
                            backgroundColor: _listening
                                ? colors.onSurface
                                : colors.secondaryContainer,
                            foregroundColor: _listening
                                ? colors.surface
                                : colors.onSecondaryContainer,
                          ),
                          onPressed: _listening ? _speech.finish : _listen,
                        ),
                      ),
                    Semantics(
                      container: true,
                      identifier: SemanticsIds.targetQuickFillButton,
                      child: IconButton.filled(
                        icon: const Icon(Icons.arrow_downward),
                        tooltip: l10n.addQuickFill,
                        // The field would tint it as one of its icons.
                        style: IconButton.styleFrom(
                          backgroundColor: colors.primary,
                          foregroundColor: colors.onPrimary,
                        ),
                        onPressed: _listening ? null : _send,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_failed || _listening)
          Semantics(
            identifier: SemanticsIds.targetQuickNoteText,
            liveRegion: true,
            child: Text(
              _failed ? l10n.voiceFailed : l10n.voicePrivacy,
              style: theme.textTheme.bodySmall!.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}
