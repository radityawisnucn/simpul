import 'package:flutter/material.dart';

import '../../semantics_ids.dart';
import '../simpul_theme.dart';
import '../tokens.g.dart';

/// Floating bottom navigation (D-60): dark pill, every tab labeled (HIG),
/// the active tab is a yellow pill with ink text.
class NavPill extends StatelessWidget {
  const NavPill({
    super.key,
    required this.labels,
    required this.icons,
    required this.selected,
    required this.onSelect,
  });

  final List<String> labels;
  final List<IconData> icons;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    return Container(
      padding: const EdgeInsets.all(SimpulSpace.s8),
      decoration: BoxDecoration(
        color: t.navBar,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                identifier: SemanticsIds.navTab(i),
                selected: i == selected,
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(32),
                  onTap: () => onSelect(i),
                  child: AnimatedContainer(
                    duration: SimpulMotion.base,
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(
                      vertical: SimpulSpace.s8,
                    ),
                    decoration: BoxDecoration(
                      color: i == selected ? t.accent : t.navBar,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          icons[i],
                          size: 20,
                          color: i == selected ? t.onAccent : t.onNavBar,
                        ),
                        const SizedBox(height: SimpulSpace.s2),
                        Text(
                          labels[i],
                          maxLines: 1,
                          overflow: TextOverflow.visible,
                          softWrap: false,
                          style: SimpulType.caption.copyWith(
                            color: i == selected ? t.onAccent : t.onNavBar,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
