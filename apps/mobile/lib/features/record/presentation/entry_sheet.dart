import 'package:flutter/material.dart';

import '../../../core/design/sheet.dart';
import 'entry_parts.dart';
import 'record_screen.dart';
import 'transfer_screen.dart';

/// The Add sheet: spending, income or a transfer, switched in place
/// (ADR-0028).
class EntrySheet extends StatefulWidget {
  const EntrySheet({
    super.key,
    this.kind = EntryKind.expense,
    this.way = EntryWay.manual,
    this.line,
  });

  final EntryKind kind;
  final EntryWay way;

  /// Fills the form to begin with (BR-47).
  final String? line;

  @override
  State<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<EntrySheet> {
  late var _kind = widget.kind;

  /// The kind the hidden record form goes back to.
  late var _record = widget.kind == EntryKind.transfer
      ? EntryKind.expense
      : widget.kind;
  late var _recordSeen = widget.kind != EntryKind.transfer;

  void _pick(EntryKind kind) => setState(() {
    _kind = kind;
    if (kind != EntryKind.transfer) {
      _record = kind;
      _recordSeen = true;
    }
  });

  @override
  Widget build(BuildContext context) => PullSheet(
    // What the largest of the three needs, over the home indicator; the keypad
    // stays at the bottom.
    height:
        766 * MediaQuery.textScalerOf(context).scale(16) / 16 +
        MediaQuery.paddingOf(context).bottom,
    // Both stay: a look at the other keeps what was typed, and the key that
    // makes sending it again safe.
    child: Stack(
      fit: StackFit.expand,
      children: [
        Offstage(
          key: const ValueKey(EntryKind.transfer),
          offstage: _kind != EntryKind.transfer,
          child: PullPart(
            shown: _kind == EntryKind.transfer,
            child: TransferScreen(onKind: _pick),
          ),
        ),
        if (_recordSeen)
          Offstage(
            key: const ValueKey(EntryKind.expense),
            offstage: _kind == EntryKind.transfer,
            child: PullPart(
              shown: _kind != EntryKind.transfer,
              child: RecordScreen(
                kind: _record,
                way: widget.way,
                line: widget.line,
                onKind: _pick,
              ),
            ),
          ),
      ],
    ),
  );
}
