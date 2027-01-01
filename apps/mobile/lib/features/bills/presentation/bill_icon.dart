import 'package:flutter/material.dart';

import '../../../core/design/tokens.dart';
import 'brand_marks.dart';

// What a bill looks like is guessed from its name (ADR-0052). Names are lower
// case, apart by commas, and match whole words. To add a service or a thing,
// add a line.

const _brands = <(BrandMark, String)>[
  (netflixMark, 'netflix'),
  (spotifyMark, 'spotify'),
  (youtubeMark, 'youtube, yt premium'),
  (youtubeMusicMark, 'youtube music, yt music'),
  (icloudMark, 'icloud'),
  // Not "apple" or "google" alone: their Pay is a wallet.
  (appleMark, 'apple one, apple music, apple tv, apple arcade, applecare'),
  (googleMark, 'google one, google workspace, google drive, google storage'),
  (googlePlayMark, 'google play'),
  (crunchyrollMark, 'crunchyroll'),
  (twitchMark, 'twitch'),
  (playstationMark, 'playstation, ps plus, psn'),
  (steamMark, 'steam'),
  (notionMark, 'notion'),
  (githubMark, 'github'),
  (dropboxMark, 'dropbox'),
  (telegramMark, 'telegram'),
  (zoomMark, 'zoom'),
  (nordvpnMark, 'nordvpn, nord vpn'),
  (gojekMark, 'gojek, gofood, goride, gocar'),
  (shopeeMark, 'shopee, shopeefood'),
  (xMark, 'x premium, twitter'),
  (stravaMark, 'strava'),
];

/// The first line that matches wins: "asuransi mobil" is an insurance.
const _things = <(IconData, String)>[
  (
    Icons.health_and_safety_outlined,
    'bpjs, asuransi, insurance, prudential, allianz, axa, manulife',
  ),
  (
    Icons.home_outlined,
    'kos, kost, kosan, kontrakan, kpr, mortgage, apartemen, apartment',
  ),
  (
    Icons.wifi,
    'internet, wifi, wi fi, indihome, biznet, myrepublic, first media, '
        'iconnet, broadband',
  ),
  (Icons.bolt, 'listrik, pln, electricity, power bill'),
  (Icons.water_drop_outlined, 'air, pdam, pam, water'),
  (
    Icons.smartphone,
    'pulsa, paket data, kuota, telkomsel, indosat, im3, xl, axis, smartfren, '
        'by u, hp, phone, mobile',
  ),
  (Icons.propane_tank_outlined, 'gas, elpiji, lpg, pgn'),
  (
    Icons.school_outlined,
    'spp, sekolah, kuliah, ukt, les, kursus, school, tuition, course',
  ),
  (Icons.fitness_center, 'gym, fitness, pilates, yoga'),
  (
    Icons.smart_display_outlined,
    'streaming, tv, disney, prime video, hbo, max, vidio, viu, wetv, iqiyi',
  ),
  (Icons.music_note_outlined, 'musik, music, joox, tidal, deezer'),
  (Icons.sports_esports_outlined, 'game, games, gaming, xbox, nintendo'),
  (Icons.cloud_outlined, 'cloud, storage, hosting, domain, vpn'),
  (Icons.payments_outlined, 'gaji, salary, honor, payroll'),
  (
    Icons.credit_card,
    'kartu kredit, credit card, cicilan, kredit, pinjaman, '
        'paylater, loan',
  ),
  (Icons.receipt_long_outlined, 'pajak, pbb, stnk, tax'),
  (Icons.delete_outline, 'sampah, trash, garbage'),
  (Icons.local_parking, 'parkir, parking'),
  (Icons.directions_car_outlined, 'mobil, car'),
  (Icons.two_wheeler, 'motor, motorcycle'),
  (Icons.volunteer_activism_outlined, 'donasi, zakat, sedekah, donation'),
  (Icons.child_care, 'daycare, popok, anak'),
  (Icons.cleaning_services_outlined, 'laundry, kebersihan, cleaning'),
  // Last: "listrik rumah" is electricity and "sewa mobil" a car.
  (Icons.home_outlined, 'rumah, sewa, rent, house'),
];

final allBrands = [for (final (mark, _) in _brands) mark];

String _words(String name) =>
    ' ${name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim()} ';

/// The mark of the service [name] speaks of; of two, the longer name.
BrandMark? brandOf(String name) {
  final words = _words(name);
  BrandMark? found;
  var length = 0;
  for (final (mark, names) in _brands) {
    for (final n in names.split(', ')) {
      if (n.length > length && words.contains(' $n ')) {
        (found, length) = (mark, n.length);
      }
    }
  }
  return found;
}

/// The icon of an ordinary bill called [name].
IconData? thingOf(String name) {
  final words = _words(name);
  for (final (icon, names) in _things) {
    if (names.split(', ').any((n) => words.contains(' $n '))) return icon;
  }
  return null;
}

/// [color], as much darker as white words on it need.
Color deepened(Color color) {
  var c = color;
  while (1.05 / (c.computeLuminance() + 0.05) < 4.5) {
    c = Color.lerp(c, Palet.tinta, 0.08)!;
  }
  return c;
}

/// The colour of a bill in the stack of cards and in the year: the service's,
/// or [otherwise].
Color billColor(String name, Color otherwise) => switch (brandOf(name)) {
  final mark? => deepened(Color(mark.color)),
  null => otherwise,
};
