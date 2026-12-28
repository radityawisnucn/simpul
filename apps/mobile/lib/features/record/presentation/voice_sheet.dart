import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design/sheet.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/speech.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'voice_dots.dart';

/// Listens at once. Resolves to the line that was said, corrected if need be,
/// or null when closed.
Future<String?> showVoiceSheet(BuildContext context) =>
    showSimpulSheet<String>(context, (_) => const _VoiceSheet(), answers: true);

class _VoiceSheet extends ConsumerStatefulWidget {
  const _VoiceSheet();

  @override
  ConsumerState<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends ConsumerState<_VoiceSheet> {
  final _line = TextEditingController();
  late final _speech = ref.read(speechProvider);
  var _listening = false;
  var _failed = false;

  /// The words so far, while listening.
  var _words = '';

  /// What was said is in the field.
  var _heard = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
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
      _heard = false;
      _words = '';
    });
    String? said;
    var failed = false;
    try {
      said = await _speech.listen(
        tag,
        onHeard: (words) {
          if (mounted && _listening) setState(() => _words = words);
        },
      );
    } on SpeechFailed {
      failed = true;
    }
    if (!mounted) return;
    final line = said?.trim() ?? '';
    setState(() {
      _listening = false;
      _failed = failed;
      _heard = line.isNotEmpty;
      // Shown first, so a misheard word can be corrected.
      if (line.isNotEmpty) _line.text = line;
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
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.quickBackButton,
        onClose: () => Navigator.pop(context),
        middle: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            // On only while the microphone is.
            if (_listening)
              CircleAvatar(radius: 4, backgroundColor: colors.primary),
            Flexible(
              child: Semantics(
                identifier: SemanticsIds.quickVoiceStateText,
                liveRegion: true,
                child: Text(
                  _listening ? l10n.voiceListening : l10n.addMenuVoice,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          ],
        ),
      ),
      children: [
        if (_listening)
          // Room for three lines, so the dots do not jump as words arrive.
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 96),
            child: _words.isEmpty
                ? Text(
                    l10n.voiceHint,
                    style: theme.textTheme.headlineSmall!.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  )
                : _Words(_words),
          )
        else ...[
          if (_failed) ...[
            Semantics(
              identifier: SemanticsIds.quickVoiceErrorText,
              liveRegion: true,
              child: Text(l10n.voiceFailed, style: theme.textTheme.bodyLarge),
            ),
            const SizedBox(height: 12),
          ],
          Semantics(
            identifier: SemanticsIds.addQuickInput,
            child: TextField(
              controller: _line,
              maxLength: 200,
              minLines: 1,
              maxLines: 3,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _send(),
              style: theme.textTheme.titleLarge,
              decoration: InputDecoration(
                hintText: l10n.quickExample1,
                counterText: '',
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        VoiceDots(heard: _words.length, gathered: _heard, raining: _listening),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 12,
          children: [
            Semantics(
              identifier: SemanticsIds.quickMicButton,
              child: IconButton.filled(
                icon: Icon(
                  _listening ? Icons.stop_rounded : Icons.mic_none,
                  size: 28,
                ),
                tooltip: _listening ? l10n.voiceStop : l10n.voiceStart,
                style: IconButton.styleFrom(
                  fixedSize: Size.square(_listening ? 72 : 52),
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
            if (!_listening)
              Expanded(
                child: Semantics(
                  identifier: SemanticsIds.addQuickFillButton,
                  child: FilledButton(
                    onPressed: _send,
                    child: Text(l10n.addQuickFill),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          l10n.voicePrivacy,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall!.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// The words so far, large; each one comes into focus as it is heard.
class _Words extends StatelessWidget {
  const _Words(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.headlineSmall;
    final still = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      child: Wrap(
        spacing: 7,
        children: [
          for (final (i, word) in text.split(RegExp(r'\s+')).indexed)
            TweenAnimationBuilder(
              // A word the recogniser changes its mind about comes in again.
              key: ValueKey((i, word)),
              tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              builder: (context, v, child) => v == 1
                  ? child!
                  : Opacity(
                      opacity: v,
                      child: ImageFiltered(
                        imageFilter: ImageFilter.blur(
                          sigmaX: 6 * (1 - v),
                          sigmaY: 6 * (1 - v),
                        ),
                        child: child,
                      ),
                    ),
              child: Text(word, style: style),
            ),
        ],
      ),
    );
  }
}
