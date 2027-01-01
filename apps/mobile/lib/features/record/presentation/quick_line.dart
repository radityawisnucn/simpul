import 'package:flutter/material.dart';

import '../../../core/design/motion.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import 'voice_dots.dart';

/// A line in which the parts that were understood stand out.
class QuickLineController extends TextEditingController {
  List<(int, int)> _marks = const [];
  var _of = '';

  /// What [parseQuickEntry] understood of the text as it is now.
  void mark(List<(int, int)> marks) {
    _marks = marks;
    _of = text;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => TextSpan(
    style: style,
    // Older marks would sit on other words.
    children: markedLine(context, text, _of == text ? _marks : const []),
  );
}

/// [text] with [marks] in the colour of the brand.
List<TextSpan> markedLine(
  BuildContext context,
  String text,
  List<(int, int)> marks,
) {
  final on = TextStyle(
    color: Theme.of(context).colorScheme.primary,
    fontWeight: FontWeight.w600,
  );
  final out = <TextSpan>[];
  var at = 0;
  for (final (from, to) in marks) {
    out
      ..add(TextSpan(text: text.substring(at, from)))
      ..add(TextSpan(text: text.substring(from, to), style: on));
    at = to;
  }
  return out..add(TextSpan(text: text.substring(at)));
}

/// In the place of the keypad: one line that fills the form above it while it
/// is typed or said (ADR-0075).
class QuickLine extends StatelessWidget {
  const QuickLine({
    super.key,
    required this.controller,
    required this.focus,
    required this.example,
    required this.exampleMarks,
    required this.voice,
    required this.listening,
    required this.heard,
    required this.failed,
    required this.onChanged,
    required this.onMic,
    this.enabled = true,
  });

  final QuickLineController controller;
  final FocusNode focus;

  /// A line with everything in it, in names the user has.
  final String example;
  final List<(int, int)> exampleMarks;

  /// There is a speech recogniser.
  final bool voice;
  final bool listening;

  /// The line was said, and not touched since.
  final bool heard;
  final bool failed;
  final ValueChanged<String> onChanged;
  final VoidCallback onMic;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final quiet = theme.textTheme.bodySmall!.copyWith(
      color: colors.onSurfaceVariant,
    );
    final empty = controller.text.isEmpty;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SmoothSize(
          child: listening || heard
              ? VoiceDots(
                  heard: controller.text.length,
                  raining: listening,
                  gathered: !listening,
                )
              : !empty
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 6,
                    children: [
                      MergeSemantics(
                        child: Semantics(
                          identifier: '${SemanticsIds.quickExampleItem}.1',
                          button: true,
                          hint: l10n.quickTry,
                          child: PressScale(
                            child: Material(
                              color: colors.surface,
                              borderRadius: BorderRadius.circular(16),
                              clipBehavior: Clip.antiAlias,
                              child: InkWell(
                                onTap: enabled
                                    ? () {
                                        controller.text = example;
                                        onChanged(example);
                                      }
                                    : null,
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Text.rich(
                                    TextSpan(
                                      children: markedLine(
                                        context,
                                        example,
                                        exampleMarks,
                                      ),
                                    ),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Text(
                        l10n.quickParts,
                        textAlign: TextAlign.center,
                        style: quiet,
                      ),
                    ],
                  ),
                ),
        ),
        if (failed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Semantics(
              identifier: SemanticsIds.quickVoiceErrorText,
              liveRegion: true,
              child: Text(
                l10n.voiceFailed,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ),
        Semantics(
          identifier: SemanticsIds.addQuickInput,
          child: TextField(
            controller: controller,
            focusNode: focus,
            enabled: enabled,
            readOnly: listening,
            maxLength: 200,
            minLines: 1,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: listening ? l10n.voiceListening : l10n.quickHint,
              hintMaxLines: 2,
              counterText: '',
              suffixIcon: !voice
                  ? null
                  : Padding(
                      padding: const EdgeInsets.all(5),
                      child: Semantics(
                        container: true,
                        identifier: SemanticsIds.quickMicButton,
                        child: IconButton.filled(
                          icon: Icon(
                            listening ? Icons.stop_rounded : Icons.mic,
                          ),
                          tooltip: listening ? l10n.voiceStop : l10n.voiceStart,
                          style: IconButton.styleFrom(
                            fixedSize: const Size.square(46),
                            backgroundColor: listening
                                ? colors.onSurface
                                : colors.primary,
                            foregroundColor: listening
                                ? colors.surface
                                : colors.onPrimary,
                          ),
                          onPressed: enabled ? onMic : null,
                        ),
                      ),
                    ),
            ),
          ),
        ),
        if (listening)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.voicePrivacy,
              textAlign: TextAlign.center,
              style: quiet,
            ),
          ),
      ],
    );
  }
}
