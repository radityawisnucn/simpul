import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';
import '../semantics_ids.dart';
import 'motion.dart';
import 'tokens.dart';

/// What a message is about; [over] is recorded, but past a limit.
enum MessageTone { done, over, info, failed }

typedef MessageAction = ({String id, String label, VoidCallback onTap});

/// The one short message of the app, a card that floats above the navigation
/// bar (ADR-0082). It takes the place of the last one. Take [messenger] before
/// an await or a page that closes.
void showMessage(
  ScaffoldMessengerState messenger,
  String title, {
  String? body,
  IconData? icon,
  Color? color,
  MessageTone tone = MessageTone.done,
  List<MessageAction> actions = const [],
}) {
  final failed = tone == MessageTone.failed;
  final media = MediaQuery.of(messenger.context);
  final time = Duration(seconds: actions.isEmpty ? 4 : 7);
  // A screen reader needs longer than that to find the action.
  final stays = failed || actions.isNotEmpty && media.accessibleNavigation;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        padding: EdgeInsets.zero,
        // Room for the shadow.
        clipBehavior: Clip.none,
        persist: stays,
        duration: time,
        content: _Card(
          title: title,
          body: body,
          icon: icon,
          color: color,
          tone: tone,
          actions: actions,
          close: messenger.hideCurrentSnackBar,
          time: stays || actions.isEmpty ? null : time,
        ),
      ),
    );
}

/// Something did not work: [why] says what to do next.
void showFailure(
  ScaffoldMessengerState messenger,
  String why, {
  List<MessageAction> actions = const [],
}) => showMessage(
  messenger,
  AppLocalizations.of(messenger.context).messageFailed,
  body: why,
  tone: MessageTone.failed,
  actions: actions,
);

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.body,
    required this.icon,
    required this.color,
    required this.tone,
    required this.actions,
    required this.close,
    required this.time,
  });

  final String title;
  final String? body;
  final IconData? icon;
  final Color? color;
  final MessageTone tone;
  final List<MessageAction> actions;
  final VoidCallback close;

  /// How long it is there; null draws no thread.
  final Duration? time;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context);
    final failed = tone == MessageTone.failed;
    final buttons = [
      for (final a in actions)
        Semantics(
          container: true,
          identifier: a.id,
          child: PressScale(
            child: FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                textStyle: theme.textTheme.titleSmall,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () {
                close();
                a.onTap();
              },
              child: Text(a.label),
            ),
          ),
        ),
    ];
    // One short action fits beside the words; more go under them.
    final beside =
        buttons.length == 1 &&
        !failed &&
        MediaQuery.textScalerOf(context).scale(10) <= 13;
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 2,
      children: [
        Text(title, style: theme.textTheme.titleSmall),
        if (body case final b?)
          Text(
            b,
            style: theme.textTheme.bodySmall!.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
      ],
    );
    return Semantics(
      container: true,
      identifier: SemanticsIds.messageCard,
      child: Container(
        decoration: BoxDecoration(
          color: dark ? WarnaDark.surfaceAlt : Warna.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colors.outlineVariant),
          // It lies over the page, so it has to stand off it.
          boxShadow: const [
            BoxShadow(
              color: Color(0x33000000),
              blurRadius: 20,
              offset: Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            Row(
              spacing: 12,
              children: [
                _Badge(icon: icon, color: color, tone: tone),
                Expanded(child: words),
                if (beside) buttons.single,
                if (failed)
                  Semantics(
                    container: true,
                    identifier: SemanticsIds.messageCloseButton,
                    child: IconButton(
                      onPressed: close,
                      tooltip: l10n.close,
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ),
              ],
            ),
            if (buttons.isNotEmpty && !beside)
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: buttons,
              ),
            if (time != null && !MediaQuery.disableAnimationsOf(context))
              TweenAnimationBuilder(
                tween: Tween(begin: 1.0, end: 0.0),
                duration: time!,
                builder: (context, left, _) => MessageThread(left: left),
              ),
          ],
        ),
      ),
    );
  }
}

/// The icon of what was recorded, with a small mark that says how it went.
class _Badge extends StatelessWidget {
  const _Badge({required this.icon, required this.color, required this.tone});

  final IconData? icon;
  final Color? color;
  final MessageTone tone;

  @override
  Widget build(BuildContext context) {
    final (fill, own, mark) = switch (tone) {
      MessageTone.done => (
        Theme.of(context).colorScheme.primary,
        Icons.check,
        icon == null ? null : Icons.check,
      ),
      MessageTone.over => (
        Palet.dataPlum,
        Icons.arrow_upward,
        icon == null ? null : Icons.arrow_upward,
      ),
      MessageTone.info => (Palet.dataBatuBiru, Icons.info_outline, null),
      MessageTone.failed => (Palet.bahayaTerang, Icons.priority_high, null),
    };
    return Semantics(
      // The check is all that says so on screen.
      label: tone == MessageTone.done
          ? AppLocalizations.of(context).messageDone
          : null,
      child: SizedBox.square(
        dimension: 46,
        child: Stack(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color ?? fill,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon ?? own, size: 22, color: Palet.putih),
            ),
            if (mark != null)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: const BoxDecoration(
                    color: Palet.putih,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: Color(0x33000000), blurRadius: 3),
                    ],
                  ),
                  child: Icon(mark, size: 12, color: Palet.tinta),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A thread with a bead at its end, as long as what is [left] of 1.
class MessageThread extends StatelessWidget {
  const MessageThread({super.key, required this.left});

  final double left;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size.fromHeight(6),
      painter: _Thread(
        left,
        Theme.of(context).colorScheme.primary,
        Theme.of(context).colorScheme.outlineVariant,
      ),
    ),
  );
}

class _Thread extends CustomPainter {
  const _Thread(this.left, this.ink, this.rest);

  final double left;
  final Color ink;
  final Color rest;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    const bead = 3.0;
    final end = bead + (size.width - 2 * bead) * left;
    final line = Paint()
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(bead, y),
        Offset(size.width - bead, y),
        line..color = rest,
      )
      ..drawLine(Offset(bead, y), Offset(end, y), line..color = ink)
      ..drawCircle(Offset(end, y), bead, Paint()..color = ink);
  }

  @override
  bool shouldRepaint(_Thread old) =>
      old.left != left || old.ink != ink || old.rest != rest;
}
