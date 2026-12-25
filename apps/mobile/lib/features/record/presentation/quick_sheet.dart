import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/speech.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Resolves to the line the user typed or said, or null when closed. With
/// [voice] it starts listening at once.
Future<String?> showQuickSheet(BuildContext context, {bool voice = false}) =>
    showSimpulSheet<String>(context, (_) => _QuickSheet(voice: voice));

class _QuickSheet extends ConsumerStatefulWidget {
  const _QuickSheet({required this.voice});

  final bool voice;

  @override
  ConsumerState<_QuickSheet> createState() => _QuickSheetState();
}

class _QuickSheetState extends ConsumerState<_QuickSheet> {
  final _line = TextEditingController();
  late final _speech = ref.read(speechProvider);
  var _listening = false;
  var _failed = false;

  @override
  void initState() {
    super.initState();
    if (widget.voice) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
    }
  }

  @override
  void dispose() {
    if (_listening) _speech.stop();
    _line.dispose();
    super.dispose();
  }

  Future<void> _listen() async {
    if (_listening || !mounted) return;
    final tag = AppLocalizations.of(context).localeName == 'id'
        ? 'id-ID'
        : 'en-US';
    setState(() {
      _listening = true;
      _failed = false;
    });
    String? said;
    var failed = false;
    try {
      said = await _speech.listen(tag);
    } on SpeechFailed {
      failed = true;
    }
    if (!mounted) return;
    setState(() {
      _listening = false;
      _failed = failed;
      // Shown first, so a misheard word can be corrected.
      if (said != null && said.trim().isNotEmpty) _line.text = said.trim();
    });
  }

  void _send() {
    final text = _line.text.trim();
    if (text.isNotEmpty) Navigator.pop(context, text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.quickBackButton,
        onClose: () => Navigator.pop(context),
        middle: Text(
          widget.voice ? l10n.addMenuVoice : l10n.addMenuQuick,
          style: theme.textTheme.titleMedium,
        ),
      ),
      children: [
        Text(
          widget.voice ? l10n.voiceHint : l10n.quickHint,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 16),
        if (widget.voice) ...[
          Center(
            child: Semantics(
              identifier: SemanticsIds.quickMicButton,
              child: IconButton.filled(
                icon: _listening
                    ? const SizedBox.square(
                        dimension: 28,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.mic_none, size: 32),
                tooltip: l10n.voiceStart,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(80),
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  disabledBackgroundColor: colors.primary,
                ),
                onPressed: _listening ? null : _listen,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Semantics(
            identifier: SemanticsIds.quickVoiceErrorText,
            liveRegion: true,
            child: Text(
              _failed
                  ? l10n.voiceFailed
                  : _listening
                  ? l10n.voiceListening
                  : l10n.voiceStart,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 4),
          Text(l10n.voicePrivacy, textAlign: TextAlign.center, style: muted),
        ] else
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: [
              for (final (i, text) in [
                l10n.quickExample1,
                l10n.quickExample2,
                l10n.quickExample3,
              ].indexed)
                Semantics(
                  identifier: '${SemanticsIds.quickExampleItem}.${i + 1}',
                  child: TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: colors.surface,
                      minimumSize: const Size(44, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: const StadiumBorder(),
                      textStyle: theme.textTheme.labelMedium,
                      tapTargetSize: MaterialTapTargetSize.padded,
                    ),
                    onPressed: () => setState(() => _line.text = text),
                    child: Text(text),
                  ),
                ),
            ],
          ),
        const SizedBox(height: 16),
        Semantics(
          identifier: SemanticsIds.addQuickInput,
          child: TextField(
            controller: _line,
            autofocus: !widget.voice,
            maxLength: 200,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _send(),
            decoration: InputDecoration(
              hintText: l10n.quickExample1,
              counterText: '',
              suffixIcon: Padding(
                padding: const EdgeInsets.all(4),
                child: Semantics(
                  identifier: SemanticsIds.addQuickFillButton,
                  child: IconButton.filled(
                    icon: const Icon(Icons.arrow_upward),
                    tooltip: l10n.addQuickFill,
                    onPressed: _send,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
