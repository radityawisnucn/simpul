import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/design/simpul_page.dart';
import '../core/semantics_ids.dart';
import '../l10n/gen/app_localizations.dart';

/// A place drawn in the mockups whose ticket has not landed yet.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => SimpulPage(
    title: title,
    backId: SemanticsIds.comingSoonBackButton,
    onBack: context.canPop() ? () => context.pop() : null,
    children: [
      Semantics(
        identifier: SemanticsIds.comingSoonText,
        child: Text(AppLocalizations.of(context).comingSoon),
      ),
    ],
  );
}
