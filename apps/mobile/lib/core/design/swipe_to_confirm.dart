import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'tokens.dart';

/// A pill whose knob is dragged to the end to confirm, so a stray touch moves
/// no money. A screen reader or a keyboard activates it like a button.
class SwipeToConfirm extends StatefulWidget {
  const SwipeToConfirm({
    super.key,
    required this.id,
    required this.label,
    required this.onConfirm,
    this.busy = false,
  });

  final String id;
  final String label;

  /// Null while there is nothing to confirm.
  final VoidCallback? onConfirm;

  /// Being sent: the knob waits at the end.
  final bool busy;

  @override
  State<SwipeToConfirm> createState() => _SwipeToConfirmState();
}

class _SwipeToConfirmState extends State<SwipeToConfirm>
    with SingleTickerProviderStateMixin {
  static const _height = 68.0;

  /// How far a drag has to go; less springs back.
  static const _enough = 0.85;

  /// 0 at rest, 1 at the end.
  late final _at = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 260),
  );

  @override
  void didUpdateWidget(SwipeToConfirm old) {
    super.didUpdateWidget(old);
    // Not sent after all: ready for another try.
    if (old.busy && !widget.busy) _back();
  }

  @override
  void dispose() {
    _at.dispose();
    super.dispose();
  }

  void _back() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _at.value = 0;
    } else {
      _at.animateBack(0, curve: Curves.easeOutCubic);
    }
  }

  void _confirm() {
    final confirm = widget.onConfirm;
    if (confirm == null || widget.busy) return;
    HapticFeedback.mediumImpact();
    _at.value = 1;
    confirm();
    // Refused before anything was sent.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.busy) _back();
    });
  }

  void _end() => _at.value >= _enough ? _confirm() : _back();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme.titleMedium!;
    final on = widget.onConfirm != null && !widget.busy;
    const ink = Palet.putih;
    return Semantics(
      container: true,
      identifier: widget.id,
      button: true,
      enabled: on,
      label: widget.label,
      onTap: on ? _confirm : null,
      excludeSemantics: true,
      child: FocusableActionDetector(
        enabled: on,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _confirm(),
          ),
        },
        child: Builder(
          builder: (context) => LayoutBuilder(
            builder: (context, box) {
              final travel = box.maxWidth - _height;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: on
                    ? (d) => _at.value += d.primaryDelta! / travel
                    : null,
                onHorizontalDragEnd: on ? (_) => _end() : null,
                onHorizontalDragCancel: on ? _back : null,
                child: Container(
                  height: _height,
                  decoration: BoxDecoration(
                    color: on || widget.busy
                        ? Palet.amethyst900
                        : Palet.amethyst900.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(_height / 2),
                    border: Border.all(
                      width: 2,
                      color: Focus.of(context).hasFocus
                          ? Theme.of(context).colorScheme.onSurface
                          : Colors.transparent,
                    ),
                  ),
                  child: AnimatedBuilder(
                    animation: _at,
                    builder: (context, _) => Stack(
                      alignment: Alignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: _height,
                          ),
                          child: Opacity(
                            opacity: 1 - _at.value,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                widget.label,
                                style: text.copyWith(color: ink),
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 22,
                          child: Opacity(
                            opacity: (1 - _at.value * 2).clamp(0, 1) * 0.5,
                            child: const Icon(
                              Icons.keyboard_double_arrow_right,
                              color: ink,
                            ),
                          ),
                        ),
                        Positioned(
                          left: 4 + travel * _at.value,
                          child: Container(
                            width: _height - 12,
                            height: _height - 12,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: ink,
                              shape: BoxShape.circle,
                            ),
                            child: widget.busy
                                ? const SizedBox.square(
                                    dimension: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Palet.amethyst900,
                                    ),
                                  )
                                : const Icon(
                                    Icons.keyboard_double_arrow_right,
                                    color: Palet.amethyst900,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
