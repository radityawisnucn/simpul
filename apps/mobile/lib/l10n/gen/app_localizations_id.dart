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
  String numpadAvailable(String amount) {
    return 'Saldo tersedia $amount';
  }

  @override
  String get pickerCancel => 'Batal';

  @override
  String get undoAction => 'Batalkan';

  @override
  String get errorRetry => 'Coba lagi';

  @override
  String errorRequestId(String id) {
    return 'Kode: $id';
  }

  @override
  String get offlineBanner =>
      'Kamu sedang offline. Data terakhir tetap bisa dibaca.';

  @override
  String staleRate(String date) {
    return 'Kurs per $date';
  }

  @override
  String get amplopOverLabel => 'Lebih';

  @override
  String get login => 'Masuk';

  @override
  String get register => 'Daftar';

  @override
  String get back => 'Kembali';

  @override
  String get logout => 'Keluar';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Kata sandi';

  @override
  String get fieldName => 'Nama';

  @override
  String get loginToRegister => 'Belum punya akun? Daftar';

  @override
  String get registerToLogin => 'Sudah punya akun? Masuk';

  @override
  String get loginInvalid => 'Email atau kata sandi salah.';

  @override
  String get registerFailed => 'Tidak bisa mendaftar dengan email ini.';

  @override
  String get passwordTooShort => 'Kata sandi minimal 10 karakter.';

  @override
  String get passwordTooCommon =>
      'Kata sandi ini terlalu umum. Pilih yang lain.';

  @override
  String get passwordTooLong => 'Kata sandi terlalu panjang.';

  @override
  String get emailInvalid => 'Masukkan alamat email yang valid.';

  @override
  String get nameRequired => 'Isi nama kamu.';

  @override
  String get nameTooLong => 'Nama terlalu panjang.';

  @override
  String get fieldRequired => 'Wajib diisi.';

  @override
  String get fieldInvalid => 'Periksa isian ini.';

  @override
  String homeGreeting(String name) {
    return 'Halo, $name';
  }
}
