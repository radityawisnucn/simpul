// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appTitle => 'Simpul';

  @override
  String get welcomeTryDemo => 'Coba tanpa akun';

  @override
  String get welcomeNotice =>
      'Pencatat keuangan pribadi. Bukan bank. Tidak ada uang yang berpindah.';

  @override
  String get errorGeneric => 'Gagal terhubung ke server. Coba lagi.';

  @override
  String get freeFundsLabel => 'Dana Bebas';

  @override
  String get freeFundsAllocate => 'Alokasikan';

  @override
  String get freeFundsAllSet => 'Semua uang sudah punya Amplop';

  @override
  String get freeFundsNegative => 'Ada Amplop yang lebih dari uangnya';

  @override
  String get freeFundsFix => 'Perbaiki';

  @override
  String amplopSpentOf(String spent, String budget) {
    return '$spent dari $budget';
  }

  @override
  String amplopOver(String amount) {
    return 'Lebih $amount';
  }
}
