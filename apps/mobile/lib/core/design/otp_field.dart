import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Six code boxes drawn over one real, invisible TextField (ADR-0022).
class OtpField extends StatelessWidget {
  const OtpField({
    super.key,
    required this.controller,
    required this.label,
    this.error,
    this.onChanged,
  });

  static const length = 6;

  final TextEditingController controller;

  /// Read by screen readers only.
  final String label;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The field is invisible, so the next box has to show focus.
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          child: Builder(
            builder: (context) {
              final focused = Focus.of(context).hasFocus;
              return Stack(
                children: [
                  ExcludeSemantics(
                    // Scales down: six boxes are wider than a 375 px page.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: ValueListenableBuilder(
                        valueListenable: controller,
                        builder: (context, value, _) => Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 8,
                          children: [
                            for (var i = 0; i < length; i++)
                              _box(theme, i, value.text, focused),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0,
                      alwaysIncludeSemantics: true,
                      child: TextField(
                        controller: controller,
                        onChanged: onChanged,
                        // The caret is invisible: keep it where the next box is.
                        onTap: () =>
                            controller.selection = TextSelection.collapsed(
                              offset: controller.text.length,
                            ),
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(length),
                        ],
                        decoration: InputDecoration(labelText: label),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: 8),
          Semantics(
            liveRegion: true,
            child: Text(
              error!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _box(ThemeData theme, int i, String code, bool focused) {
    final empty = i >= code.length;
    return Container(
      key: ValueKey('otpBox$i'),
      width: 50,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: empty
            ? Border.all(
                color: theme.colorScheme.primary,
                width: focused && i == code.length ? 2 : 1,
              )
            : null,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(empty ? '' : code[i], style: theme.textTheme.headlineSmall),
      ),
    );
  }
}
