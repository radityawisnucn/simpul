/// What an asset is, guessed from what the user types (ADR-0073): "btc" and
/// "solana" are coins, "aapl" a stock in dollars, "bbca" one in lots, "emas
/// antam" gold. A guess fills the form and can be changed. To know another
/// one, add a line. The coins are those the server follows
/// (`internal/market/client.go`).
library;

import 'asset.dart';

/// [symbol] is null for a kind of thing rather than one thing.
typedef KnownAsset = ({
  AssetClass klass,
  String? symbol,
  String name,
  String? currency,
});

/// The symbol the server follows gold under, a gram of it.
const goldSymbol = 'XAU';

const _coins = '''
BTC Bitcoin
ETH Ethereum
SOL Solana
BNB BNB
XRP XRP, ripple
ADA Cardano
DOGE Dogecoin
TRX TRON
TON Toncoin
AVAX Avalanche
DOT Polkadot
LINK Chainlink
LTC Litecoin
BCH Bitcoin Cash
XLM Stellar
NEAR NEAR Protocol
UNI Uniswap
ATOM Cosmos
ICP Internet Computer
APT Aptos
SUI Sui
ARB Arbitrum
OP Optimism
FIL Filecoin
AAVE Aave
HBAR Hedera
ETC Ethereum Classic
XMR Monero
USDT Tether
USDC USD Coin
DAI Dai''';

const _us = '''
AAPL Apple
MSFT Microsoft
NVDA NVIDIA
GOOGL Alphabet, google
GOOG Alphabet C
AMZN Amazon
META Meta Platforms, facebook
TSLA Tesla
AVGO Broadcom
AMD AMD
INTC Intel
QCOM Qualcomm
TSM TSMC
ASML ASML
ARM Arm
NFLX Netflix
DIS Disney
ADBE Adobe
CRM Salesforce
ORCL Oracle
IBM IBM
PLTR Palantir
UBER Uber
SPOT Spotify
SHOP Shopify
COIN Coinbase
MSTR Strategy, microstrategy
PYPL PayPal
V Visa
MA Mastercard
JPM JPMorgan
BAC Bank of America
BRK.B Berkshire Hathaway, brk
KO Coca-Cola, coca cola
PEP PepsiCo
MCD McDonald's, mcdonalds
SBUX Starbucks
NKE Nike
WMT Walmart
COST Costco
JNJ Johnson & Johnson
PFE Pfizer
LLY Eli Lilly
BA Boeing
XOM ExxonMobil
BABA Alibaba
SE Sea Limited
GRAB Grab
SPY SPDR S&P 500
VOO Vanguard S&P 500
VTI Vanguard Total Market
QQQ Invesco QQQ, nasdaq 100''';

const _idx = '''
BBCA Bank Central Asia, bca
BBRI Bank Rakyat Indonesia, bri
BMRI Bank Mandiri, mandiri
BBNI Bank Negara Indonesia, bni
BRIS Bank Syariah Indonesia, bsi
BBTN Bank Tabungan Negara, btn
ARTO Bank Jago, jago
BBYB Bank Neo Commerce
TLKM Telkom Indonesia, telkom
ISAT Indosat Ooredoo Hutchison, indosat
EXCL XLSmart
ASII Astra International, astra
UNVR Unilever Indonesia, unilever
ICBP Indofood CBP
INDF Indofood Sukses Makmur, indofood
MYOR Mayora Indah, mayora
KLBF Kalbe Farma, kalbe
SIDO Sido Muncul
HMSP HM Sampoerna, sampoerna
GGRM Gudang Garam
ANTM Aneka Tambang
ADRO Alamtri Resources, adaro
PTBA Bukit Asam
ITMG Indo Tambangraya Megah
UNTR United Tractors
INCO Vale Indonesia
MDKA Merdeka Copper Gold
TINS Timah
AMMN Amman Mineral
BRPT Barito Pacific
BREN Barito Renewables
TPIA Chandra Asri
CUAN Petrindo Jaya Kreasi
PGAS Perusahaan Gas Negara, pgn
MEDC Medco Energi
AKRA AKR Corporindo
GOTO GoTo Gojek Tokopedia, gojek, tokopedia
BUKA Bukalapak
EMTK Elang Mahkota Teknologi, emtek
AMRT Sumber Alfaria Trijaya, alfamart
ACES Aspirasi Hidup Indonesia, ace hardware
MAPI Mitra Adiperkasa
CPIN Charoen Pokphand Indonesia
JPFA Japfa Comfeed
SMGR Semen Indonesia
INTP Indocement
JSMR Jasa Marga
BSDE Bumi Serpong Damai
CTRA Ciputra Development, ciputra
PWON Pakuwon Jati''';

