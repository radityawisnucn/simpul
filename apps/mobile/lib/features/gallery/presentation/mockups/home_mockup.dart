import 'package:flutter/material.dart';

import '../../../../core/design/simpul_theme.dart';
import '../../../../core/design/tokens.g.dart';
import '../../../../core/design/widgets/amplop_row.dart';
import '../../../../core/design/widgets/free_funds_banner.dart';
import '../../../../core/design/widgets/monogram.dart';
import '../../../../core/design/widgets/nav_pill.dart';
import '../../../../core/design/widgets/stat_tile.dart';
import '../../../../core/semantics_ids.dart';

// Gallery mockup (ADR-0014, D-56, D-60): Home SCR-M12 laid out after the
// owner's reference. Literal copy and example data until TKT-07+ builds it.
class HomeMockup extends StatefulWidget {
  const HomeMockup({super.key});

  @override
  State<HomeMockup> createState() => _HomeMockupState();
}

class _HomeMockupState extends State<HomeMockup> {
  int _tab = 0;

  void _example(String what) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text('Contoh: $what ditekan')));

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<SimpulColors>()!;
    final t = c.tokens;
    Widget section(String title, {String? action}) => Padding(
      padding: const EdgeInsets.fromLTRB(
        SimpulSpace.s20,
        SimpulSpace.s24,
        SimpulSpace.s8,
        SimpulSpace.s8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: SimpulType.headline.copyWith(color: t.textPrimary),
            ),
          ),
          if (action != null)
            TextButton(onPressed: () => _example(action), child: Text(action)),
        ],
      ),
    );
    Widget group(List<Widget> children) => Container(
      margin: const EdgeInsets.symmetric(horizontal: SimpulSpace.s20),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(SimpulRadius.lg),
      ),
      child: Column(children: children),
    );
    Widget bill(
      String name,
      String due,
      String amount,
      Color color,
      bool soon,
    ) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SimpulSpace.s20,
        vertical: SimpulSpace.s12,
      ),
      child: Row(
        children: [
          Monogram(label: name, color: color),
          const SizedBox(width: SimpulSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: SimpulType.headline.copyWith(color: t.textPrimary),
                ),
                Text(
                  due,
                  style: SimpulType.subhead.copyWith(color: t.textSecondary),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                amount,
                style: SimpulType.moneyRow.copyWith(color: t.textPrimary),
              ),
              if (soon)
                Container(
                  margin: const EdgeInsets.only(top: SimpulSpace.s4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: SimpulSpace.s8,
                    vertical: SimpulSpace.s2,
                  ),
                  decoration: BoxDecoration(
                    color: t.warningContainer,
                    borderRadius: BorderRadius.circular(SimpulRadius.xs),
                  ),
                  child: Text(
                    'Segera',
                    style: SimpulType.caption.copyWith(
                      color: t.onWarningContainer,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 120),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    SimpulSpace.s20,
                    SimpulSpace.s12,
                    SimpulSpace.s20,
                    0,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SimpulSpace.s8,
                      vertical: SimpulSpace.s4,
                    ),
                    decoration: BoxDecoration(
                      color: t.surface,
                      borderRadius: BorderRadius.circular(32),
                    ),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 20,
                          backgroundColor: t.primaryContainer,
                          child: Icon(
                            Icons.person_outline,
                            color: t.onPrimaryContainer,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            'Selamat pagi',
                            textAlign: TextAlign.center,
                            style: SimpulType.callout.copyWith(
                              color: t.textPrimary,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Notifikasi',
                          onPressed: () => _example('Notifikasi'),
                          icon: Icon(
                            Icons.notifications_none,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                section('Periode ini'),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SimpulSpace.s20,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SimpulSpace.s12,
                        vertical: SimpulSpace.s4,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(color: t.outline),
                        borderRadius: BorderRadius.circular(SimpulRadius.sm),
                      ),
                      child: Text(
                        '25 Nov – 24 Des',
                        style: SimpulType.footnote.copyWith(
                          color: t.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: SimpulSpace.s12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: SimpulSpace.s20,
                  ),
                  child: FreeFundsBanner(
                    amountMinor: 1240000,
                    currency: 'IDR',
                    segments: [
                      for (final (i, m) in [1500000, 900000, 600000].indexed)
                        (color: c.amplop[i * 3 % 8], minor: m),
                    ],
                    onAllocate: () => _example('Alokasikan'),
                    onFix: () => _example('Perbaiki'),
                  ),
                ),
                const SizedBox(height: SimpulSpace.s12),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: SimpulSpace.s20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: StatTile(
                          icon: Icons.today_outlined,
                          label: 'Rata-rata per hari',
                          value: 'Rp85.000',
                        ),
                      ),
                      SizedBox(width: SimpulSpace.s12),
                      Expanded(
                        child: StatTile(
                          icon: Icons.hourglass_empty,
                          label: 'Sampai gajian',
                          value: '12 hari',
                        ),
                      ),
                    ],
                  ),
                ),
                section('Amplop', action: 'Lihat semua'),
                group([
                  AmplopRow(
                    name: 'Makan harian',
                    color: c.amplop[1],
                    spentMinor: 650000,
                    budgetMinor: 1500000,
                    currency: 'IDR',
                  ),
                  AmplopRow(
                    name: 'Transport',
                    color: c.amplop[2],
                    spentMinor: 380000,
                    budgetMinor: 600000,
                    currency: 'IDR',
                  ),
                  AmplopRow(
                    name: 'Dana darurat',
                    color: c.amplop[6],
                    spentMinor: 0,
                    budgetMinor: 5000000,
                    currency: 'IDR',
                  ),
                ]),
                section('Tagihan minggu ini'),
                group([
                  bill(
                    'Listrik PLN',
                    'Jatuh tempo 8 Des',
                    'Rp450.000',
                    c.amplop[3],
                    true,
                  ),
                  bill(
                    'Internet',
                    'Jatuh tempo 11 Des',
                    'Rp350.000',
                    c.amplop[0],
                    false,
                  ),
                ]),
              ],
            ),
          ),
          Positioned(
            left: SimpulSpace.s20,
            right: SimpulSpace.s20,
            bottom: SimpulSpace.s20,
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: NavPill(
                      labels: const ['Home', 'Amplop', 'Kekayaan', 'Lainnya'],
                      icons: const [
                        Icons.home_outlined,
                        Icons.mail_outline,
                        Icons.account_balance_wallet_outlined,
                        Icons.more_horiz,
                      ],
                      selected: _tab,
                      onSelect: (i) => setState(() => _tab = i),
                    ),
                  ),
                  const SizedBox(width: SimpulSpace.s8),
                  Semantics(
                    identifier: SemanticsIds.navAddButton,
                    button: true,
                    label: 'Tambah transaksi',
                    child: Material(
                      color: t.hero,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _example('Tambah transaksi'),
                        child: SizedBox.square(
                          dimension: 68,
                          child: Icon(Icons.add, color: t.onHero, size: 28),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
