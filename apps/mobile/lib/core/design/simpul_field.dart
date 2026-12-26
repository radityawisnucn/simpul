import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';

/// The mockup input: label on the left, value on the right (ADR-0022).
class SimpulField extends StatefulWidget {
  const SimpulField({
    super.key,
    required this.label,
    this.controller,
    this.error,
    this.hint,
    this.password = false,
    this.toggleId,
    this.keyboardType,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.prefix,
    this.formatters,
  });

  final String label;
  final TextEditingController? controller;
  final String? error;
  final String? hint;

  /// Hides the value and offers an eye button, identified by [toggleId].
  final bool password;
  final String? toggleId;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// Always shown right before the value, e.g. a currency symbol.
  final String? prefix;
  final List<TextInputFormatter>? formatters;

  @override
  State<SimpulField> createState() => _SimpulFieldState();
}

class _SimpulFieldState extends State<SimpulField> {
  var _shown = false;
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyLarge!.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // The screen width, not the field's: enough to cap the label.
    final width = math.min(MediaQuery.sizeOf(context).width, 430.0);
    final prefix = widget.prefix;
    final decoration = InputDecoration(
      // The label may wrap, but never takes more than 40% of the row.
      prefixIcon: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width * 0.4),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
          child: ExcludeSemantics(child: Text(widget.label, style: muted)),
        ),
      ),
      prefixIconConstraints: const BoxConstraints(minHeight: 52),
      hintText: prefix == null ? widget.hint : null,
      hintStyle: muted,
      errorText: widget.error,
      errorMaxLines: 3,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(0, 14, 16, 14),
      // Room for the eye button, which sits outside the merged field.
      suffixIcon: widget.password ? const SizedBox.square(dimension: 48) : null,
    );
    final input = TextField(
      controller: widget.controller,
      focusNode: _focus,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      keyboardType: widget.keyboardType,
      inputFormatters: widget.formatters,
      autofillHints: widget.autofillHints,
      textCapitalization: widget.textCapitalization,
      obscureText: widget.password && !_shown,
      textAlign: TextAlign.end,
      style: theme.textTheme.titleMedium,
      decoration: prefix == null
          ? decoration
          : InputDecoration.collapsed(
              hintText: widget.hint,
              hintStyle: muted,
            ).copyWith(
              filled: false,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
    );
    final field = MergeSemantics(
      child: Semantics(
        label: widget.label,
        // The input is as wide as its text, so the prefix stands beside the
        // value; the box around it is drawn, and tapped, as the field.
        child: prefix == null
            ? input
            : GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: _focus.requestFocus,
                child: ListenableBuilder(
                  listenable: _focus,
                  builder: (context, child) => InputDecorator(
                    isFocused: _focus.hasFocus,
                    decoration: decoration,
                    child: child,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    spacing: 4,
                    children: [
                      ExcludeSemantics(
                        child: Text(prefix, style: theme.textTheme.titleMedium),
                      ),
                      Flexible(child: IntrinsicWidth(child: input)),
                    ],
                  ),
                ),
              ),
      ),
    );
    if (!widget.password) return field;
    return Stack(
      children: [
        field,
        PositionedDirectional(
          top: 2,
          end: 4,
          child: Semantics(
            container: true,
            identifier: widget.toggleId,
            child: IconButton(
              icon: Icon(
                _shown
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                size: 20,
              ),
              tooltip: _shown
                  ? AppLocalizations.of(context).hidePassword
                  : AppLocalizations.of(context).showPassword,
              onPressed: () => setState(() => _shown = !_shown),
            ),
          ),
        ),
      ],
    );
  }
}
