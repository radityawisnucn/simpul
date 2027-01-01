import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/design/sheet.dart';
import '../../../core/design/tokens.dart';
import '../../../core/semantics_ids.dart';
import '../../../core/share_picture.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/streak.dart';
import 'flame.dart';

/// Shows the picture of [streak] as it will be sent, then hands it to the
/// share sheet (ADR-0080).
Future<void> showShareStreakSheet(BuildContext context, Streak streak) =>
    showSimpulSheet<void>(context, (_) => _ShareStreakSheet(streak));

class _ShareStreakSheet extends ConsumerStatefulWidget {
  const _ShareStreakSheet(this.streak);

  final Streak streak;

  @override
  ConsumerState<_ShareStreakSheet> createState() => _ShareStreakSheetState();
}

class _ShareStreakSheetState extends ConsumerState<_ShareStreakSheet> {
  final _picture = GlobalKey();
  var _square = false;
  var _sending = false;

  Future<void> _share() async {
    setState(() => _sending = true);
    await sharePicture(
      context,
      ref,
      picture: _picture,
      name: 'simpul-streak-${widget.streak.current}.png',
    );
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return SheetBody(
      header: SheetHeader(
        closeId: SemanticsIds.streakShareCloseButton,
        onClose: () => Navigator.pop(context),
        middle: Text(l10n.streakShareTitle, style: theme.textTheme.titleMedium),
      ),
      children: [
        Center(
          // Round here only: what is sent fills its frame.
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: RepaintBoundary(
              key: _picture,
              child: _Picture(widget.streak, square: _square),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Semantics(
          identifier: SemanticsIds.streakShareSquareSwitch,
          child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            title: Text(l10n.streakShareSquare),
            subtitle: Text(l10n.streakShareNote),
            value: _square,
            onChanged: (v) => setState(() => _square = v),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          identifier: SemanticsIds.streakShareSendButton,
          child: FilledButton(
            onPressed: _sending ? null : _share,
            child: Text(l10n.goalShareSend),
          ),
        ),
      ],
    );
  }
}

/// The same in both themes, and with large text: it is a picture.
class _Picture extends StatelessWidget {
  const _Picture(this.streak, {required this.square});

  final Streak streak;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final since = streak.reachedOn(1)!;
    return MediaQuery.withNoTextScaling(
      child: Container(
        width: square ? 300 : 236,
        height: square ? 300 : 420,
        padding: EdgeInsets.symmetric(vertical: square ? 18 : 36),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [WarnaDark.heroFrom, Palet.amethyst950],
          ),
        ),
        child: Column(
          children: [
            const Spacer(),
            ExcludeSemantics(
              child: Flame(
                level: StreakLevel.of(streak.current),
                size: square ? 84 : 128,
                on: Brightness.dark,
              ),
            ),
            Text(
              '${streak.current}',
              style: text.displayLarge!.copyWith(
                color: Palet.putih,
                fontWeight: FontWeight.w700,
                height: 1.1,
              ),
            ),
            Text(
              l10n.streakShareLine(streak.current),
              style: text.titleMedium!.copyWith(color: Palet.putih),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.streakSince(
                DateFormat.yMMMMd(l10n.localeName).format(since),
              ),
              style: text.bodySmall!.copyWith(color: WarnaDark.onHeroSub),
            ),
            const Spacer(),
            Text(
              'Simpul',
              style: text.titleMedium!.copyWith(color: Palet.putih),
            ),
          ],
        ),
      ),
    );
  }
}
