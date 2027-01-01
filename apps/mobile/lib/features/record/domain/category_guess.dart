/// What a line about money was spent on, from the shop or the thing in it, in
/// Indonesian and English (BR-47). A name of the category itself goes before
/// a guess. To know another one, add a word.
library;

const _words = {
  'food_drinks.delivery':
      'grabfood, grab food, gofood, go food, shopeefood, shopee food, '
      'pesan antar, delivery',
  'food_drinks.coffee_snacks':
      'kopi, ngopi, coffee, latte, starbucks, kopi kenangan, fore, tomoro, '
      'janji jiwa, boba, jajan, snack, snacks, cemilan, camilan, martabak, '
      'gorengan, es krim, roti',
  'food_drinks.eating_out':
      'makan, makanan, sarapan, breakfast, lunch, dinner, brunch, nasi, bakso, '
      'mie, ayam, sate, seblak, soto, padang, warteg, resto, restoran, '
      'restaurant, mcd, kfc, food',
  'groceries':
      'indomaret, alfamart, alfamidi, superindo, hypermart, supermarket, '
      'groceries, grocery, sembako, belanja bulanan, belanja mingguan',
  'groceries.fresh': 'sayur, buah, pasar, telur, vegetables, fruit',
  'groceries.household': 'sabun, detergen, tisu, galon',
  'transport.ride_hailing':
      'grab, gojek, go jek, goride, gocar, maxim, indrive, ojek, ojol, taksi, '
      'taxi, bluebird, uber',
  'transport.fuel': 'bensin, pertamax, pertalite, solar, spbu, fuel, petrol',
  'transport.public':
      'krl, mrt, lrt, transjakarta, tj, busway, bus, angkot, commuter, flazz, '
      'e-toll',
  'transport.parking_toll': 'parkir, tol, parking, toll',
  'transport.service': 'bengkel, servis motor, servis mobil, ganti oli, ban',
  'shopping': 'shopee, tokopedia, lazada, tiktok shop, zalora',
  'shopping.clothes':
      'baju, celana, sepatu, jaket, kaos, uniqlo, clothes, shoes, shirt',
  'bills_utilities.electricity':
      'listrik, token listrik, pln, electricity, electric bill',
  'bills_utilities.water': 'pdam, air pam, water bill',
  'bills_utilities.gas': 'gas elpiji, elpiji, lpg',
  'housing.rent': 'kos, kost, kosan, kontrakan, sewa rumah, rent',
  'internet.mobile': 'pulsa, kuota, paket data, telkomsel, indosat, xl, tri',
  'internet.home': 'indihome, wifi, biznet, first media, internet',
  'health.medicine': 'obat, apotek, vitamin, medicine, pharmacy',
  'health.doctor': 'dokter, klinik, rumah sakit, doctor, hospital, dentist',
  'health.fitness': 'gym, futsal, badminton, padel, renang, fitness',
  'entertainment.movies': 'bioskop, xxi, cgv, nonton, cinema, movie, movies',
  'entertainment.games': 'game, games, steam, mobile legends, playstation',
  'entertainment.events': 'konser, concert',
  'entertainment.books': 'buku, gramedia, book, books',
  'subscriptions.video': 'netflix, disney, youtube premium, vidio, prime video',
  'subscriptions.music': 'spotify, apple music',
  'subscriptions.software': 'chatgpt, claude, canva, adobe',
  'subscriptions.cloud': 'icloud, google one, dropbox',
  'family_gifts.gifts': 'kado, hadiah, gift, angpao',
  'family_gifts.donations': 'sedekah, zakat, donasi, infaq, donation',
  'travel.tickets': 'tiket pesawat, pesawat, tiket kereta, flight',
  'travel.hotels': 'hotel, airbnb, penginapan, villa',
  'personal_care.haircut': 'cukur, potong rambut, barbershop, haircut, salon',
  'personal_care.skincare': 'skincare, sunscreen',
  'personal_care.laundry': 'laundry, londri',
  'pets.food': 'makanan kucing, makanan anjing, whiskas, cat food, dog food',
  'fees_admin.taxes': 'pajak, tax',
  'fees_admin.bank_fees': 'biaya admin, admin bank',
};

Iterable<String> get guessableCategories => _words.keys;

/// The names worth telling a speech recogniser: it would write "grep".
const spokenNames = [
  'Grab',
  'Gojek',
  'GrabFood',
  'GoFood',
  'Indomaret',
  'Alfamart',
  'Shopee',
  'Tokopedia',
  'pertalite',
  'pulsa',
  'token listrik',
];

/// The code of the category [line] speaks of, or null. The longest name wins:
/// "grab food" is no ride.
String? guessCategory(String line) {
  final text =
      ' ${line.toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}-]+', unicode: true), ' ').trim()} ';
  String? found;
  var length = 0;
  for (final MapEntry(key: code, value: names) in _words.entries) {
    for (final name in names.split(', ')) {
      if (name.length > length && text.contains(' $name ')) {
        (found, length) = (code, name.length);
      }
    }
  }
  return found;
}

final _comesIn = RegExp(
  r'\b(gaji|gajian|salary|payday|paycheck|bonus|thr|cashback|refund|income|'
  r'pemasukan|dapa?e?t (?:uang|duit|transfer|kiriman|\d\S*)|terima|diterima|nerima|received?|got paid|earned|'
  r'uang masuk|transfer masuk|dividen|dividend)\b',
  caseSensitive: false,
);
final _goesOut = RegExp(
  r'\b(bayar|bayarin|beli|buat|untuk|pay|paid for|buy|bought|budget)\b',
  caseSensitive: false,
);

/// Whether [line] is about money that came in. A line that also speaks of
/// paying is not: "bayar gaji pembantu".
bool soundsLikeIncome(String line) =>
    _comesIn.hasMatch(line) && !_goesOut.hasMatch(line);
