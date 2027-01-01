import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../calc.dart';
import '../platform_capabilities.dart';
import '../semantics_ids.dart';
import 'grouped_digits.dart';
import 'keypad.dart';
import 'motion.dart';

/// A text field for a number, typed on the app's own pad with `000` and
/// `+ − × ÷` on it (ADR-0073). Under no [MoneyPad] it takes the phone's.
class MoneyTextField extends StatefulWidget {
  const MoneyTextField({
    super.key,
    required this.controller,
    required this.digits,
    this.focus,
    this.onChanged,
    this.style,
    this.textAlign = TextAlign.start,
    this.autofocus = false,
    this.decoration = const InputDecoration(),
  });

  final TextEditingController controller;

  /// How it is written: whatever is typed goes through it.
  final GroupedDigits digits;

  /// Its own when null.
  final FocusNode? focus;
  final ValueChanged<String>? onChanged;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool autofocus;
  final InputDecoration decoration;

  @override
  State<MoneyTextField> createState() => _MoneyTextFieldState();
}

class _MoneyTextFieldState extends State<MoneyTextField> {
  FocusNode? _own;
  _MoneyPadState? _pad;

  FocusNode get _focus => widget.focus ?? (_own ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_follow);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pad = context.dependOnInheritedWidgetOfExactType<_PadScope>()?.pad;
  }

  @override
  void didUpdateWidget(MoneyTextField old) {
    super.didUpdateWidget(old);
    if (old.focus == widget.focus) return;
    (old.focus ?? _own)?.removeListener(_follow);
    _focus.addListener(_follow);
  }

  @override
  void dispose() {
    _focus.removeListener(_follow);
    _pad?._leave(this);
    _own?.dispose();
    super.dispose();
  }

  void _follow() => _focus.hasFocus ? _pad?._enter(this) : _pad?._leave(this);

  /// Clear of the pad, once the page has made room for it.
  void _show() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    box.showOnScreen(
      rect: (Offset.zero & box.size).inflate(20),
      duration: motionOf(context),
      curve: motionCurve,
    );
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: widget.controller,
    focusNode: _focus,
    autofocus: widget.autofocus,
    // The phone then has no part in it: what its keyboard remembers of the
    // text cannot come back over what the pad has written.
    readOnly: _pad != null,
    showCursor: true,
    keyboardType: TextInputType.numberWithOptions(
      decimal: widget.digits.decimals > 0,
    ),
    inputFormatters: [widget.digits],
    style: widget.style,
    textAlign: widget.textAlign,
    onChanged: widget.onChanged,
    decoration: widget.decoration,
  );
}

class _PadScope extends InheritedWidget {
  const _PadScope({required this.pad, required super.child});

  /// Null where the phone's or a desk's own keyboard types numbers.
  final _MoneyPadState? pad;

  @override
  bool updateShouldNotify(_PadScope old) => old.pad != pad;
}

