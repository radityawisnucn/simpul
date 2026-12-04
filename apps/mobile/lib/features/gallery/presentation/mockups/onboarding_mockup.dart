import 'package:flutter/material.dart';

import '../../../../core/design/simpul_theme.dart';
import '../../../../core/design/tokens.g.dart';
import '../../../../core/design/widgets/allocation_ribbon.dart';
import '../../../../core/design/widgets/monogram.dart';
import '../../../../core/semantics_ids.dart';

// Gallery mockup (ADR-0014, D-60): onboarding slides SCR-M02 laid out after the
// owner's reference. Copy is a draft from DESIGN.md 8 and stays literal until
// the real screen is built in TKT-07; amounts are example data.
class OnboardingMockup extends StatefulWidget {
  const OnboardingMockup({super.key});

  @override
  State<OnboardingMockup> createState() => _OnboardingMockupState();
}

class _OnboardingMockupState extends State<OnboardingMockup> {
  final _pages = PageController();
  int _index = 0;

  static const _slides = [
    (
      'Uangmu ada di banyak rekening.',
      'Simpul lihat semuanya sekaligus.',
      'Catat saldo tiap rekening, bank atau e-wallet, di satu tempat.',
    ),
    (
      'Gajian masuk, lalu ke mana?',
      'Beri tiap rupiah satu Amplop.',
      'Dana Bebas adalah uang yang belum punya tujuan. Bagi ke Amplop sampai habis.',
    ),
    (
      'Tagihan dan kartu member.',
      'Ingat tanpa harus ingat.',
      'Simpul mengingatkan tagihan dan menyimpan kartu member, bisa dibuka tanpa internet.',
    ),
  ];

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SimpulColors>()!.tokens;
    final last = _index == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: SimpulSpace.s24),
            // Wordmark only: the logo is not designed yet (R-23).
            Text(
              'Simpul',
              style: SimpulType.title2.copyWith(color: t.textPrimary),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) => _Slide(index: i, copy: _slides[i]),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _slides.length; i++)
                  AnimatedContainer(
                    duration: SimpulMotion.base,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _index ? 20 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: i == _index ? t.primary : t.outline,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                SimpulSpace.s20,
                SimpulSpace.s24,
                SimpulSpace.s20,
                0,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Semantics(
                  identifier: SemanticsIds.onboardingNextButton,
                  child: FilledButton(
                    onPressed: () => last
                        ? Navigator.maybePop(context)
                        : _pages.nextPage(
                            duration: SimpulMotion.slow,
                            curve: Curves.easeOutCubic,
                          ),
                    child: Text(last ? 'Buat akun' : 'Lanjut'),
                  ),
                ),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.onboardingTryButton,
              child: TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: const Text('Coba tanpa akun'),
              ),
            ),
            Semantics(
              identifier: SemanticsIds.onboardingSignInButton,
              child: TextButton(
                onPressed: () => Navigator.maybePop(context),
                child: Text(
                  'Sudah punya akun? Masuk',
                  style: SimpulType.subhead.copyWith(color: t.textSecondary),
                ),
              ),
            ),
            const SizedBox(height: SimpulSpace.s8),
          ],
        ),
      ),
    );
  }
}

class _Slide extends StatelessWidget {
  const _Slide({required this.index, required this.copy});

  final int index;
  final (String, String, String) copy;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<SimpulColors>()!;
    final t = c.tokens;
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: SimpulSpace.s20),
      children: [
        const SizedBox(height: SimpulSpace.s32),
        _Hero(index: index),
        const SizedBox(height: SimpulSpace.s32),
        Text(
          copy.$1,
          textAlign: TextAlign.center,
          style: SimpulType.title1.copyWith(color: t.textSecondary),
        ),
        Text(
          copy.$2,
          textAlign: TextAlign.center,
          style: SimpulType.title1.copyWith(color: t.textPrimary),
        ),
        const SizedBox(height: SimpulSpace.s12),
        Text(
          copy.$3,
          textAlign: TextAlign.center,
          style: SimpulType.subhead.copyWith(color: t.textSecondary),
        ),
        if (index == 0) ...[
          const SizedBox(height: SimpulSpace.s16),
          Text(
            'Simpul bukan bank dan tidak memindahkan uangmu.',
            textAlign: TextAlign.center,
            style: SimpulType.footnote.copyWith(color: t.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// Real Simpul UI as the illustration, with example data labeled "Contoh".
class _Hero extends StatelessWidget {
  const _Hero({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).extension<SimpulColors>()!;
    final t = c.tokens;
    Widget row(String name, String amount, Color color) => Padding(
      padding: const EdgeInsets.symmetric(vertical: SimpulSpace.s8),
      child: Row(
        children: [
          Monogram(label: name, color: color),
          const SizedBox(width: SimpulSpace.s12),
          Expanded(
            child: Text(
              name,
              style: SimpulType.headline.copyWith(color: t.textPrimary),
            ),
          ),
          Text(
            amount,
            style: SimpulType.moneyRow.copyWith(color: t.textPrimary),
          ),
        ],
      ),
    );
    final body = switch (index) {
      0 => Column(
        children: [
          row('Bank Central Asia', 'Rp4.200.000', c.amplop[7]),
          row('GoPay', 'Rp350.000', c.amplop[1]),
          row('Bank Jago', 'Rp1.150.000', c.amplop[3]),
        ],
      ),
      1 => Container(
        padding: const EdgeInsets.all(SimpulSpace.s16),
        decoration: BoxDecoration(
          color: t.hero,
          borderRadius: BorderRadius.circular(SimpulRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dana Bebas',
              style: SimpulType.footnote.copyWith(color: t.onHero),
            ),
            Text(
              'Rp3.400.000',
              style: SimpulType.moneyLarge.copyWith(color: t.accent),
            ),
            const SizedBox(height: SimpulSpace.s12),
            AllocationRibbon(
              segments: [
                for (final (i, m) in [1500000, 900000, 600000, 400000].indexed)
                  (color: c.amplop[i * 2 % 8], minor: m),
              ],
            ),
          ],
        ),
      ),
      _ => Column(
        children: [
          row('Listrik PLN', 'Rp450.000', c.amplop[3]),
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              margin: const EdgeInsets.only(left: 52),
              padding: const EdgeInsets.symmetric(
                horizontal: SimpulSpace.s8,
                vertical: SimpulSpace.s2,
              ),
              decoration: BoxDecoration(
                color: t.warningContainer,
                borderRadius: BorderRadius.circular(SimpulRadius.xs),
              ),
              child: Text(
                '3 hari lagi',
                style: SimpulType.caption.copyWith(color: t.onWarningContainer),
              ),
            ),
          ),
          const SizedBox(height: SimpulSpace.s8),
          row('Kartu Indomaret', '•••• 4821', c.amplop[0]),
        ],
      ),
    };
    return Container(
      padding: const EdgeInsets.all(SimpulSpace.s16),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(SimpulRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Contoh',
            style: SimpulType.caption.copyWith(color: t.textSecondary),
          ),
          const SizedBox(height: SimpulSpace.s8),
          body,
        ],
      ),
    );
  }
}