/// Whole words, apart by commas; the first line that matches wins, so a
/// deposit at BCA is a deposit and shares of Antam are shares.
const _kinds = [
  (
    AssetClass.debt,
    'utang, hutang, pinjaman, kredit, cicilan, kpr, kta, paylater, debt, '
        'loan, mortgage',
  ),
  (
    AssetClass.deposit,
    'deposito, deposit, time deposit, tabungan berjangka, obligasi, sbn, ori, '
        'sukuk, sbr, bond, bonds',
  ),
  (
    AssetClass.fund,
    'reksadana, reksa dana, rdpu, rdpt, mutual fund, fund, unit link, dplk, '
        'bibit, bareksa',
  ),
  (AssetClass.stock, 'saham, stock, stocks, shares, etf'),
  (
    AssetClass.gold,
    'emas, gold, logam mulia, antam, ubs, galeri 24, xau, perhiasan',
  ),
  (AssetClass.crypto, 'kripto, crypto, koin, coin, token'),
];

typedef _Entry = ({KnownAsset asset, List<String> names});

final List<_Entry> _all = [
  for (final (lines, klass, currency) in [
    // A coin is traded in either currency.
    (_coins, AssetClass.crypto, null),
    (_idx, AssetClass.stock, 'IDR'),
    (_us, AssetClass.stock, 'USD'),
  ])
    for (final line in lines.split('\n'))
      () {
        final cut = line.indexOf(' ');
        final [name, ...others] = line.substring(cut + 1).split(', ');
        return (
          asset: (
            klass: klass,
            symbol: line.substring(0, cut),
            name: name,
            currency: currency,
          ),
          names: [_words(name), for (final o in others) _words(o)],
        );
      }(),
];

String _words(String text) =>
    text.toLowerCase().replaceAll(RegExp('[^a-z0-9.]+'), ' ').trim();

/// The coins that can follow the market.
final followedCoins = {
  for (final line in _coins.split('\n')) line.split(' ').first,
};

/// The symbol whose price the server follows for this, or null.
String? followedSymbol(AssetClass klass, String symbol) => switch (klass) {
  AssetClass.gold => goldSymbol,
  AssetClass.crypto when followedCoins.contains(symbol.trim().toUpperCase()) =>
    symbol.trim().toUpperCase(),
  _ => null,
};

/// Symbols that are words too: only in capitals are they meant as a symbol.
const _alsoWords = {
  'arm',
  'buka',
  'coin',
  'cost',
  'cuan',
  'dis',
  'dot',
  'link',
  'meta',
  'near',
  'shop',
  'spot',
  'ton',
  'uni',
};

/// What [text] speaks of, or null when it could be anything.
KnownAsset? detectAsset(String text) {
  final words = _words(text);
  if (words.isEmpty) return null;
  // All of it is a symbol or a name.
  for (final (:asset, :names) in _all) {
    final symbol = asset.symbol!.toLowerCase();
    final meant =
        symbol.length > 2 && !_alsoWords.contains(symbol) ||
        text.trim() == asset.symbol;
    if (meant && symbol == words || names.contains(words)) return asset;
  }
  bool holds(String name) => ' $words '.contains(' $name ');
  final kind = [
    for (final (klass, names) in _kinds)
      if (names.split(', ').any(holds)) klass,
  ].firstOrNull;
  // One is named among other words: "saham bbca", "beli bitcoin". A short name
  // could be a word, and one of a bank here an account: they count only next
  // to their kind.
  _Entry? found;
  var length = 0;
  for (final e in _all) {
    if (kind != null && e.asset.klass != kind) continue;
    for (final n in [e.asset.symbol!.toLowerCase(), ...e.names]) {
      final sure = kind != null || n.length > 4 && e.asset.currency != 'IDR';
      if (sure && n.length > length && holds(n)) {
        (found, length) = (e, n.length);
      }
    }
  }
  if (found != null) return found.asset;
  return kind == null
      ? null
      : (klass: kind, symbol: null, name: text.trim(), currency: null);
}

/// The ones [text] could be the start of, the closest first.
List<KnownAsset> assetsLike(String text, {int limit = 4}) {
  final words = _words(text);
  if (words.length < 2) return const [];
  int rank(_Entry e) {
    final symbol = e.asset.symbol!.toLowerCase();
    if (symbol == words) return 0;
    if (symbol.startsWith(words)) return 1;
    if (e.names.any((n) => n.startsWith(words))) return 2;
    return e.names.any((n) => ' $n'.contains(' $words')) ? 3 : 9;
  }

  final ranked = [
    for (final (i, e) in _all.indexed)
      if (rank(e) < 9) (rank(e), i, e.asset),
  ]..sort((a, b) => a.$1 != b.$1 ? a.$1 - b.$1 : a.$2 - b.$2);
  return [for (final (_, _, asset) in ranked.take(limit)) asset];
}

/// Offered while nothing is typed: one of each kind that is held most.
final popularAssets = [
  for (final text in ['BTC', 'BBCA', 'AAPL', 'ETH']) detectAsset(text)!,
];
