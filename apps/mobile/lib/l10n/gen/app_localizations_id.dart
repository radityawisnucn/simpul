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
  String get demoRateLimited =>
      'Terlalu banyak percobaan demo dari jaringan ini. Coba lagi nanti.';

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

  @override
  String get googleSignIn => 'Lanjut dengan Google';

  @override
  String get googleFailed => 'Gagal masuk dengan Google. Coba lagi.';

  @override
  String get fieldNewPassword => 'Kata sandi baru';

  @override
  String get setPasswordHint =>
      'Tambahkan kata sandi agar bisa masuk dengan email juga.';

  @override
  String get setPassword => 'Simpan kata sandi';

  @override
  String get passwordSaved =>
      'Kata sandi tersimpan. Sekarang kamu bisa masuk dengan email juga.';

  @override
  String get forgotPassword => 'Lupa kata sandi?';

  @override
  String get forgotPasswordTitle => 'Lupa kata sandi';

  @override
  String get forgotPasswordHint => 'Kami kirim kode 6 angka ke emailmu.';

  @override
  String get sendCode => 'Kirim kode';

  @override
  String get resetCodeSent =>
      'Jika email terdaftar, kode sudah dikirim ke email itu.';

  @override
  String get fieldCode => 'Kode';

  @override
  String get resetPassword => 'Simpan kata sandi';

  @override
  String get otpInvalid => 'Kode salah atau kedaluwarsa.';

  @override
  String get passwordResetDone => 'Kata sandi diperbarui. Silakan masuk.';

  @override
  String get fieldCurrentPassword => 'Kata sandi saat ini';

  @override
  String get changePassword => 'Ganti kata sandi';

  @override
  String get passwordChanged => 'Kata sandi diperbarui.';

  @override
  String get passwordWrong => 'Kata sandi salah.';

  @override
  String get deleteAccount => 'Hapus akun';

  @override
  String get deleteAccountTitle => 'Hapus akun?';

  @override
  String get deleteAccountBody => 'Semua data kamu akan dihapus permanen.';

  @override
  String get deleteAccountGoogleHint =>
      'Masuk lagi dengan Google untuk mengonfirmasi.';

  @override
  String get cancel => 'Batal';

  @override
  String get showPassword => 'Tampilkan kata sandi';

  @override
  String get hidePassword => 'Sembunyikan kata sandi';

  @override
  String get loginSubtitle => 'Selamat datang lagi.';

  @override
  String get hintEmail => 'email@kamu.com';

  @override
  String get registerTitle => 'Buat akun';

  @override
  String get registerSubtitle => 'Supaya datamu bisa dibuka di perangkat lain.';

  @override
  String get passwordHelper => 'Minimal 10 karakter.';

  @override
  String get resetCodeTitle => 'Cek emailmu';

  @override
  String get resetCodeSubtitle => 'Masukkan kode dan kata sandi baru.';

  @override
  String resendIn(String time) {
    return 'Kirim ulang dalam $time';
  }

  @override
  String get resendCode => 'Kirim ulang';

  @override
  String get fieldNewPasswordShort => 'Sandi baru';

  @override
  String get welcomeHeadline => 'Uangmu, diikat jadi satu simpul.';

  @override
  String get welcomeBody =>
      'Wallet, pocket, budget, dan aset kamu catat sendiri. Simpul mengikatnya jadi satu angka: Dana Bebas.';

  @override
  String get welcomeStart => 'Mulai';

  @override
  String get knotWallet => 'Wallet';

  @override
  String get knotPocket => 'Pocket';

  @override
  String get knotBudget => 'Budget';

  @override
  String get knotAsset => 'Aset';

  @override
  String get hintName => 'Nama panggilan';
}
