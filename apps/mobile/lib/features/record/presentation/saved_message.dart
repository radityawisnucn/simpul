import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../../core/idempotency_key.dart';
import '../../../core/semantics_ids.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';

/// Says that something was recorded, with a way to undo it (ADR-0064). Made
/// before the form closes, since the message outlives it.
class SavedMessage {
  SavedMessage.of(BuildContext context)
    : _messenger = ScaffoldMessenger.of(context),
      _container = ProviderScope.containerOf(context, listen: false),
      _l10n = AppLocalizations.of(context),
      _action = Theme.of(context).colorScheme.inversePrimary;

  /// Answers that a second try does not change.
  static const _final = {
    'INSUFFICIENT_FUNDS',
    'NOT_REVERSIBLE',
    'ARCHIVED',
    'ACCOUNT_HAS_POCKETS',
    'NOT_FOUND',
  };

  final ScaffoldMessengerState _messenger;
  final ProviderContainer _container;
  final AppLocalizations _l10n;
  final Color _action;

  /// [journalId] can be undone; [next] is what the user may want to do now.
  void show(
    String text, {
    String? journalId,
    ({String label, VoidCallback onTap})? next,
  }) {
    final user = _container.read(serverUserProvider);
    _show(text, [
      if (journalId != null)
        (
          id: SemanticsIds.savedUndoButton,
          label: _l10n.savedUndo,
          onTap: () => _undo(journalId, user, newIdempotencyKey()),
        ),
      if (next != null)
        (
          id: SemanticsIds.savedNextButton,
          label: next.label,
          onTap: next.onTap,
        ),
    ]);
  }

  void _show(
    String text,
    List<({String id, String label, VoidCallback onTap})> actions,
  ) => _messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        duration: Duration(seconds: actions.isEmpty ? 4 : 7),
        padding: actions.isEmpty
            ? null
            : const EdgeInsets.fromLTRB(16, 14, 8, 4),
        content: actions.isEmpty
            ? Text(text)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Text(text),
                  ),
                  Wrap(
                    alignment: WrapAlignment.end,
                    children: [
                      for (final a in actions)
                        Semantics(
                          container: true,
                          identifier: a.id,
                          child: TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: _action,
                            ),
                            onPressed: () {
                              _messenger.hideCurrentSnackBar();
                              a.onTap();
                            },
                            child: Text(a.label),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );

  /// [key] stays the same for a second try, so nothing is undone twice.
  Future<void> _undo(String id, String? user, String key) async {
    if (_container.read(serverUserProvider) != user) return;
    try {
      await _container
          .read(moneyRepositoryProvider)
          .reverse(id, idempotencyKey: key);
    } catch (e) {
      final code = problemCode(e);
      if (code != 'ALREADY_REVERSED') {
        if (_container.read(serverUserProvider) != user) return;
        if (_final.contains(code)) return _show(_l10n.savedUndoRefused, []);
        _show(_l10n.savedUndoFailed, [
          (
            id: SemanticsIds.savedUndoButton,
            label: _l10n.moneyRetry,
            onTap: () => _undo(id, user, key),
          ),
        ]);
        return;
      }
    }
    if (_container.read(serverUserProvider) != user) return;
    _container.invalidate(serverMoneyProvider);
    _show(_l10n.savedUndone, const []);
  }
}
