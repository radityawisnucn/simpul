import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const _folder = 'assets/cards/';

/// Draws the plain coloured card even where the bank has art (ADR-0029).
const plainDesign = 'plain';

/// The colour a Wallet has until the user picks one: the brand colour shows.
const unsetCardColor = '#1F6FEB';

/// Names of the card designs in this build, e.g. `bca-kk-visa-black`; empty in
/// a build without the art. Built by `scripts/build-card-art.py`.
final cardArtProvider = FutureProvider<List<String>>((ref) async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  return [
    for (final path in manifest.listAssets())
      if (path.startsWith(_folder) && path.endsWith('.webp'))
        path.substring(_folder.length, path.length - '.webp'.length),
  ];
});

String cardArtPath(String design) => '$_folder$design.webp';

bool isCreditDesign(String design) => design.contains('-kk-');

/// The designs of one bank, debit cards first.
List<String> designsOf(String bank, List<String> art) => [
  for (final credit in const [false, true])
    for (final d in art)
      if (d.startsWith('$bank-') && isCreditDesign(d) == credit) d,
];

/// Banks without debit art, whose first credit card is a partner's.
const _everyday = {
  'mandiri': 'mandiri-kk-livin-everyday',
  'sinarmas': 'sinarmas-kk-platinum',
};

/// What a Wallet shows: the design picked while this build has it, else the
/// bank's everyday one; null is the plain card.
String? designFor(String bank, String? picked, List<String> art) {
  if (picked == plainDesign) return null;
  if (picked != null && art.contains(picked)) return picked;
  final everyday = _everyday[bank];
  if (art.contains(everyday)) return everyday;
  return designsOf(bank, art).firstOrNull;
}

/// "bca-kk-visa-black" reads "Visa Black".
String designLabel(String design) {
  const drop = {'kk', 'debit', 'card', 'ss'};
  final words = design.split('-').skip(1).toList();
  final kept = words.where((w) => !drop.contains(w)).toList();
  return [
    for (final w in kept.isEmpty ? words : kept)
      w.length <= 3
          ? w.toUpperCase()
          : '${w[0].toUpperCase()}${w.substring(1)}',
  ].join(' ');
}
