/// What a bill is, guessed from its name (ADR-0073): the category its payments
/// take, how often it comes and which way the money goes. A guess fills the
/// form and can be changed. To know another one, add it to a line.
library;

import 'bill.dart';

typedef BillGuess = ({String category, BillCycle cycle, BillKind kind});

/// Names are whole words, apart by commas; of two that match, the longer one
/// counts: "gaji art" is a helper, "gaji" income.
const _names = {
  'subscriptions.video':
      'netflix, youtube, youtube premium, yt premium, disney, hotstar, hbo, '
      'max, prime video, amazon prime, vidio, viu, wetv, iqiyi, crunchyroll, '
      'twitch, apple tv, mola, catchplay, bstation, mubi, streaming, tv kabel',
  'subscriptions.music':
      'spotify, youtube music, yt music, apple music, joox, tidal, deezer, '
      'soundcloud, langitmusik',
  'subscriptions.cloud':
      'icloud, google one, google drive, google storage, dropbox, onedrive, '
      'apple one, mega, cloud, storage',
  'subscriptions.software':
      'chatgpt, openai, claude, anthropic, gemini, perplexity, midjourney, '
      'copilot, cursor, notion, github, canva, figma, adobe, photoshop, '
      'microsoft 365, office 365, google workspace, zoom, telegram, x premium, '
      'twitter, linkedin, strava, duolingo, grammarly, capcut, nordvpn, '
      'nord vpn, expressvpn, vpn, 1password, bitwarden, applecare, tinder, '
      'bumble, langganan, subscription',
  'entertainment.games':
      'playstation, ps plus, psn, xbox, game pass, nintendo, steam, '
      'apple arcade, roblox, game, games, gaming',
  'internet.home':
      'internet, wifi, wi fi, indihome, biznet, myrepublic, first media, '
      'iconnet, mnc play, cbn, oxygen, starlink, broadband',
  'internet.mobile':
      'pulsa, paket data, kuota, telkomsel, halo, indosat, im3, xl, axis, tri, '
      'smartfren, by u, phone, mobile',
  'bills_utilities.electricity':
      'listrik, pln, token listrik, electricity, power bill',
  'bills_utilities.water': 'air, pdam, pam, palyja, water',
  'bills_utilities.gas': 'gas, elpiji, lpg, pgn',
  'bills_utilities': 'sampah, keamanan, iuran, iuran warga, trash, garbage',
  'housing.rent':
      'kos, kost, kosan, kontrakan, sewa, rent, apartemen, apartment, ipl, '
      'sewa rumah',
  'housing.helper': 'art, gaji art, gaji bibi, gaji mbak, gaji sopir, maid',
  'installments.mortgage': 'kpr, cicilan rumah, mortgage',
  'installments.vehicle':
      'cicilan mobil, cicilan motor, kredit mobil, kredit motor, leasing, '
      'adira, fif, car loan',
  'installments.paylater':
      'paylater, spaylater, gopay later, kredivo, akulaku, kartu kredit, '
      'credit card, cicilan, kredit, pinjaman, loan',
  'health.insurance':
      'bpjs, asuransi, insurance, prudential, allianz, axa, manulife, aia',
  'health.fitness': 'gym, fitness, pilates, yoga, celebrity fitness',
  'education.tuition':
      'spp, sekolah, kuliah, ukt, school, tuition, daycare, uang sekolah',
  'education.courses': 'les, kursus, course, ruangguru, zenius',
  'personal_care.laundry': 'laundry',
  'family_gifts.donations':
      'zakat, donasi, sedekah, infaq, perpuluhan, donation, kitabisa',
  'family_gifts.parents': 'orang tua, orangtua, kirim ibu, kirim ayah',
  'fees_admin.bank_fees': 'biaya admin, admin bank, iuran kartu',
  'fees_admin.taxes': 'pajak, pbb, stnk, pajak motor, pajak mobil, tax',
  'transport.parking_toll': 'parkir, parking, parkir bulanan',
};

const _income = 'gaji, salary, payroll, honor, upah';

/// Paid once a year.
const _yearly =
    'pajak, pbb, stnk, pajak motor, pajak mobil, tax, domain, asuransi mobil, '
    'asuransi motor, tahunan, yearly, annual';

/// What the form offers while a name is typed.
const _offered = [
  'Netflix',
  'Spotify',
  'YouTube Premium',
  'YouTube Music',
  'Disney+ Hotstar',
  'HBO Max',
  'Prime Video',
  'Vidio',
  'Viu',
  'WeTV',
  'Crunchyroll',
  'iCloud+',
  'Google One',
  'Apple Music',
  'ChatGPT Plus',
  'Claude Pro',
  'Canva Pro',
  'Notion',
  'Adobe Creative Cloud',
  'Microsoft 365',
  'PlayStation Plus',
  'Xbox Game Pass',
  'IndiHome',
  'Biznet',
  'MyRepublic',
  'First Media',
  'Telkomsel Halo',
  'Indosat',
  'Smartfren',
  'Listrik PLN',
  'PDAM',
  'BPJS Kesehatan',
  'Kartu kredit',
  'Gym',
];

String billWords(String name) =>
    name.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();

int _match(String names, String words) => names
    .split(', ')
    .where((n) => ' $words '.contains(' $n '))
    .fold(0, (longest, n) => n.length > longest ? n.length : longest);

/// Null when [name] could be anything.
BillGuess? guessBill(String name) {
  final words = billWords(name);
  if (words.isEmpty) return null;
  final cycle = _match(_yearly, words) > 0
      ? BillCycle.yearly
      : BillCycle.monthly;
  String? category;
  var length = 0;
  for (final MapEntry(:key, :value) in _names.entries) {
    final n = _match(value, words);
    if (n > length) (category, length) = (key, n);
  }
  if (_match(_income, words) > length) {
    return (category: 'salary', cycle: cycle, kind: BillKind.income);
  }
  return category == null
      ? null
      : (category: category, cycle: cycle, kind: BillKind.expense);
}

/// Services [text] could be the start of.
List<String> billsLike(String text, {int limit = 4}) {
  final words = billWords(text);
  if (words.length < 2) return const [];
  return [
    for (final name in _offered)
      if (' ${billWords(name)}'.contains(' $words') && billWords(name) != words)
        name,
  ].take(limit).toList();
}

/// Offered while nothing is typed.
const popularBills = ['Listrik PLN', 'IndiHome', 'Netflix', 'Spotify'];
