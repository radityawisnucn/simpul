import 'package:flutter/material.dart';

import '../../../core/design/simpul_theme.dart';
import '../../../core/design/tokens.g.dart';
import '../../../core/design/widgets/amount_numpad.dart';
import '../../../core/design/widgets/amplop_row.dart';
import '../../../core/design/widgets/feedback.dart';
import '../../../core/design/widgets/monogram.dart';
import '../../../core/design/widgets/picker_sheet.dart';
import '../../../core/design/widgets/empty_state.dart';
import '../../../core/design/widgets/free_funds_banner.dart';
import '../../../core/semantics_ids.dart';
import 'mockups/home_mockup.dart';
import 'mockups/onboarding_mockup.dart';

// Developer-only screen (debug builds, ADR-0014): its own labels are literal,
// not ARB strings, because no user ever sees them. Amounts are example data.
class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  bool _dark = false;
  bool _largeText = false;
  bool _english = false;
  int _amount = 0;

  @override
  Widget build(BuildContext context) {
    final brightness = _dark ? Brightness.dark : Brightness.light;
    final mq = MediaQuery.of(context);
    // Indonesian is the primary language; review it first whatever the device says.
    return Localizations.override(
      context: context,
      locale: Locale(_english ? 'en' : 'id'),
      child: Theme(
        data: simpulTheme(brightness),
        child: MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(_largeText ? 2 : 1)),
          child: Builder(builder: _content),
        ),
      ),
    );
  }

  /// Pushes a mockup full screen with the gallery's theme, language and text
  /// size (the route sits above the gallery's overrides).
  void _open(BuildContext context, Widget screen) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final mq = MediaQuery.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (route) => Localizations.override(
          context: route,
          locale: locale,
          child: Theme(
            data: theme,
            child: MediaQuery(data: mq, child: screen),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context) {
    final c = Theme.of(context).extension<SimpulColors>()!;
    final t = c.tokens;
    void tapped(String what) => ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Contoh: $what ditekan')));
    final segments = [
      for (final (i, m) in [1500000, 900000, 600000, 400000].indexed)
        (color: c.amplop[i], minor: m),
    ];
    Widget section(String title) => Padding(
      padding: const EdgeInsets.fromLTRB(
        SimpulSpace.s20,
        SimpulSpace.s32,
        SimpulSpace.s20,
        SimpulSpace.s12,
      ),
      child: Text(
        title,
        style: SimpulType.title2.copyWith(color: t.textPrimary),
      ),
    );
    Widget padded(Widget w) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SimpulSpace.s20,
        vertical: SimpulSpace.s8,
      ),
      child: w,
    );
    Widget toggle(String id, String label, bool value, ValueChanged<bool> on) =>
        Semantics(
          identifier: id,
          child: SwitchListTile(
            title: Text(label),
            value: value,
            onChanged: (v) => setState(() => on(v)),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Galeri desain'),
        backgroundColor: t.background,
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: SimpulSpace.s48),
        children: [
          toggle(
            SemanticsIds.galleryDarkToggle,
            'Mode gelap',
            _dark,
            (v) => _dark = v,
          ),
          toggle(
            SemanticsIds.galleryTextScaleToggle,
            'Teks 2×',
            _largeText,
            (v) => _largeText = v,
          ),
          toggle(
            SemanticsIds.galleryEnglishToggle,
            'Bahasa Inggris',
            _english,
            (v) => _english = v,
          ),
          section('Mockup layar (data contoh)'),
          for (final (id, label, screen) in [
            (
              SemanticsIds.galleryOnboardingButton,
              'Onboarding (3 slide)',
              const OnboardingMockup(),
            ),
            (SemanticsIds.galleryHomeButton, 'Home', const HomeMockup()),
          ])
            padded(
              Semantics(
                identifier: id,
                child: OutlinedButton(
                  onPressed: () => _open(context, screen),
                  child: Text(label),
                ),
              ),
            ),
          section('Komponen (data contoh)'),
          for (final amount in [1240000, 0, -45000])
            padded(
              FreeFundsBanner(
                amountMinor: amount,
                currency: 'IDR',
                segments: amount == 0 ? segments : segments.sublist(0, 3),
                onAllocate: () => tapped('Alokasikan'),
                onFix: () => tapped('Perbaiki'),
              ),
            ),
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
            spentMinor: 1100000,
            budgetMinor: 1000000,
            currency: 'IDR',
          ),
          AmplopRow(
            name: 'Dana darurat',
            color: c.amplop[6],
            spentMinor: 0,
            budgetMinor: 1234567890123,
            currency: 'IDR',
          ),
          padded(
            Semantics(
              identifier: SemanticsIds.galleryPrimaryButton,
              child: FilledButton(
                onPressed: () => tapped('Simpan'),
                child: const Text('Simpan'),
              ),
            ),
          ),
          padded(
            Semantics(
              identifier: SemanticsIds.galleryDisabledButton,
              child: const FilledButton(onPressed: null, child: Text('Simpan')),
            ),
          ),
          padded(
            Semantics(
              identifier: SemanticsIds.gallerySecondaryButton,
              child: OutlinedButton(
                onPressed: () => tapped('Batal'),
                child: const Text('Batal'),
              ),
            ),
          ),
          padded(
            Semantics(
              identifier: SemanticsIds.galleryTextButton,
              child: TextButton(
                onPressed: () => tapped('Lihat semua'),
                child: const Text('Lihat semua'),
              ),
            ),
          ),
          padded(
            EmptyState(
              line1: 'Belum ada Amplop.',
              line2: 'Buat Amplop pertamamu.',
              actionLabel: 'Buat Amplop',
              actionId: SemanticsIds.galleryEmptyStateButton,
              onAction: () => tapped('Buat Amplop'),
            ),
          ),
          section('Entri dan status (data contoh)'),
          padded(
            Row(
              children: [
                for (final (i, name) in [
                  'Bank Central Asia',
                  'GoPay',
                  'Bank Jago',
                  'Tunai',
                ].indexed) ...[
                  Monogram(label: name, color: c.amplop[(i * 3) % 8]),
                  const SizedBox(width: SimpulSpace.s8),
                ],
              ],
            ),
          ),
          padded(
            AmountNumpad(
              minor: _amount,
              currency: 'IDR',
              availableMinor: 2500000,
              onChanged: (v) => setState(() => _amount = v),
            ),
          ),
          padded(
            Semantics(
              identifier: SemanticsIds.galleryPickerButton,
              child: OutlinedButton(
                onPressed: () async {
                  final picked = await showPickerSheet<String>(
                    context,
                    title: 'Pilih Rekening',
                    groups: [
                      PickerGroup('Bank', [
                        PickerItem(
                          value: 'BCA Tahapan',
                          title: 'BCA Tahapan',
                          subtitle: 'Rp2.500.000',
                          color: c.amplop[7],
                        ),
                        PickerItem(
                          value: 'Jago Utama',
                          title: 'Jago Utama',
                          subtitle: 'Rp840.000',
                          color: c.amplop[3],
                        ),
                      ]),
                      PickerGroup('E-wallet', [
                        PickerItem(
                          value: 'GoPay',
                          title: 'GoPay',
                          subtitle: 'Rp120.000',
                          color: c.amplop[1],
                        ),
                      ]),
                    ],
                  );
                  if (picked != null) tapped(picked);
                },
                child: const Text('Buka pemilih Rekening'),
              ),
            ),
          ),
          padded(
            Semantics(
              identifier: SemanticsIds.galleryUndoButton,
              child: OutlinedButton(
                onPressed: () => showUndoSnackBar(
                  context,
                  message: 'Transaksi tersimpan',
                  onUndo: () => tapped('Batalkan'),
                ),
                child: const Text('Simpan dengan Batalkan'),
              ),
            ),
          ),
          padded(StaleRateCaption(date: DateTime(2026, 12, 2))),
          const OfflineBanner(),
          const SkeletonList(rows: 2),
          ErrorState(
            message: 'Gagal memuat Amplop.',
            requestId: 'req_contoh',
            onRetry: () => tapped('Coba lagi'),
          ),
          section('Warna'),
          for (final e in t.byRole.entries)
            padded(_Swatch(name: e.key, color: e.value, text: t.textPrimary)),
          section('Warna Amplop'),
          padded(
            Wrap(
              spacing: SimpulSpace.s8,
              runSpacing: SimpulSpace.s8,
              children: [
                for (final a in c.amplop)
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: a,
                      borderRadius: BorderRadius.circular(SimpulRadius.sm),
                    ),
                    child: Text(
                      'Aa',
                      style: SimpulType.headline.copyWith(color: t.onAmplop),
                    ),
                  ),
              ],
            ),
          ),
          section('Tipografi'),
          for (final (name, style) in [
            ('largeTitle', SimpulType.largeTitle),
            ('title1', SimpulType.title1),
            ('title2', SimpulType.title2),
            ('headline', SimpulType.headline),
            ('body', SimpulType.body),
            ('callout', SimpulType.callout),
            ('subhead', SimpulType.subhead),
            ('footnote', SimpulType.footnote),
            ('caption', SimpulType.caption),
            ('moneyHero', SimpulType.moneyHero),
            ('moneyLarge', SimpulType.moneyLarge),
            ('moneyRow', SimpulType.moneyRow),
          ])
            padded(
              Text(
                name.startsWith('money')
                    ? '$name Rp1.240.000'
                    : '$name Dana Bebas',
                style: style.copyWith(color: t.textPrimary),
              ),
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.name, required this.color, required this.text});

  final String name;
  final Color color;
  final Color text;

  @override
  Widget build(BuildContext context) {
    final hex = color.toARGB32().toRadixString(16).substring(2).toUpperCase();
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: text.withValues(alpha: 0.2)),
            borderRadius: BorderRadius.circular(SimpulRadius.sm),
          ),
        ),
        const SizedBox(width: SimpulSpace.s12),
        Expanded(
          child: Text(
            '$name  #$hex',
            style: SimpulType.subhead.copyWith(color: text),
          ),
        ),
      ],
    );
  }
}