/// Around the whole app: the pad at the bottom while a [MoneyTextField] is
/// typed in. Pages and sheets make room for it as for a keyboard.
class MoneyPad extends ConsumerStatefulWidget {
  const MoneyPad({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MoneyPad> createState() => _MoneyPadState();
}

class _MoneyPadState extends ConsumerState<MoneyPad>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _open = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) _reveal();
      if (status == AnimationStatus.dismissed) setState(() => _last = null);
    });

  /// The one typed in, and the one still drawn while the pad goes down.
  _MoneyTextFieldState? _field;
  _MoneyTextFieldState? _last;

  /// The sum so far, plain; null while a single number is typed.
  String? _sum;

  /// What the pad last wrote: anything else was typed over it.
  String? _written;

  /// The line with the sum over the keys.
  static const _bar = 30.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _open.dispose();
    super.dispose();
  }

  /// Android's Back puts the pad away first, as it does a keyboard.
  @override
  Future<bool> didPopRoute() async {
    if (_field == null) return false;
    _field!._focus.unfocus();
    return true;
  }

  /// After the frame that made room.
  void _reveal() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _field?._show());

  void _enter(_MoneyTextFieldState field) {
    if (_field == field) return;
    setState(() {
      _field = _last = field;
      _sum = null;
    });
    _open.duration = motionOf(context);
    if (_open.isCompleted) {
      _reveal();
    } else {
      _open.forward();
    }
  }

  void _leave(_MoneyTextFieldState field) {
    if (_field != field) return;
    _field = null;
    // From one field to the next the pad stays; a field can also go away in
    // the middle of a build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _field != null) return;
      _open.duration = motionOf(context);
      _open.reverse();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _write(_MoneyTextFieldState field, TextEditingValue value) {
    final before = field.widget.controller.text;
    field.widget.controller.value = value;
    _written = value.text;
    if (value.text != before) field.widget.onChanged?.call(value.text);
  }

  void _press(String key) {
    final field = _field;
    if (field == null) return;
    final digits = field.widget.digits;
    final old = field.widget.controller.value;
    if (_sum != null && old.text != _written) _sum = null;
    if (key == 'C') return _clear();
    if (_sum == null && !operators.contains(key)) return _type(field, key);

    final before = _sum ?? ungroup(old.text, digits.locale);
    var sum = pressKey(before, key, decimals: digits.decimals);
    final single = !sum.contains(RegExp('[$operators]'));
    if (single && sum.endsWith('.')) sum = sum.substring(0, sum.length - 1);
    final text = _result(sum, digits);
    _write(
      field,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
    setState(() => _sum = single ? null : sum);
  }

  /// [sum] worked out as the field writes it; nothing when it is no amount.
  String _result(String sum, GroupedDigits digits) {
    if (sum.isEmpty) return '';
    final n = calculate(sum, decimals: digits.decimals);
    final unit = BigInt.from(10).pow(digits.decimals);
    if (n == null || n.isNegative || n > BigInt.from(digits.maxWhole) * unit) {
      return '';
    }
    return groupPlain(plainUnits(n, digits.decimals), digits.locale);
  }

  /// One key at the caret.
  void _type(_MoneyTextFieldState field, String key) {
    final digits = field.widget.digits;
    final old = field.widget.controller.value;
    final at = old.selection.isValid
        ? old.selection
        : TextSelection.collapsed(offset: old.text.length);
    var start = at.start;
    var typed = '';
    if (key == 'back') {
      if (at.isCollapsed) {
        if (start == 0) return;
        start--;
        // A mark between thousands is not a digit: the one before it goes.
        final thousands = decimalMark(digits.locale) == ',' ? '.' : ',';
        if (start > 0 && old.text[start] == thousands) start--;
      }
    } else {
      // No amount starts with 000.
      if (key.startsWith('00') && start == 0) return;
      typed = key == '.' ? decimalMark(digits.locale) : key;
    }
    final next = old.copyWith(
      text: old.text.replaceRange(start, at.end, typed),
      selection: TextSelection.collapsed(offset: start + typed.length),
      composing: TextRange.empty,
    );
    _write(field, digits.formatEditUpdate(old, next));
  }

  void _clear() {
    final field = _field;
    if (field == null) return;
    setState(() => _sum = null);
    _write(field, TextEditingValue.empty);
  }

  @override
  Widget build(BuildContext context) {
    final own = ref.watch(ownNumberPadProvider);
    final scope = _PadScope(pad: own ? this : null, child: widget.child);
    final media = MediaQuery.of(context);
    final height = _bar + Keypad.height + 12 + media.viewPadding.bottom;
    return AnimatedBuilder(
      animation: _open,
      child: scope,
      builder: (context, child) {
        final up = height * motionCurve.transform(_open.value);
        return Stack(
          children: [
            MediaQuery(
              data: up == 0
                  ? media
                  : media.copyWith(
                      viewInsets: media.viewInsets.copyWith(
                        bottom: math.max(media.viewInsets.bottom, up),
                      ),
                      padding: media.padding.copyWith(
                        bottom: math.max(0, media.padding.bottom - up),
                      ),
                    ),
              child: child!,
            ),
            if (_last case final field?)
              Positioned(
                left: 0,
                right: 0,
                bottom: up - height,
                height: height,
                child: _keys(context, field, media.viewPadding.bottom),
              ),
          ],
        );
      },
    );
  }

  Widget _keys(BuildContext context, _MoneyTextFieldState field, double safe) {
    final theme = Theme.of(context);
    final digits = field.widget.digits;
    final sum = _sum
        ?.replaceAllMapped(
          RegExp(r'\d+(\.\d*)?'),
          (m) => groupPlain(m[0]!, digits.locale),
        )
        .replaceAllMapped(RegExp('[$operators]'), (m) => ' ${m[0]} ');
    // Part of the field: a tap here does not end the typing.
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: TextFieldTapRegion(
        child: Material(
          color: theme.colorScheme.secondaryContainer,
          // The keys are as large at any text size.
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, safe),
              child: Column(
                children: [
                  SizedBox(
                    height: _bar,
                    child: Semantics(
                      container: true,
                      identifier: SemanticsIds.moneyKeysSumText,
                      liveRegion: true,
                      child: Center(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Text(
                            sum ?? '',
                            maxLines: 1,
                            style: theme.textTheme.titleSmall!.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Keypad(
                    itemId: SemanticsIds.moneyKeysItem,
                    mark: digits.decimals == 0
                        ? null
                        : decimalMark(digits.locale),
                    onKey: _press,
                    summing: _sum != null && Keypad.isSum(_sum!),
                    onDone: () => _field?._focus.unfocus(),
                    doneId: SemanticsIds.moneyKeysDoneButton,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
