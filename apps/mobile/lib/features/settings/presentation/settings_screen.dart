import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/hide_money.dart';
import '../../../app/locale_controller.dart';
import '../../../core/design/row_card.dart';
import '../../../core/design/simpul_page.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/sound.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../../../core/file_sharer.dart';
import '../../auth/presentation/auth_messages.dart';
import '../../auth/presentation/session_controller.dart';
import '../../export/data/export_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../tour/presentation/tour_controller.dart';
import 'delete_account_dialog.dart';

/// S63: only the rows that do something.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final me = ref.watch(sessionControllerProvider).value;
    final chosen = ref.watch(localeControllerProvider).value;
    // Demo users cannot change a password or delete (BR-42, 403).
    // The password and the account belong to the main Space (ADR-0030).
    final ownsAccount = me != null && !me.isDemo && me.spaceName == null;

    Widget section(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
      child: Semantics(
        header: true,
        child: Text(text, style: theme.textTheme.titleMedium),
      ),
    );

    return SimpulPage(
      title: l10n.settings,
      backId: SemanticsIds.settingsBackButton,
      onBack: context.canPop() ? () => context.pop() : null,
      children: [
        section(l10n.settingsYou),
        RowCard(
          children: [
            NavRow(label: l10n.settingsProfile, value: me?.displayName ?? ''),
            if (me?.email case final email? when email.isNotEmpty)
              NavRow(label: l10n.fieldEmail, value: email),
            NavRow(
              id: SemanticsIds.settingsLanguageButton,
              label: l10n.settingsLanguage,
              value: _languageName(l10n, chosen),
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => const _LanguageSheet(),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.settingsHideSwitch,
              child: SwitchListTile(
                title: Text(l10n.amountsHide, style: theme.textTheme.bodyLarge),
                value: ref.watch(hideMoneyProvider),
                onChanged: (_) => ref.read(hideMoneyProvider.notifier).toggle(),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.settingsSoundSwitch,
              child: SwitchListTile(
                title: Text(
                  l10n.settingsSound,
                  style: theme.textTheme.bodyLarge,
                ),
                value: ref.watch(soundOnProvider),
                onChanged: (_) => ref.read(soundOnProvider.notifier).toggle(),
              ),
            ),
            NavRow(
              id: SemanticsIds.settingsTourButton,
              label: l10n.settingsTour,
              onTap: ref.read(tourProvider.notifier).replay,
            ),
          ],
        ),
        section(l10n.settingsData),
        RowCard(
          children: [
            // A demo on sample data has nothing on the server to export (D-75).
            if (ref.watch(serverUserProvider) != null) const _ExportRow(),
            if (ownsAccount)
              NavRow(
                id: SemanticsIds.settingsPasswordButton,
                label: l10n.changePassword,
                onTap: () => context.push('/settings/password'),
              ),
            NavRow(
              id: SemanticsIds.homeLogoutButton,
              label: l10n.logout,
              onTap: () =>
                  ref.read(sessionControllerProvider.notifier).logout(),
            ),
            if (ownsAccount)
              NavRow(
                id: SemanticsIds.homeDeleteAccountButton,
                label: l10n.deleteAccount,
                onTap: () => showDialog<void>(
                  context: context,
                  builder: (_) =>
                      DeleteAccountDialog(hasPassword: me.hasPassword),
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        // FR-SEC-02 wording.
        Text(
          l10n.welcomeNotice,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

/// FR-SYS-08: fetches the CSV and opens the share sheet with it.
class _ExportRow extends ConsumerStatefulWidget {
  const _ExportRow();

  @override
  ConsumerState<_ExportRow> createState() => _ExportRowState();
}

class _ExportRowState extends ConsumerState<_ExportRow> {
  var _sending = false;

  Future<void> _export() async {
    if (_sending) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _sending = true);
    try {
      final file = await ref.read(exportRepositoryProvider).journalsCsv();
      await ref
          .read(fileSharerProvider)
          .shareFile(name: file.name, bytes: file.bytes, mimeType: 'text/csv');
    } catch (e) {
      // The file holds notes and amounts, so nothing about it is logged.
      messenger.showSnackBar(
        SnackBar(content: Text(rateLimitMessage(l10n, e) ?? l10n.errorGeneric)),
      );
    }
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) => NavRow(
    id: SemanticsIds.settingsExportButton,
    label: AppLocalizations.of(context).settingsExport,
    onTap: _sending ? null : _export,
  );
}

String _languageName(AppLocalizations l10n, Locale? locale) =>
    switch (locale?.languageCode) {
      'id' => l10n.languageIndonesian,
      'en' => l10n.languageEnglish,
      _ => l10n.languageSystem,
    };

class _LanguageSheet extends ConsumerWidget {
  const _LanguageSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final chosen = ref.watch(localeControllerProvider).value;
    final options = [
      (null, l10n.languageSystem, SemanticsIds.settingsLanguageSystemOption),
      (
        const Locale('id'),
        l10n.languageIndonesian,
        SemanticsIds.settingsLanguageIdOption,
      ),
      (
        const Locale('en'),
        l10n.languageEnglish,
        SemanticsIds.settingsLanguageEnOption,
      ),
    ];
    return SafeArea(
      child: RadioGroup<Locale?>(
        groupValue: chosen,
        onChanged: (value) {
          ref.read(localeControllerProvider.notifier).choose(value);
          Navigator.of(context).pop();
        },
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (locale, name, id) in options)
                Semantics(
                  container: true,
                  identifier: id,
                  child: RadioListTile<Locale?>(
                    value: locale,
                    title: Text(name),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
