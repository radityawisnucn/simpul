import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/gen/app_localizations.dart';
import 'grouped_digits.dart';
import 'money_keys.dart';

/// The label small on top, the value under it from the left (ADR-0074).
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
    this.digits,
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

  /// Set for a number: it is typed on the app's own pad.
  final GroupedDigits? digits;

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
    final borders = theme.inputDecorationTheme;
    InputBorder? boxed(InputBorder? border) => switch (border) {
      final OutlineInputBorder b => _Boxed(
        borderRadius: b.borderRadius,
        borderSide: b.borderSide,
      ),
      _ => border,
    };
    final decoration = InputDecoration(
      border: boxed(borders.border),
      enabledBorder: boxed(borders.enabledBorder),
      focusedBorder: boxed(borders.focusedBorder),
      errorBorder: boxed(borders.errorBorder),
      focusedErrorBorder: boxed(borders.focusedErrorBorder),
      label: ExcludeSemantics(child: Text(widget.label)),
      labelStyle: muted,
      floatingLabelBehavior: FloatingLabelBehavior.always,
      prefixText: widget.prefix == null ? null : '${widget.prefix} ',
      prefixStyle: theme.textTheme.titleMedium,
      hintText: widget.hint,
      hintStyle: muted,
      errorText: widget.error,
      errorMaxLines: 3,
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 10),
      // Room for the eye button, which sits outside the merged field.
      suffixIcon: widget.password ? const SizedBox.square(dimension: 48) : null,
    );
    final input = switch ((widget.digits, widget.controller)) {
      (final digits?, final controller?) => MoneyTextField(
        controller: controller,
        digits: digits,
        focus: _focus,
        onChanged: widget.onChanged,
        style: theme.textTheme.titleMedium,
        decoration: decoration,
      ),
      _ => TextField(
        controller: widget.controller,
        focusNode: _focus,
        onChanged: widget.onChanged,
        onSubmitted: widget.onSubmitted,
        keyboardType: widget.keyboardType,
        inputFormatters: widget.formatters,
        autofillHints: widget.autofillHints,
        textCapitalization: widget.textCapitalization,
        obscureText: widget.password && !_shown,
        style: theme.textTheme.titleMedium,
        decoration: decoration,
      ),
    };
    final field = MergeSemantics(
      child: Semantics(label: widget.label, child: input),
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

/// The theme's box with the label inside it, not on its edge.
class _Boxed extends OutlineInputBorder {
  const _Boxed({super.borderRadius, super.borderSide});

  @override
  bool get isOutline => false;

  @override
  _Boxed copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => _Boxed(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  _Boxed scale(double t) =>
      _Boxed(borderRadius: borderRadius * t, borderSide: borderSide.scale(t));

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) => super.paint(canvas, rect, textDirection: textDirection);
}
