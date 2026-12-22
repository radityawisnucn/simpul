import 'package:flutter/material.dart';

/// A target date: tomorrow to 30 years out, starting at [initial] (or the
/// first day when it is earlier). Null when dismissed.
Future<DateTime?> pickTargetDate(
  BuildContext context,
  DateTime today, {
  DateTime? initial,
}) {
  final first = today.add(const Duration(days: 1));
  return showDatePicker(
    context: context,
    initialDate: initial != null && initial.isAfter(first) ? initial : first,
    firstDate: first,
    lastDate: DateTime(today.year + 30),
  );
}
