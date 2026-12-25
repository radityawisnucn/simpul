/// The institution list of spec 8.5 with logo-free skins (docs/design/skins).
/// The API catalog replaces this list in TKT-07.
library;

import 'setup_draft.dart';

class Institution {
  const Institution(
    this.code,
    this.name,
    this.type,
    this.color, {
    this.darkText = false,
    this.currency = 'IDR',
    this.budgeted = true,
  });

  final String code;
  final String name;
  final WalletType type;

  /// ARGB brand colour of the skin.
  final int color;

  /// Ink instead of white on [color], for contrast.
  final bool darkText;
  final String currency;
  final bool budgeted;
}

const _bank = WalletType.bank;
const _pay = WalletType.ewallet;

/// One colour per kind where there is no art: cash is green (ADR-0034).
const _invest = 0xFF0369A1;
const _crypto = 0xFFB45309;

const institutions = [
  Institution('bca', 'BCA', _bank, 0xFF0060AF),
  Institution('mandiri', 'Mandiri', _bank, 0xFF003D79),
  Institution('bri', 'BRI', _bank, 0xFF00529C),
  Institution('bni', 'BNI', _bank, 0xFF005E6A),
  Institution('jago', 'Jago', _bank, 0xFFFFC800, darkText: true),
  Institution('bsi', 'BSI', _bank, 0xFF00A39D, darkText: true),
  Institution('cimb', 'CIMB Niaga', _bank, 0xFF9A141B),
  Institution('permata', 'Permata', _bank, 0xFF0A5BD7),
  Institution('danamon', 'Danamon', _bank, 0xFFB45309),
  Institution('ocbc', 'OCBC', _bank, 0xFFC4161C),
  Institution('mega', 'Bank Mega', _bank, 0xFF1E3A5F),
  Institution('sinarmas', 'Bank Sinarmas', _bank, 0xFFB91C1C),
  Institution('seabank', 'SeaBank', _bank, 0xFFFF6A13, darkText: true),
  Institution('blu', 'blu by BCA Digital', _bank, 0xFF00AEEF, darkText: true),
  Institution('jenius', 'Jenius', _bank, 0xFF00A1E4, darkText: true),
  Institution('allo', 'Allo Bank', _bank, 0xFF475569),
  Institution('superbank', 'Superbank', _bank, 0xFF475569),
  Institution('neo', 'Bank Neo Commerce', _bank, 0xFF475569),
  Institution('gopay', 'GoPay', _pay, 0xFF00AED6, darkText: true),
  Institution('ovo', 'OVO', _pay, 0xFF3F298D),
  Institution('dana', 'DANA', _pay, 0xFF118EEA, darkText: true),
  Institution('shopeepay', 'ShopeePay', _pay, 0xFFEE4D2D, darkText: true),
  Institution('linkaja', 'LinkAja', _pay, 0xFFE21A1A),
  Institution('cash', 'Tunai', WalletType.cash, 0xFF15803D),
  // Brokers and exchanges track money but take no budgets.
  Institution('bibit', 'Bibit', _pay, _invest, budgeted: false),
  Institution('stockbit', 'Stockbit', _pay, _invest, budgeted: false),
  Institution('ajaib', 'Ajaib', _pay, _invest, budgeted: false),
  Institution('pluang', 'Pluang', _pay, _invest, budgeted: false),
  Institution('indodax', 'Indodax', _pay, _crypto, budgeted: false),
  Institution('pintu', 'Pintu', _pay, _crypto, budgeted: false),
  Institution('tokocrypto', 'Tokocrypto', _pay, _crypto, budgeted: false),
  Institution(
    'bybit',
    'Bybit',
    _pay,
    _crypto,
    currency: 'USD',
    budgeted: false,
  ),
  Institution(
    'binance',
    'Binance',
    _pay,
    _crypto,
    currency: 'USD',
    budgeted: false,
  ),
];

/// The skin for a saved Wallet; unknown codes get the cash skin.
Institution institutionFor(String code) => institutions.firstWhere(
  (i) => i.code == code,
  orElse: () => institutions.firstWhere((i) => i.code == 'cash'),
);
