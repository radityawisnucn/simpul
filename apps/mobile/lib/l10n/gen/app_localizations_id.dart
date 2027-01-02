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
  String get stagingBanner => 'STAGING';

  @override
  String get welcomeTryDemo => 'Coba data contoh';

  @override
  String get welcomeNotice =>
      'Pencatat keuangan pribadi. Bukan bank. Tidak ada uang yang berpindah.';

  @override
  String get errorGeneric => 'Gagal terhubung ke server. Coba lagi.';

  @override
  String get demoRateLimited =>
      'Terlalu banyak percobaan demo dari jaringan ini. Coba lagi nanti.';

  @override
  String get errorRateLimited =>
      'Terlalu banyak percobaan. Coba lagi sebentar lagi.';

  @override
  String errorRateLimitedSeconds(int count) {
    return 'Terlalu banyak percobaan. Coba lagi dalam $count detik.';
  }

  @override
  String errorRateLimitedMinutes(int count) {
    return 'Terlalu banyak percobaan. Coba lagi dalam $count menit.';
  }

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
  String get setPasswordHint => 'Akun Google tanpa sandi cukup isi sandi baru.';

  @override
  String get setPassword => 'Simpan sandi';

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
  String get fieldCurrentPassword => 'Sandi lama';

  @override
  String get changePassword => 'Ubah kata sandi';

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
  String get welcomeHeadline => 'Uangmu, satu *simpul.*';

  @override
  String get welcomeBody => 'Pencatat keuangan pribadi, bukan bank.';

  @override
  String get welcomeStart => 'Mulai';

  @override
  String get knotPocket => 'Pocket';

  @override
  String get knotBudget => 'Budget';

  @override
  String get knotAsset => 'Aset';

  @override
  String get hintName => 'Nama panggilan';

  @override
  String setupStep(int step, int total) {
    return 'Langkah $step dari $total';
  }

  @override
  String get setupIncomeTitle => 'Kapan kamu gajian?';

  @override
  String get setupCurrency => 'Mata uang Budget';

  @override
  String setupCurrencyHint(String other) {
    return 'Wallet $other tetap tercatat, tapi tidak dibagi ke Budget.';
  }

  @override
  String get freqMonthly => 'Sebulan sekali';

  @override
  String get freqBiweekly => 'Dua minggu sekali';

  @override
  String get freqWeekly => 'Seminggu sekali';

  @override
  String get freqDaily => 'Setiap hari';

  @override
  String get setupNextDate => 'Tanggal gajian terdekat';

  @override
  String get setupPickDate => 'Pilih tanggal';

  @override
  String get next => 'Lanjut';

  @override
  String get close => 'Tutup';

  @override
  String get save => 'Simpan';

  @override
  String get walletsTitle => 'Wallet yang kamu pakai';

  @override
  String get walletsSubtitle =>
      'Tambahkan semua sekarang. Mulai dari yang paling sering dipakai.';

  @override
  String get walletsAdd => 'Tambah wallet';

  @override
  String get walletsAddMore => 'Tambah wallet lain';

  @override
  String get walletsTotal => 'Total aset';

  @override
  String walletsCount(int count) {
    return '$count wallet';
  }

  @override
  String walletsLimit(int max) {
    return 'Maksimal $max wallet dan pocket.';
  }

  @override
  String get walletPickTitle => 'Pilih wallet';

  @override
  String get walletSearch => 'Cari bank atau e-wallet';

  @override
  String get walletFilterAll => 'Semua';

  @override
  String get walletTypeBank => 'Bank';

  @override
  String get walletTypeEwallet => 'E-wallet';

  @override
  String get walletTypeCash => 'Tunai';

  @override
  String get walletPopular => 'Paling sering dipakai';

  @override
  String get walletOthers => 'Lainnya';

  @override
  String get walletNoMatch => 'Tidak ditemukan.';

  @override
  String get walletDefaultName => 'Utama';

  @override
  String get walletBalance => 'Saldo sekarang';

  @override
  String get walletCurrency => 'Mata uang';

  @override
  String get walletBudgeted => 'Masuk budget';

  @override
  String walletBudgetedOff(String currency) {
    return 'Hanya wallet $currency yang bisa masuk budget.';
  }

  @override
  String walletNameTaken(String institution) {
    return 'Nama ini sudah dipakai di $institution.';
  }

  @override
  String walletBalanceMax(String amount) {
    return 'Maksimal $amount.';
  }

  @override
  String get walletDelete => 'Hapus wallet';

  @override
  String get pocketsTitle => 'Bagi wallet jadi pocket?';

  @override
  String get pocketsSingle => 'Satu pocket. Bisa dibagi nanti.';

  @override
  String get pocketDefaultDaily => 'Harian';

  @override
  String get pocketDefaultSavings => 'Tabungan';

  @override
  String pocketNumbered(int number) {
    return 'Pocket $number';
  }

  @override
  String get pocketAmount => 'Isi pocket';

  @override
  String get pocketAdd => 'Tambah Pocket';

  @override
  String get pocketRemove => 'Hapus pocket';

  @override
  String pocketOver(String amount) {
    return 'Kelebihan $amount.';
  }

  @override
  String get pocketNameTaken => 'Nama pocket sudah dipakai.';

  @override
  String get budgetsTitle => 'Untuk apa uangnya?';

  @override
  String get budgetsNone => 'Belum ada wallet yang masuk budget. Lanjut saja.';

  @override
  String get budgetFood => 'Makan';

  @override
  String get budgetTransport => 'Transport';

  @override
  String get budgetInternet => 'Internet';

  @override
  String get budgetFun => 'Hiburan';

  @override
  String get budgetUntilPayday => 'Limit, sampai gajian';

  @override
  String budgetBillDay(int day) {
    return 'Tagihan, tiap tgl $day';
  }

  @override
  String get budgetMonthly => 'Limit, bulanan';

  @override
  String get budgetOther => 'Budget lain';

  @override
  String get budgetIcon => 'Ikon';

  @override
  String get budgetEditIcon => 'Ubah ikon';

  @override
  String budgetIconName(String icon) {
    String _temp0 = intl.Intl.selectLogic(icon, {
      'restaurant': 'Makan',
      'local_cafe': 'Kopi',
      'delivery_dining': 'Pesan antar',
      'shopping_basket': 'Belanja dapur',
      'shopping_bag': 'Belanja',
      'directions_car': 'Mobil',
      'two_wheeler': 'Motor',
      'local_gas_station': 'Bensin',
      'train': 'Kereta',
      'flight': 'Perjalanan',
      'home': 'Rumah',
      'wifi': 'Internet',
      'smartphone': 'Pulsa',
      'bolt': 'Listrik',
      'receipt_long': 'Tagihan',
      'smart_display': 'Hiburan',
      'favorite': 'Kesehatan',
      'shopping_cart': 'Belanja bulanan',
      'egg': 'Bahan segar',
      'ramen_dining': 'Mi',
      'local_pizza': 'Pizza',
      'icecream': 'Es krim',
      'cake': 'Kue',
      'kitchen': 'Dapur',
      'directions_bus': 'Bus',
      'local_taxi': 'Taksi',
      'directions_bike': 'Sepeda',
      'local_parking': 'Parkir',
      'build': 'Servis',
      'hotel': 'Hotel',
      'beach_access': 'Pantai',
      'hiking': 'Mendaki',
      'map': 'Peta',
      'luggage': 'Koper',
      'camera_alt': 'Kamera',
      'chair': 'Perabot',
      'bed': 'Kamar tidur',
      'lightbulb': 'Lampu',
      'water_drop': 'Air',
      'propane_tank': 'Gas',
      'handyman': 'Perbaikan',
      'cleaning_services': 'Kebersihan',
      'local_laundry_service': 'Laundry',
      'yard': 'Tanaman',
      'key': 'Kunci',
      'router': 'Wifi rumah',
      'tv': 'TV',
      'checkroom': 'Pakaian',
      'watch': 'Jam tangan',
      'diamond': 'Perhiasan',
      'spa': 'Skincare',
      'content_cut': 'Potong rambut',
      'face': 'Wajah',
      'medical_services': 'Dokter',
      'medication': 'Obat',
      'health_and_safety': 'Asuransi',
      'fitness_center': 'Olahraga',
      'sports_soccer': 'Bola',
      'pool': 'Renang',
      'movie': 'Film',
      'sports_esports': 'Gim',
      'music_note': 'Musik',
      'confirmation_number': 'Tiket',
      'palette': 'Hobi',
      'menu_book': 'Buku',
      'school': 'Pendidikan',
      'cast_for_education': 'Kursus',
      'edit': 'Alat tulis',
      'work': 'Kerja',
      'devices': 'Gadget',
      'headphones': 'Aksesori',
      'apps': 'Aplikasi',
      'cloud': 'Cloud',
      'autorenew': 'Langganan',
      'credit_card': 'Cicilan',
      'account_balance': 'Bank',
      'savings': 'Tabungan',
      'payments': 'Uang tunai',
      'gavel': 'Denda',
      'groups': 'Teman',
      'celebration': 'Pesta',
      'card_giftcard': 'Hadiah',
      'volunteer_activism': 'Donasi',
      'mosque': 'Masjid',
      'church': 'Gereja',
      'elderly': 'Orang tua',
      'child_care': 'Anak',
      'toys': 'Mainan',
      'pets': 'Peliharaan',
      'other': 'Label',
    });
    return '$_temp0';
  }

  @override
  String get budgetName => 'Nama budget';

  @override
  String get budgetAmount => 'Jumlah';

  @override
  String get budgetDay => 'Tanggal tagihan, 1 sampai 31';

  @override
  String get budgetDayInvalid => 'Isi tanggal 1 sampai 31.';

  @override
  String get budgetNameTaken => 'Nama ini sudah dipakai.';

  @override
  String budgetOverFree(String amount) {
    return 'Hanya tersisa $amount.';
  }

  @override
  String get budgetRemove => 'Hapus budget';

  @override
  String get freeFunds => 'Dana Bebas';

  @override
  String freeFundsIn(String place) {
    return 'Dana Bebas di $place';
  }

  @override
  String freeFundsAmount(String amount) {
    return 'Dana Bebas $amount';
  }

  @override
  String get reviewTitle => 'Ini struktur uangmu';

  @override
  String reviewPocket(String name) {
    return 'Pocket $name';
  }

  @override
  String get reviewNoPocket => 'tanpa pocket';

  @override
  String get reviewHint => 'Bisa diubah kapan saja dari tab Wallet.';

  @override
  String get reviewSave => 'Simpan dan mulai';

  @override
  String get reviewSaving => 'Menyimpan...';

  @override
  String get reviewRetry => 'Coba lagi';

  @override
  String get reviewErrorLimit =>
      'Setup ini punya terlalu banyak wallet, pocket, atau budget. Kurangi lalu simpan lagi.';

  @override
  String get reviewErrorFunds =>
      'Ada budget yang lebih besar dari Dana Bebas pocket-nya. Kecilkan jumlahnya lalu simpan lagi.';

  @override
  String get reviewErrorName =>
      'Ada dua wallet, pocket, atau budget dengan nama yang sama. Ganti salah satu nama lalu simpan lagi.';

  @override
  String get reviewErrorInvalid =>
      'Ada isian di setup ini yang tidak valid. Periksa nama dan jumlahnya, lalu coba lagi.';

  @override
  String doneWallets(int count, String amount) {
    return '$count wallet, Total aset $amount';
  }

  @override
  String donePockets(int count) {
    return '$count pocket';
  }

  @override
  String doneBudgets(int count) {
    return '$count budget';
  }

  @override
  String get doneHome => 'Masuk ke Home';

  @override
  String get navHome => 'Home';

  @override
  String get navWallet => 'Wallet';

  @override
  String get navAdd => 'Catat';

  @override
  String get navActivity => 'Aktivitas';

  @override
  String get totalBalance => 'Total saldo';

  @override
  String freeFundsShort(String amount) {
    return 'Dana Bebas kurang $amount';
  }

  @override
  String get activeCard => 'Kartu aktif';

  @override
  String get switchCard => 'Ganti';

  @override
  String combinedWallets(int count) {
    return 'Gabungan $count wallet';
  }

  @override
  String get manageWallets => 'Kelola wallet';

  @override
  String get spent => 'Terpakai';

  @override
  String get ofIncome => 'dari pemasukan';

  @override
  String get ofPlan => 'dari rencana';

  @override
  String percent(int value) {
    return '$value%';
  }

  @override
  String budgetLeftOf(String amount) {
    return 'tersisa dari $amount';
  }

  @override
  String budgetOverLimit(String amount) {
    return 'Lewat limit $amount';
  }

  @override
  String get recentTransactions => 'Transaksi terbaru';

  @override
  String get noTransactions => 'Belum ada transaksi';

  @override
  String get moneyLoadFailed =>
      'Data wallet gagal dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get moneyStale =>
      'Gagal memperbarui. Angka di bawah mungkin belum terbaru.';

  @override
  String get failedTitle => 'Belum bisa dimuat';

  @override
  String get noTransactionsBody =>
      'Catatanmu muncul di sini begitu kamu menyimpannya.';

  @override
  String noTransactionsIn(String wallet) {
    return 'Belum ada yang tercatat di $wallet.';
  }

  @override
  String get activityNoMatchBody => 'Ubah kata pencarian atau filternya.';

  @override
  String get activityAllWallets => 'Lihat semua Wallet';

  @override
  String get activityClear => 'Hapus filter';

  @override
  String get targetsEmptyBody =>
      'Beri nama, tentukan jumlahnya, lalu sisihkan sedikit demi sedikit.';

  @override
  String get walletsNoneBody =>
      'Tambahkan tempat uangmu berada: bank, e-wallet, atau tunai.';

  @override
  String get billsEmptyBody => 'Tambahkan yang rutin supaya tidak terlewat.';

  @override
  String get nameSalary => 'Gaji';

  @override
  String get nameBusiness => 'Usaha';

  @override
  String get moneyRetry => 'Coba lagi';

  @override
  String get recordFirstHint =>
      'Dana Bebas dan Budget ikut berubah begitu kamu menyimpan.';

  @override
  String get sampleData => 'Data contoh';

  @override
  String get settings => 'Pengaturan';

  @override
  String get walletsNone => 'Belum ada Wallet';

  @override
  String budgetTarget(String amount) {
    return 'target $amount';
  }

  @override
  String get moreCards => 'Kartu member';

  @override
  String get settingsYou => 'Kamu';

  @override
  String get settingsProfile => 'Profil';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageSystem => 'Ikuti perangkat';

  @override
  String get languageIndonesian => 'Bahasa Indonesia';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsExport => 'Ekspor CSV';

  @override
  String get addExpense => 'Pengeluaran';

  @override
  String get addIncome => 'Pemasukan';

  @override
  String get addTransfer => 'Transfer';

  @override
  String get addQuickFill => 'Isi form';

  @override
  String addBudgetLeft(String budget, String account, String amount) {
    return 'Sisa $budget di $account $amount';
  }

  @override
  String addFreeAt(String account, String amount) {
    return 'Dana Bebas di $account $amount';
  }

  @override
  String addBalanceAt(String account, String amount) {
    return 'Saldo $account $amount';
  }

  @override
  String addIntoFree(String account) {
    return 'Masuk ke Dana Bebas di $account';
  }

  @override
  String addInto(String account) {
    return 'Masuk ke $account';
  }

  @override
  String addOverBudget(String budget, String amount) {
    return '$budget akan lewat $amount. Tetap bisa disimpan.';
  }

  @override
  String addOverFree(String amount) {
    return 'Dana Bebas akan minus $amount. Tetap bisa disimpan.';
  }

  @override
  String addShort(String account, String amount) {
    return 'Saldo $account kurang $amount.';
  }

  @override
  String get addBadAmount => 'Jumlah ini tidak bisa dihitung.';

  @override
  String get savedUndo => 'Urungkan';

  @override
  String get savedUndone => 'Sudah diurungkan';

  @override
  String get messageDone => 'Berhasil';

  @override
  String get messageFailed => 'Belum berhasil';

  @override
  String get savedUndoneNote => 'Saldo kembali seperti semula';

  @override
  String savedFrom(String amount, String place) {
    return '$amount · $place';
  }

  @override
  String savedInto(String amount, String place) {
    return '$amount ke $place';
  }

  @override
  String get welcomeSampleNoteBody => 'Terhapus sendiri setelah 24 jam.';

  @override
  String get goalPartPaidNote =>
      'Kalau uangnya dari target ini, catat juga pengeluarannya.';

  @override
  String get savedUndoRefused =>
      'Tidak bisa diurungkan. Uangnya sudah dipakai atau transaksinya sudah berubah.';

  @override
  String get savedUndoFailed =>
      'Belum bisa diurungkan. Periksa koneksimu, lalu coba lagi.';

  @override
  String get budgetCoverOpen => 'Tutup kekurangan';

  @override
  String budgetShort(String account, String amount) {
    return '$account kurang $amount.';
  }

  @override
  String budgetShortFree(String account, String amount, String free) {
    return '$account kurang $amount. Dana Bebas di sana $free.';
  }

  @override
  String budgetCover(String amount) {
    return 'Tutup $amount dari Dana Bebas';
  }

  @override
  String get budgetCoverTransfer => 'Transfer dulu ke Wallet ini';

  @override
  String budgetCovered(String amount, String name) {
    return '$amount dari Dana Bebas masuk ke $name';
  }

  @override
  String addSaved(String title, String amount) {
    return '$title $amount disimpan';
  }

  @override
  String addSavedOverspent(String cell) {
    return '$cell di bawah nol';
  }

  @override
  String get journalErrorFunds =>
      'Saldo Wallet tidak cukup. Kecilkan nominal, lalu coba lagi.';

  @override
  String get journalErrorArchived =>
      'Wallet atau Budget ini sudah diarsipkan. Pilih yang lain.';

  @override
  String get journalErrorHasPockets =>
      'Wallet ini punya Pocket. Pilih salah satu Pocket-nya.';

  @override
  String get journalErrorNotFound =>
      'Wallet atau Budget ini sudah tidak ada. Pilih yang lain.';

  @override
  String get journalErrorInvalid =>
      'Ada isian yang tidak valid. Periksa, lalu coba lagi.';

  @override
  String addPickBudget(String account) {
    return 'Budget di $account';
  }

  @override
  String get categoryFoodDrinks => 'Makan & minum';

  @override
  String get categoryGroceries => 'Belanja harian';

  @override
  String get categoryTransport => 'Transportasi';

  @override
  String get categoryShopping => 'Belanja';

  @override
  String get categoryBillsUtilities => 'Tagihan & utilitas';

  @override
  String get categoryHousing => 'Tempat tinggal';

  @override
  String get categoryHealth => 'Kesehatan';

  @override
  String get categoryEntertainment => 'Hiburan';

  @override
  String get categoryEducation => 'Pendidikan';

  @override
  String get categorySubscriptions => 'Langganan';

  @override
  String get categoryFamilyGifts => 'Keluarga & hadiah';

  @override
  String get categoryFeesAdmin => 'Biaya & admin';

  @override
  String get categoryOtherExpense => 'Pengeluaran lain';

  @override
  String get categorySalary => 'Gaji';

  @override
  String get categoryFreelance => 'Freelance';

  @override
  String get categoryBonus => 'Bonus';

  @override
  String get categoryGiftIncome => 'Hadiah';

  @override
  String get categoryInterest => 'Bunga';

  @override
  String get categoryRefund => 'Pengembalian dana';

  @override
  String get categoryOtherIncome => 'Pemasukan lain';

  @override
  String get addBackspace => 'Hapus angka';

  @override
  String get keyDivide => 'Bagi';

  @override
  String get keyMultiply => 'Kali';

  @override
  String get keySubtract => 'Kurang';

  @override
  String get keyAdd => 'Tambah';

  @override
  String get activityToday => 'Hari ini';

  @override
  String get activityYesterday => 'Kemarin';

  @override
  String activityDaysAgo(int days) {
    return '$days hari lalu';
  }

  @override
  String get activityAll => 'Semua';

  @override
  String activityBalance(String amount) {
    return 'Saldo $amount';
  }

  @override
  String get activityAllocation => 'Alokasi ke Budget';

  @override
  String get activityAdjustment => 'Penyesuaian saldo';

  @override
  String get activityOpening => 'Saldo awal';

  @override
  String get activityReversal => 'Pembatalan';

  @override
  String get activityVoided => 'Dibatalkan';

  @override
  String activityWas(String amount) {
    return 'Semula $amount';
  }

  @override
  String get reportInflow => 'Masuk';

  @override
  String get reportOutflow => 'Keluar';

  @override
  String get reportNet => 'Selisih';

  @override
  String get reportPrevMonth => 'Bulan sebelumnya';

  @override
  String get reportNextMonth => 'Bulan berikutnya';

  @override
  String get reportEmpty => 'Tidak ada pemasukan atau pengeluaran.';

  @override
  String get reportForeignExcluded =>
      'Transaksi mata uang asing belum punya kurs, jadi belum dihitung di laporan ini.';

  @override
  String reportForeignExcludedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count transaksi mata uang asing belum punya kurs, jadi belum dihitung di laporan ini.',
    );
    return '$_temp0';
  }

  @override
  String get reportRatioTitle => 'Pembagian uang';

  @override
  String get reportRatioPeriod => 'Periode penghasilan ini';

  @override
  String get reportRatioNeeds => 'Kebutuhan';

  @override
  String get reportRatioWants => 'Keinginan';

  @override
  String get reportRatioSavings => 'Tabungan';

  @override
  String reportRatioSetAside(String amount) {
    return '$amount disisihkan';
  }

  @override
  String reportRatioShare(String share, int target) {
    return '$share · target $target%';
  }

  @override
  String get reportRatioUnassigned => 'Tanpa jenis Budget';

  @override
  String get reportRatioEmpty =>
      'Belum ada pengeluaran atau tabungan di periode penghasilan ini.';

  @override
  String get reportTrendTitle => 'Enam bulan terakhir';

  @override
  String get reportTrendEmpty =>
      'Tidak ada pemasukan atau pengeluaran dalam enam bulan ini.';

  @override
  String reportTrendBar(String month, String inflow, String outflow) {
    return '$month: masuk $inflow, keluar $outflow';
  }

  @override
  String get journalTitle => 'Detail transaksi';

  @override
  String get journalTypeIncome => 'Pemasukan';

  @override
  String get journalTypeExpense => 'Pengeluaran';

  @override
  String get journalTypeBudgets => 'Pindah antar Budget';

  @override
  String get journalTypeAccounts => 'Pindah antar Wallet';

  @override
  String get journalTypeOther => 'Transaksi';

  @override
  String get journalNoNote => 'Tanpa catatan';

  @override
  String get journalVoided => 'Transaksi ini sudah dibatalkan.';

  @override
  String get journalAmended => 'Transaksi ini sudah diganti oleh koreksi.';

  @override
  String get journalEditNote => 'Ubah catatan';

  @override
  String get journalEdit => 'Ubah transaksi';

  @override
  String get journalVoid => 'Batalkan transaksi';

  @override
  String get journalVoidTitle => 'Batalkan transaksi ini?';

  @override
  String get journalVoidBody =>
      'Saldo kembali seperti sebelum transaksi. Transaksinya tetap ada di riwayat, ditandai dibatalkan.';

  @override
  String get journalVoidConfirm => 'Ya, batalkan';

  @override
  String get journalVoidKeep => 'Jangan';

  @override
  String get journalErrorNotAllowed =>
      'Pilihan ini tidak cocok untuk transaksi ini. Periksa Wallet dan Budget-nya, lalu coba lagi.';

  @override
  String get journalNote => 'Catatan';

  @override
  String get journalErrorReversed =>
      'Transaksi ini sudah dibatalkan atau tidak bisa dibatalkan.';

  @override
  String get walletFormInstitution => 'Bank atau dompet';

  @override
  String get pocketName => 'Nama Pocket';

  @override
  String get walletRename => 'Ubah nama';

  @override
  String get walletRenameTitle => 'Nama Wallet';

  @override
  String get walletAdjust => 'Sesuaikan saldo';

  @override
  String get walletAdjustTitle => 'Saldo sebenarnya';

  @override
  String get walletArchive => 'Arsipkan Wallet';

  @override
  String walletArchiveTitle(String name) {
    return 'Arsipkan Wallet $name?';
  }

  @override
  String get walletArchiveBody =>
      'Wallet dan Pocket-nya disembunyikan. Saldonya harus nol lebih dulu.';

  @override
  String get pocketErrorArchived =>
      'Pocket ini sudah diarsipkan. Kembali ke Wallet-nya.';

  @override
  String get pocketErrorNotFound =>
      'Pocket ini sudah tidak ada. Kembali ke Wallet-nya.';

  @override
  String get pocketErrorNotEmpty =>
      'Saldo atau Budget di Pocket ini belum kosong. Pindahkan dulu, lalu coba lagi.';

  @override
  String get pocketArchive => 'Arsipkan Pocket';

  @override
  String pocketArchiveTitle(String name) {
    return 'Arsipkan Pocket $name?';
  }

  @override
  String get pocketArchiveBody =>
      'Pocket disembunyikan. Saldo dan Budget-nya harus nol lebih dulu.';

  @override
  String get walletArchiveConfirm => 'Arsipkan';

  @override
  String get walletErrorNotEmpty =>
      'Saldo atau Budget di Wallet ini belum kosong. Pindahkan dulu, lalu coba lagi.';

  @override
  String get walletErrorLimit => 'Batas jumlah Wallet tercapai.';

  @override
  String get errorVersion =>
      'Data ini baru diubah di tempat lain. Buka lagi, lalu coba lagi.';

  @override
  String get budgetRename => 'Ubah nama';

  @override
  String get budgetRenameTitle => 'Nama Budget';

  @override
  String get budgetEditLimit => 'Ubah batas';

  @override
  String get budgetEditLimitTitle => 'Batas Budget (0 untuk tanpa batas)';

  @override
  String get budgetEditTarget => 'Ubah target';

  @override
  String get budgetEditTargetTitle => 'Target tabungan';

  @override
  String get budgetArchive => 'Arsipkan Budget';

  @override
  String budgetArchiveTitle(String name) {
    return 'Arsipkan Budget $name?';
  }

  @override
  String get budgetArchiveBody =>
      'Budget disembunyikan. Isinya harus nol lebih dulu.';

  @override
  String get budgetArchiveConfirm => 'Arsipkan';

  @override
  String get budgetErrorNotEmpty =>
      'Budget ini masih berisi uang. Pindahkan dulu, lalu coba lagi.';

  @override
  String get budgetKind => 'Ubah jenis';

  @override
  String get budgetKindTitle => 'Jenis Budget';

  @override
  String get budgetKindDropTitle => 'Ubah jenis Budget ini?';

  @override
  String budgetKindDropBody(String amount, String date) {
    return 'Target $amount dan tanggalnya, $date, dihapus. Uang di Budget tetap ada.';
  }

  @override
  String budgetKindDropBodyNoDate(String amount) {
    return 'Target $amount dihapus. Uang di Budget tetap ada.';
  }

  @override
  String get budgetKindDropConfirm => 'Ubah jenis';

  @override
  String get budgetPeriod => 'Ubah periode';

  @override
  String get budgetPeriodTitle => 'Periode batas';

  @override
  String get budgetPeriodHint =>
      'Pilih Tanpa batas untuk menghapus batas Budget ini.';

  @override
  String get budgetPeriodNone => 'Tanpa batas';

  @override
  String get budgetKindNeeds => 'Kebutuhan';

  @override
  String get budgetKindWants => 'Keinginan';

  @override
  String get budgetKindSavings => 'Tabungan';

  @override
  String get budgetPeriodDaily => 'Harian';

  @override
  String get budgetPeriodWeekly => 'Mingguan';

  @override
  String get budgetPeriodMonthly => 'Bulanan';

  @override
  String get budgetTargetRemove => 'Hapus target';

  @override
  String get budgetTargetRemoveTitle => 'Hapus target ini?';

  @override
  String get budgetEditDate => 'Ubah tanggal';

  @override
  String get budgetErrorSystem => 'Dana Bebas tidak bisa diubah.';

  @override
  String get seeAll => 'Lihat semua';

  @override
  String get transferFrom => 'Dari';

  @override
  String get transferTo => 'Ke';

  @override
  String get transferReview => 'Tinjau';

  @override
  String get transferNotSpent => 'Tidak dihitung sebagai pengeluaran';

  @override
  String transferAfter(String amount) {
    return '$amount sesudah';
  }

  @override
  String get transferSame => 'Asal dan tujuan sama.';

  @override
  String transferTitle(String from, String to) {
    return '$from ke $to';
  }

  @override
  String get transferCurrency => 'Beda mata uang belum bisa dipindahkan.';

  @override
  String get envelopeListTitle => 'Budget';

  @override
  String get budgetsTotal => 'Total di Budget';

  @override
  String get budgetRemaining => 'Tersisa';

  @override
  String get budgetLimit => 'Limit periode';

  @override
  String get budgetSaved => 'Terkumpul';

  @override
  String get budgetGoal => 'Target';

  @override
  String get budgetInWallets => 'Ada di wallet';

  @override
  String get budgetHistory => 'Riwayat periode ini';

  @override
  String get envelopeListEmpty => 'Belum ada Budget.';

  @override
  String introPageOf(int current, int total) {
    return 'Slide $current dari $total';
  }

  @override
  String get introCardsTitle => 'Semua *rekening* rapi.';

  @override
  String get introCardsBody => 'Bank, e-wallet, dan tunai di satu layar.';

  @override
  String get introChipBill => 'Listrik';

  @override
  String get introChipBillDue => 'jatuh tempo 3 hari';

  @override
  String get introBudgetsTitle => 'Tahu yang *boleh dipakai.*';

  @override
  String get introBudgetsBody => 'Sisa setelah dibagi jadi Dana Bebas.';

  @override
  String get introBudgetFood => 'Makan';

  @override
  String get introBudgetTransport => 'Transport';

  @override
  String get introBudgetBills => 'Tagihan';

  @override
  String get introRecordTitle => 'Catat *sekali ucap.*';

  @override
  String get introRecordBody => 'Bilang atau ketik, Simpul yang mengisi.';

  @override
  String get welcomeHaveAccount => 'Sudah punya akun?';

  @override
  String welcomeGoToSlide(int n) {
    return 'Ke slide $n';
  }

  @override
  String get amountsHide => 'Sembunyikan nominal';

  @override
  String get amountsShow => 'Tampilkan nominal';

  @override
  String get billsUpdateAmount => 'Perbarui nominal tagihan';

  @override
  String billsUpdateFrom(Object from, Object to) {
    return 'Dari $from jadi $to, mulai jatuh tempo berikutnya.';
  }

  @override
  String get billsUpdateFailed =>
      'Pembayaran tersimpan, tapi nominal tagihan belum berubah.';

  @override
  String overviewSafe(Object amount) {
    return 'Aman $amount per hari';
  }

  @override
  String get activityPeriod => 'Periode';

  @override
  String get activityPeriodAll => 'Semua riwayat';

  @override
  String get periodTwoWeeks => '14 hari terakhir';

  @override
  String get periodThirtyDays => '30 hari terakhir';

  @override
  String get periodQuarter => '3 bulan terakhir';

  @override
  String get periodCustom => 'Pilih tanggal';

  @override
  String activityPerDay(Object amount) {
    return '$amount per hari';
  }

  @override
  String get billsUnpaid => 'Belum dibayar bulan ini';

  @override
  String get billsUnpaidYear => 'Belum dibayar tahun ini';

  @override
  String get billsLastPaid => 'Terakhir dibayar';

  @override
  String get billsPrevYear => 'Tahun sebelumnya';

  @override
  String get billsNextYear => 'Tahun berikutnya';

  @override
  String get billsAsCards => 'Lihat sebagai kartu';

  @override
  String get billsAsList => 'Lihat sebagai daftar';

  @override
  String get billsToPay => 'Belum dibayar';

  @override
  String get billsComing => 'Akan jatuh tempo';

  @override
  String billsEveryWeek(Object day) {
    return 'Tiap $day';
  }

  @override
  String billsEveryTwoWeeks(Object day) {
    return 'Tiap dua minggu, $day';
  }

  @override
  String billsEveryMonth(Object day) {
    return 'Tiap tanggal $day';
  }

  @override
  String billsEveryQuarter(Object day) {
    return 'Tiap 3 bulan, tanggal $day';
  }

  @override
  String billsEveryYear(Object date) {
    return 'Tiap $date';
  }

  @override
  String get billsPaid => 'Sudah dibayar';

  @override
  String get billsTotal => 'Total';

  @override
  String get billsLater => 'Nanti';

  @override
  String get billsIncome => 'Pemasukan rutin';

  @override
  String get billsEmpty => 'Belum ada tagihan';

  @override
  String get billsAdd => 'Tambah tagihan';

  @override
  String billsOverdueDays(int days) {
    return '$days hari lewat';
  }

  @override
  String get billsToday => 'Hari ini';

  @override
  String get billsTomorrow => 'Besok';

  @override
  String get billsCardDetail => 'Detail';

  @override
  String get billsCardClose => 'Tutup tagihan';

  @override
  String billsFrom(String wallet) {
    return 'Dari $wallet';
  }

  @override
  String billsFromBudget(String wallet, String budget) {
    return 'Dari $wallet, Budget $budget';
  }

  @override
  String get billsMarkPaid => 'Tandai dibayar';

  @override
  String get billsMarkReceived => 'Tandai diterima';

  @override
  String get billsAmount => 'Nominal';

  @override
  String get billsDate => 'Tanggal';

  @override
  String billsNextDue(String date) {
    return 'Jatuh tempo berikutnya $date.';
  }

  @override
  String get billsSavePayment => 'Simpan pembayaran';

  @override
  String get billsSaveReceipt => 'Simpan penerimaan';

  @override
  String get billsFormTitle => 'Tagihan baru';

  @override
  String get billsEditTitle => 'Ubah tagihan';

  @override
  String get billsEdit => 'Ubah';

  @override
  String get billsDue => 'Jatuh tempo';

  @override
  String get billsKindExpense => 'Pengeluaran';

  @override
  String get billsKindIncome => 'Pemasukan';

  @override
  String get billsName => 'Nama';

  @override
  String get billsWallet => 'Wallet';

  @override
  String get billsBudget => 'Budget';

  @override
  String get billsNoChoice => 'Tanpa';

  @override
  String get billsCycle => 'Siklus';

  @override
  String get billsCycleWeekly => 'Mingguan';

  @override
  String get billsCycleBiweekly => 'Dua mingguan';

  @override
  String get billsCycleMonthly => 'Bulanan';

  @override
  String get billsCycleQuarterly => 'Tiga bulanan';

  @override
  String get billsCycleYearly => 'Tahunan';

  @override
  String get billsStart => 'Mulai';

  @override
  String get billsSaveBill => 'Simpan tagihan';

  @override
  String get billsAmountInvalid => 'Isi nominal lebih dari nol.';

  @override
  String get billsNameRequired => 'Isi nama tagihan.';

  @override
  String get wealthNet => 'Kekayaan bersih';

  @override
  String get wealthRowWallets => 'Wallet';

  @override
  String get wealthRowInvestments => 'Investasi';

  @override
  String get wealthRowDebts => 'Utang';

  @override
  String wealthRowRate(String date) {
    return 'Kurs $date';
  }

  @override
  String get wealthInvestmentsEmpty => 'Belum ada investasi.';

  @override
  String get wealthAddAsset => 'Tambah aset';

  @override
  String get wealthAssetsTitle => 'Investasi';

  @override
  String get wealthValueNow => 'Nilai sekarang';

  @override
  String get wealthUnrealised => 'Untung belum direalisasi';

  @override
  String get wealthClassStock => 'Saham';

  @override
  String get wealthClassFund => 'Reksa dana';

  @override
  String get wealthClassGold => 'Emas';

  @override
  String get wealthClassCrypto => 'Kripto';

  @override
  String get wealthClassDeposit => 'Deposito';

  @override
  String get wealthUnitShare => 'lembar';

  @override
  String get wealthFieldShares => 'Jumlah lembar';

  @override
  String get wealthUnitLot => 'lot';

  @override
  String get wealthUnitUnit => 'unit';

  @override
  String get wealthUnitGram => 'gram';

  @override
  String get wealthUnitCoin => 'koin';

  @override
  String wealthQuantity(String amount, String unit) {
    return '$amount $unit';
  }

  @override
  String wealthAssetSub(String quantity, String date) {
    return '$quantity, harga $date';
  }

  @override
  String wealthMatures(String date) {
    return 'Cair $date';
  }

  @override
  String wealthRatePerYear(String rate) {
    return '$rate setahun';
  }

  @override
  String get wealthFootnote =>
      'Harga diisi sendiri. Hanya kurs USD/IDR yang otomatis.';

  @override
  String get wealthNewTitle => 'Aset baru';

  @override
  String get wealthEstimate => 'Perkiraan nilai';

  @override
  String get wealthCost => 'Modal';

  @override
  String get wealthFieldName => 'Nama';

  @override
  String get wealthFieldSymbol => 'Simbol';

  @override
  String get wealthFieldLots => 'Jumlah lot';

  @override
  String get wealthFieldUnits => 'Jumlah unit';

  @override
  String get wealthFieldGrams => 'Jumlah (gram)';

  @override
  String get wealthFieldCoins => 'Jumlah koin';

  @override
  String get wealthFieldBuyPrice => 'Harga beli (opsional)';

  @override
  String get wealthFieldNowPrice => 'Harga sekarang';

  @override
  String get wealthFieldPrincipal => 'Pokok';

  @override
  String get wealthLotHint => '1 lot = 100 lembar.';

  @override
  String get wealthSave => 'Simpan aset';

  @override
  String get wealthErrorRequired => 'Wajib diisi.';

  @override
  String get wealthErrorAmount => 'Isi jumlah yang valid, lebih dari 0.';

  @override
  String wealthErrorTooLong(int max) {
    return 'Terlalu panjang. Pakai paling banyak $max karakter.';
  }

  @override
  String get wealthClassDebt => 'Utang';

  @override
  String get wealthFieldOriginal => 'Jumlah awal';

  @override
  String get wealthFieldOwed => 'Sisa utang';

  @override
  String get wealthFieldCurrency => 'Mata uang';

  @override
  String get wealthFieldMaturity => 'Jatuh tempo';

  @override
  String get wealthPickDate => 'Pilih tanggal';

  @override
  String get wealthFieldInterest => 'Bunga setahun (%)';

  @override
  String get wealthFieldNote => 'Catatan';

  @override
  String get wealthEditTitle => 'Ubah aset';

  @override
  String wealthLockedHint(String kind, String currency) {
    return '$kind, $currency. Jenis dan mata uang tidak bisa diubah setelah disimpan.';
  }

  @override
  String get wealthArchive => 'Arsipkan aset';

  @override
  String wealthArchiveTitle(String name) {
    return 'Arsipkan $name?';
  }

  @override
  String get wealthArchiveBody =>
      'Tidak lagi dihitung dalam kekayaan bersih. Aplikasi belum bisa mengembalikannya.';

  @override
  String get wealthErrorInvalid =>
      'Ada isian aset yang tidak valid. Periksa kolomnya, lalu coba lagi.';

  @override
  String get wealthErrorLimit =>
      'Batas jumlah aset sudah tercapai. Arsipkan aset yang tidak lagi kamu pegang, lalu coba lagi.';

  @override
  String get wealthErrorConflict =>
      'Aset ini diubah di tempat lain. Versi terbaru sudah dimuat dan isianmu masih ada. Simpan lagi untuk menimpanya, atau kembali untuk membuangnya.';

  @override
  String get wealthErrorGone =>
      'Aset ini sudah diarsipkan atau dihapus. Kembali ke daftar.';

  @override
  String wealthRateStale(String date) {
    return 'Kurs ini dari $date, sudah lebih dari 4 hari. Angka hasil konversi bisa meleset.';
  }

  @override
  String get wealthFxUnavailable =>
      'Kurs USD/IDR belum tersimpan, jadi angka belum bisa dikonversi. Coba lagi nanti, atau tampilkan mata uang dasarmu.';

  @override
  String get wealthSummaryFailed =>
      'Kekayaan bersih tidak bisa dimuat. Periksa koneksimu, lalu coba lagi.';

  @override
  String get wealthAssetsFailed =>
      'Investasimu tidak bisa dimuat. Periksa koneksimu, lalu coba lagi.';

  @override
  String totalShownIn(String currency) {
    return 'Total ditampilkan dalam $currency';
  }

  @override
  String wealthShowCurrency(String currency) {
    return 'Tampilkan dalam $currency';
  }

  @override
  String get wealthLoading => 'Memuat kekayaan';

  @override
  String get cardsAdd => 'Tambah kartu';

  @override
  String get cardsFooter => 'Bisa dibuka tanpa internet. Favorit di atas.';

  @override
  String get cardsEmptyTitle => 'Belum ada kartu member';

  @override
  String get cardsEmptyBody =>
      'Simpan nomornya sekali, lalu tunjukkan kodenya di kasir.';

  @override
  String cardsEndsIn(String last4) {
    return 'Berakhir $last4';
  }

  @override
  String get cardsFavorite => 'Favorit';

  @override
  String get cardsSampleShop => 'Toko langganan';

  @override
  String get cardsSampleGym => 'Gym';

  @override
  String get cardsSampleCafe => 'Kedai kopi';

  @override
  String get cardsBought => 'Belanja di sini';

  @override
  String cardsBoughtCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi',
    );
    return '$_temp0';
  }

  @override
  String get cardsBoughtMore => '50+ transaksi';

  @override
  String cardsBoughtAt(String name) {
    return 'Belanja di $name';
  }

  @override
  String get cardsFull => 'Layar penuh';

  @override
  String get cardsClose => 'Tutup kartu';

  @override
  String get cardsTurnToCode => 'Ketuk kartu untuk melihat kodenya.';

  @override
  String get cardsShowCode => 'Tampilkan kode';

  @override
  String get cardsShowFront => 'Tampilkan sisi depan';

  @override
  String get cardsDetailHint =>
      'Naikkan kecerahan layar agar kode mudah dipindai.';

  @override
  String get cardsMenu => 'Menu kartu';

  @override
  String get cardsFavoriteAdd => 'Jadikan favorit';

  @override
  String get cardsFavoriteRemove => 'Hapus dari favorit';

  @override
  String get cardsCopyNumber => 'Salin nomor';

  @override
  String get cardsCopied => 'Nomor disalin';

  @override
  String get cardsDelete => 'Hapus kartu';

  @override
  String cardsDeleteTitle(String name) {
    return 'Hapus kartu $name?';
  }

  @override
  String get cardsDeleteBody =>
      'Nomornya ikut terhapus dan tidak bisa dikembalikan.';

  @override
  String get cardsNewTitle => 'Kartu baru';

  @override
  String get cardsPreviewName => 'Nama kartu';

  @override
  String cardsColor(int n) {
    return 'Warna $n';
  }

  @override
  String get cardsName => 'Nama';

  @override
  String get cardsNumber => 'Nomor';

  @override
  String get cardsNote => 'Catatan';

  @override
  String get cardsNoteHint => 'Opsional';

  @override
  String get cardsFormat => 'Format kode';

  @override
  String get cardsFormatCode128 => 'Code128';

  @override
  String get cardsFormatEan13 => 'EAN13';

  @override
  String get cardsFormatCode39 => 'Code39';

  @override
  String get cardsSave => 'Simpan kartu';

  @override
  String get cardsErrRequired => 'Wajib diisi.';

  @override
  String get cardsErrNameLong => 'Maksimal 60 karakter.';

  @override
  String get cardsErrNumberLong => 'Maksimal 64 karakter.';

  @override
  String get cardsErrCharset =>
      'Ada karakter yang tidak bisa digambar format ini.';

  @override
  String get cardsErrEanLength => 'Isi 13 angka.';

  @override
  String get cardsErrCheckDigit =>
      'Angka terakhir tidak cocok. Periksa nomornya.';

  @override
  String get cardsErrLimit =>
      'Batas kartu tercapai. Hapus kartu yang tidak dipakai, lalu simpan lagi.';

  @override
  String get cardsErrNumberInvalid =>
      'Nomor ini tidak cocok dengan format kode. Periksa lagi.';

  @override
  String get cardsErrNoteLong => 'Maksimal 140 karakter.';

  @override
  String get cardsErrOffline =>
      'Tidak ada koneksi. Sambungkan internet, lalu coba lagi.';

  @override
  String get cardsErrGone =>
      'Kartu ini sudah dihapus di perangkat lain. Daftar sudah diperbarui.';

  @override
  String get cardsLoading => 'Memuat kartu...';

  @override
  String get cardsLoadFailed =>
      'Kartu tidak bisa dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get cardsRetry => 'Coba lagi';

  @override
  String get cardsOffline =>
      'Menampilkan salinan yang tersimpan di perangkat ini. Mengubah kartu butuh internet.';

  @override
  String get cardsEditTitle => 'Ubah kartu';

  @override
  String get cardsEdit => 'Ubah kartu';

  @override
  String get cardsMoveUp => 'Geser ke atas';

  @override
  String get cardsMoveDown => 'Geser ke bawah';

  @override
  String get cardsFormatQr => 'QR';

  @override
  String get cardsCodeUnavailable =>
      'Kode ini belum bisa digambar di perangkat ini. Pakai nomor di bawahnya.';

  @override
  String get cardsBrightnessRaised =>
      'Kecerahan layar dinaikkan selama kode terlihat.';

  @override
  String tourStepOf(int n, int total) {
    return 'Langkah $n dari $total';
  }

  @override
  String get tourSkip => 'Lewati tur';

  @override
  String get tourNext => 'Lanjut';

  @override
  String get tourFinish => 'Selesai';

  @override
  String tourNextTo(String place) {
    return 'Lanjut: $place';
  }

  @override
  String get tourPlaceBudgets => 'Budget';

  @override
  String get tourPlaceBills => 'Tagihan';

  @override
  String get tourRecordTitle => 'Catat pengeluaran';

  @override
  String get tourRecordBody =>
      'Ada yang baru kamu beli? Ketuk +. Belum ada, lanjut saja.';

  @override
  String get tourRecordButton => 'Catat';

  @override
  String get tourHint =>
      'Ketik angka, lalu Simpan. Wallet dan Budget sudah terisi.';

  @override
  String get tourRecordedTitle => 'Tercatat';

  @override
  String get tourRecordedBody =>
      'Pengeluaranmu tersimpan dan sudah mengurangi Budget-nya.';

  @override
  String get tourBudgetsTitle => 'Tiap Budget punya tenggat';

  @override
  String get tourBudgetsBody =>
      'Batas belanja sampai gajian, tagihan di tanggalnya, tabungan di tanggal targetnya.';

  @override
  String get tourBillsTitle => 'Sudah dibayar? Ketuk tagihannya';

  @override
  String get tourBillsBody =>
      'Simpul mencatat pengeluarannya dan menggeser tenggat ke bulan berikutnya.';

  @override
  String get tourDoneTitle => 'Tur selesai.';

  @override
  String get tourDoneBody => 'Ini yang sudah kamu atur.';

  @override
  String tourSummaryWallets(int count) {
    return '$count Wallet';
  }

  @override
  String tourSummaryBudgets(int count) {
    return '$count Budget';
  }

  @override
  String tourSummaryBills(int count) {
    return '$count tagihan';
  }

  @override
  String tourSummaryBillsNext(String date) {
    return 'berikutnya $date';
  }

  @override
  String get tourSummaryBudgetsNote => 'masing-masing bertenggat';

  @override
  String get tourSummaryNone => 'belum ada';

  @override
  String get tourWhenReady => 'Kalau sudah siap';

  @override
  String get tourMoreWallet => 'Wallet lain';

  @override
  String get tourMoreWalletNote => 'tambah lagi';

  @override
  String get tourMoreAssets => 'Aset';

  @override
  String get tourMoreAssetsNote => 'emas, saham';

  @override
  String get tourOpenHome => 'Buka Home';

  @override
  String get tourReplayHint => 'Bisa diulang dari Pengaturan.';

  @override
  String get settingsTour => 'Ulangi tur produk';

  @override
  String get billsMonthly => 'Per bulan';

  @override
  String get billsMonthlyExcludes =>
      'Item dalam mata uang lain belum dihitung.';

  @override
  String get billsPaused => 'Dijeda';

  @override
  String get billsPausedHint => 'Tidak jatuh tempo sampai dilanjutkan.';

  @override
  String get loading => 'Memuat';

  @override
  String get loadingSlow =>
      'Ini lebih lama dari biasanya. Periksa koneksi, lalu coba lagi.';

  @override
  String get billsLoadFailed =>
      'Tagihan gagal dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get billsErrorPaused =>
      'Tagihan ini sedang dijeda. Lanjutkan dulu, lalu tandai dibayar.';

  @override
  String get billsErrorGone =>
      'Tagihan ini sudah berubah atau dihapus. Daftar sudah dimuat ulang.';

  @override
  String billsErrorLimit(int max) {
    return 'Batas $max tagihan tercapai, yang dijeda ikut dihitung. Hapus yang tidak dipakai, lalu coba lagi.';
  }

  @override
  String get billsErrorChanged =>
      'Tagihan ini berubah. Muat ulang, lalu coba lagi.';

  @override
  String get billsErrorBudget =>
      'Wallet ini hanya untuk pencatatan, jadi tagihannya tidak bisa memakai Budget.';

  @override
  String get billsErrorAccount =>
      'Wallet ini diarsipkan atau punya Pocket. Pilih yang lain.';

  @override
  String get billsErrorInvalid =>
      'Ada isian yang tidak valid. Periksa nama, jumlah, dan tanggal mulai.';

  @override
  String get billsNeedAccount => 'Tambah Wallet dulu, lalu buat tagihan.';

  @override
  String get billsPause => 'Jeda';

  @override
  String get billsResume => 'Lanjutkan';

  @override
  String get billsDelete => 'Hapus';

  @override
  String billsDeleteTitle(String name) {
    return 'Hapus tagihan $name?';
  }

  @override
  String get billsDeleteBody =>
      'Yang sudah tercatat tetap ada di Aktivitas. Tagihan ini tidak akan muncul lagi.';

  @override
  String get allocateTitle => 'Bagikan pemasukan';

  @override
  String get allocateRepeat => 'Ulangi terakhir';

  @override
  String get allocateFill => 'Isi kekurangan';

  @override
  String allocateNeed(String amount) {
    return 'Butuh $amount';
  }

  @override
  String allocateTarget(String amount) {
    return 'Target $amount';
  }

  @override
  String get allocateLeft => 'Sisa di Dana Bebas';

  @override
  String get allocateSave => 'Simpan pembagian';

  @override
  String allocateSaved(String amount, int count) {
    return '$amount dibagikan ke $count Budget';
  }

  @override
  String allocateErrorOver(String amount) {
    return 'Lebih $amount dari Dana Bebas. Kecilkan salah satu jumlah.';
  }

  @override
  String get allocateErrorTooMany =>
      'Satu pembagian paling banyak 30 Budget. Kosongkan beberapa.';

  @override
  String get allocateErrorFunds =>
      'Dana Bebas sudah tidak cukup. Periksa jumlahnya, lalu coba lagi.';

  @override
  String get allocateLastNone =>
      'Belum ada pembagian sebelumnya di Wallet ini.';

  @override
  String get allocateFillNone => 'Tidak ada Budget yang kurang di Wallet ini.';

  @override
  String get allocateNoFreeFunds =>
      'Dana Bebas Wallet ini kosong. Catat pemasukan dulu.';

  @override
  String get allocateNoAccounts => 'Belum ada Wallet dengan Budget.';

  @override
  String get allocateAction => 'Alokasikan';

  @override
  String get allocateLoadFailed =>
      'Gagal memuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get allocateErrorInvalid =>
      'Ada jumlah yang tidak valid. Isi angka saja, paling besar Rp 999.999.999.999.';

  @override
  String get transferFxSend => 'Kamu kirim';

  @override
  String get transferFxReceive => 'Kamu terima';

  @override
  String transferFxRate(String rate) {
    return 'Kursmu: 1 USD = $rate';
  }

  @override
  String fxReference(String date, String rate) {
    return 'Kurs acuan $date: 1 USD = $rate';
  }

  @override
  String get transferFxNoRate =>
      'Kurs acuan belum tersimpan. Ketik jumlah yang kamu terima.';

  @override
  String get transferFxNeedsIn => 'Ketik jumlah yang kamu terima.';

  @override
  String get transferFxDeviation =>
      'Kurs ini berbeda lebih dari 5% dari kurs acuan. Cek lagi kedua jumlahnya.';

  @override
  String fxStale(String date) {
    return 'Kurs acuan dari $date, lebih dari 4 hari lalu.';
  }

  @override
  String get transferFxUseReference => 'Pakai kurs acuan';

  @override
  String transferFxSaved(String out, String into) {
    return '$out jadi $into';
  }

  @override
  String get fxTotalPartial =>
      'Total ini hanya menghitung Wallet dalam mata uang utama. Kurs belum tersimpan untuk mengonversi yang lain.';

  @override
  String fxFlowExcluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transaksi mata uang asing belum dihitung.',
    );
    return '$_temp0';
  }

  @override
  String get fxFlowApproximated =>
      'Sebagian jumlah memakai kurs terdekat yang tersedia.';

  @override
  String transferFxDetail(String out, String into) {
    return '$out jadi $into';
  }

  @override
  String get budgetsNewTarget => 'Target baru';

  @override
  String get targetFormTitle => 'Target baru';

  @override
  String get targetAmount => 'Jumlah target';

  @override
  String get targetDate => 'Tanggal target';

  @override
  String get targetDatePick => 'Pilih tanggal';

  @override
  String get targetWallet => 'Simpan di';

  @override
  String get targetFirst => 'Jumlah';

  @override
  String get targetSave => 'Simpan target';

  @override
  String targetSaved(String name) {
    return '$name dibuat';
  }

  @override
  String get targetNoAccount => 'Target butuh Wallet dengan Budget.';

  @override
  String get targetErrorName => 'Beri nama 1 sampai 40 huruf.';

  @override
  String targetErrorTarget(String max) {
    return 'Isi target paling banyak $max.';
  }

  @override
  String get targetErrorDate => 'Pilih tanggal setelah hari ini.';

  @override
  String get targetErrorAmount => 'Isi jumlah yang disisihkan.';

  @override
  String budgetProgress(int percent) {
    return '$percent% terkumpul';
  }

  @override
  String get budgetNeeded => 'Sisihkan tiap periode';

  @override
  String get budgetReached => 'Target tercapai';

  @override
  String get tourPlaceTargets => 'Target';

  @override
  String get tourTargetsTitle => 'Target tabungan';

  @override
  String get tourTargetsBody =>
      'Target menunjukkan sudah sampai mana dan berapa yang perlu disisihkan tiap periode pemasukan agar tercapai tepat waktu.';

  @override
  String get budgetsNew => 'Budget baru';

  @override
  String get budgetFormSave => 'Simpan Budget';

  @override
  String get budgetFormErrorName => 'Isi nama, maksimal 40 huruf.';

  @override
  String get budgetFormErrorLimit => 'Isi limit di atas nol.';

  @override
  String get budgetFormErrorFull =>
      'Sudah mencapai batas jumlah Budget. Arsipkan salah satu dulu.';

  @override
  String budgetCreated(String name) {
    return 'Budget $name dibuat';
  }

  @override
  String get walletAssetsTotal => 'Total aset';

  @override
  String get walletDesign => 'Ubah skin kartu';

  @override
  String get cardEditTitle => 'Skin kartu';

  @override
  String get cardEditDebit => 'Debit';

  @override
  String get cardEditCredit => 'Kredit';

  @override
  String get cardEditPlain => 'Polos';

  @override
  String cardEditColor(Object hex) {
    return 'Warna $hex';
  }

  @override
  String get walletSeeAssets => 'Rincian aset';

  @override
  String get navBills => 'Tagihan';

  @override
  String get addMenuQuick => 'Catat cepat';

  @override
  String get addMenuManual => 'Catat manual';

  @override
  String get addMenuClose => 'Tutup menu';

  @override
  String get addMenuVoice => 'Catat dengan suara';

  @override
  String get quickHint => 'Tulis di sini atau ketuk mik';

  @override
  String quickFull(String wallet, String budget) {
    return 'Kopi 25rb x 4 pakai $wallet$budget kemarin';
  }

  @override
  String quickFullBudget(String name) {
    return ' budget $name';
  }

  @override
  String get quickParts =>
      'Catatan, harga, kali atau bagi, Wallet, Budget, tanggal. Urutannya bebas.';

  @override
  String get quickTry => 'Coba contoh ini';

  @override
  String get quickKeypad => 'Kembali ke keypad';

  @override
  String get voicePrivacy =>
      'Suara diproses layanan ponsel atau browser, bukan Simpul.';

  @override
  String get voiceStart => 'Mulai bicara';

  @override
  String get voiceListening => 'Mendengarkan';

  @override
  String get voiceFailed => 'Suara tidak terbaca. Coba lagi atau ketik saja.';

  @override
  String get addKind => 'Jenis catatan';

  @override
  String get addNoteHint => 'Catatan (opsional)';

  @override
  String get addCategoryAll => 'Semua';

  @override
  String get pickClose => 'Tutup pilihan';

  @override
  String get calendarPrevYear => 'Tahun sebelumnya';

  @override
  String get calendarNextYear => 'Tahun berikutnya';

  @override
  String get billsPrevMonth => 'Bulan sebelumnya';

  @override
  String get billsNextMonth => 'Bulan berikutnya';

  @override
  String billsDayCount(String date, int count) {
    return '$date, $count tagihan';
  }

  @override
  String billsPaidName(String name) {
    return '$name (dibayar)';
  }

  @override
  String billsPaidOn(String date) {
    return 'Dibayar $date';
  }

  @override
  String billsDayNone(int days) {
    return 'Tidak ada tagihan di tanggal ini.';
  }

  @override
  String billsDaySpan(int from, int to, String month) {
    return '$from - $to $month';
  }

  @override
  String get billsDayClear => 'Tampilkan semua';

  @override
  String get billsDayHint => 'Ketuk tanggal lain untuk memilih rentang';

  @override
  String get homeMenuOpen => 'Buka menu';

  @override
  String get spacesTitle => 'Pindah Space';

  @override
  String get spaceMain => 'Utama';

  @override
  String get spaceNew => 'Space baru';

  @override
  String get spaceName => 'Nama Space';

  @override
  String get spaceNameHint => 'Usaha, Keluarga, Liburan';

  @override
  String get spaceCreate => 'Buat Space';

  @override
  String get spaceLoadFailed =>
      'Daftar Space gagal dimuat. Periksa koneksi, lalu coba lagi.';

  @override
  String get spaceSwitchFailed =>
      'Belum bisa pindah Space. Periksa koneksi, lalu coba lagi.';

  @override
  String get spaceLimit => 'Batas 5 Space sudah tercapai.';

  @override
  String get spaceSample => 'Coba dengan data contoh';

  @override
  String get spaceSampleHint => 'Space terpisah. Uangmu tidak berubah.';

  @override
  String get spaceSampleFailed =>
      'Data contoh belum bisa dibuat. Periksa koneksimu, lalu coba lagi.';

  @override
  String get spaceSampleRemoveTitle => 'Hapus data contoh?';

  @override
  String get spaceSampleRemoveBody =>
      'Space contoh dan semua isinya dihapus. Space lain tetap ada.';

  @override
  String get spaceSampleRemoveConfirm => 'Hapus';

  @override
  String get spaceNameRequired => 'Isi nama Space.';

  @override
  String get spaceSetup => 'Belum disiapkan';

  @override
  String get activityFilter => 'Filter';

  @override
  String get activityKindAll => 'Semua jenis';

  @override
  String get activityKindExpense => 'Pengeluaran';

  @override
  String get activityKindIncome => 'Pemasukan';

  @override
  String get activityKindTransfer => 'Transfer';

  @override
  String get activityWalletAll => 'Semua Wallet';

  @override
  String get activityNoMatch => 'Tidak ada yang cocok';

  @override
  String get activityWalletPick => 'Pilih wallet';

  @override
  String get activitySearchOpen => 'Cari transaksi';

  @override
  String get activitySearchHint => 'Catatan, Wallet, Budget, kategori';

  @override
  String activityEarnedIn(String month) {
    return 'Pemasukan $month';
  }

  @override
  String activityMovedIn(String month) {
    return 'Transfer $month, ke mana';
  }

  @override
  String get activityNoIncome => 'Belum ada pemasukan di periode ini.';

  @override
  String get activityNoTransfers => 'Belum ada transfer di periode ini.';

  @override
  String get activityChart => 'Grafik bulan ini';

  @override
  String activitySpentIn(Object month) {
    return 'Pengeluaran $month';
  }

  @override
  String get activityIncomeTotal => 'Pemasukan';

  @override
  String get activitySpentToday => 'Hari ini';

  @override
  String get activityOther => 'Lainnya';

  @override
  String get activityNoCategory => 'Tanpa kategori';

  @override
  String get activityNoSpending => 'Belum ada pengeluaran di periode ini.';

  @override
  String get activityChartFailed => 'Grafik gagal dimuat.';

  @override
  String activitySlice(Object amount, Object name, Object percent) {
    return '$name, $amount, $percent';
  }

  @override
  String categorySheetNote(String month, String place) {
    return '$month, $place';
  }

  @override
  String categoryHidden(int count) {
    return '$count transaksi di Wallet yang diarsipkan tidak ditampilkan di sini.';
  }

  @override
  String get categoryNoRows => 'Belum ada transaksi di sini';

  @override
  String get targetsTitle => 'Target';

  @override
  String targetToGo(Object amount) {
    return '$amount lagi';
  }

  @override
  String targetOf(Object amount) {
    return 'dari $amount';
  }

  @override
  String targetDueOn(Object date) {
    return 'sampai $date';
  }

  @override
  String get targetReached => 'Tercapai';

  @override
  String get targetSlide => 'Geser untuk menabung';

  @override
  String targetSaveAmount(Object amount) {
    return 'Simpan $amount';
  }

  @override
  String targetSlideLabel(Object name) {
    return 'Tabung ke $name';
  }

  @override
  String targetFrom(Object account) {
    return 'dari Dana Bebas $account';
  }

  @override
  String targetAdded(Object amount, Object name) {
    return '$amount masuk ke $name';
  }

  @override
  String get targetNoFunds => 'Dana Bebas kosong. Catat pemasukan dulu.';

  @override
  String get targetOpen => 'Detail';

  @override
  String get budgetsLimits => 'Budget bulanan';

  @override
  String get navGoals => 'Target';

  @override
  String get targetsEmpty => 'Belum ada target';

  @override
  String get addMenuCard => 'Kartu member baru';

  @override
  String get addMenuWallet => 'Wallet baru';

  @override
  String get addMenuGoal => 'Target baru';

  @override
  String get streakShareTitle => 'Bagikan streak';

  @override
  String get streakShareSquare => 'Persegi, untuk postingan';

  @override
  String get streakShareNote => 'Nominal dan nama Wallet tidak ikut.';

  @override
  String streakShareLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hari beruntun mencatat',
    );
    return '$_temp0';
  }

  @override
  String streakSince(String date) {
    return 'Sejak $date';
  }

  @override
  String streakReachedOn(int days, String date) {
    return '$days hari, tercapai $date';
  }

  @override
  String get streakTitle => 'Streak';

  @override
  String streakUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hari beruntun',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int count) {
    return '$count hari beruntun';
  }

  @override
  String get streakStart => 'Catat satu transaksi untuk memulai.';

  @override
  String get streakRecord => 'Catat hari ini';

  @override
  String get streakFailed => 'Hari beruntun belum bisa dimuat.';

  @override
  String streakBest(int days) {
    return 'Terpanjang: $days hari';
  }

  @override
  String get streakWeek => 'Minggu ini';

  @override
  String streakOfMonth(int done, int days) {
    return '$done dari $days hari';
  }

  @override
  String get streakLogged => 'Tercatat';

  @override
  String get streakToday => 'Hari ini';

  @override
  String get streakMilestones => 'Pencapaian';

  @override
  String streakTo(int days, int goal) {
    return '$days hari menuju $goal';
  }

  @override
  String get streakDayWord => 'hari';

  @override
  String get streakMore => 'Buka penuh';

  @override
  String get streakLess => 'Kecilkan';

  @override
  String get streakLit => 'Apimu menyala!';

  @override
  String get streakLevelUp => 'Apimu naik tingkat!';

  @override
  String get streakStir => 'Kobarkan apinya';

  @override
  String get settingsSound => 'Suara';

  @override
  String streakDayDone(Object day) {
    return '$day, tercatat';
  }

  @override
  String streakDayNone(Object day) {
    return '$day, tidak ada catatan';
  }

  @override
  String get overviewTitle => 'Ringkasan';

  @override
  String get overviewLeft => 'Sisa di Budget';

  @override
  String overviewDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hari lagi',
      zero: 'hari terakhir',
    );
    return '$_temp0';
  }

  @override
  String overviewSpent(Object amount) {
    return '$amount terpakai periode ini';
  }

  @override
  String get overviewTrend => 'Pengeluaran';

  @override
  String overviewChange(String change, String month) {
    return '$change dari $month';
  }

  @override
  String get overviewCategory => 'Kategori terbesar';

  @override
  String get overviewFlow => 'Arus uang';

  @override
  String overviewSaved(Object percent) {
    return '$percent pemasukan tersisa';
  }

  @override
  String get overviewNet => 'selisih bulan ini';

  @override
  String get overviewBillsLeft => 'belum dibayar bulan ini';

  @override
  String get overviewAssets => 'Aset';

  @override
  String get overviewDebts => 'Utang';

  @override
  String get overviewFailed => 'Sebagian angka belum bisa dimuat.';

  @override
  String get overviewStreakDone => 'hari ini sudah tercatat';

  @override
  String get overviewStreakOpen => 'hari ini belum dicatat';

  @override
  String streakCount(int count) {
    return '$count hari';
  }

  @override
  String get homeOverview => 'Buka ringkasan';

  @override
  String get homeRateHint => 'Ketuk untuk melihat kurs';

  @override
  String get setupIncomeHint => 'Budget dihitung dari gajian ke gajian.';

  @override
  String get walletsFind => 'Cari yang lain';

  @override
  String get overviewSpendingNone => 'Belum ada pengeluaran bulan ini.';

  @override
  String get walletFormPick => 'Pilih';

  @override
  String get currencyIdr => 'Rupiah (Rp)';

  @override
  String get currencyUsd => 'Dolar AS (US\$)';

  @override
  String get goalsView => 'Tampilan target';

  @override
  String get goalsViewStack => 'Tumpuk';

  @override
  String get goalsViewWheel => 'Roda';

  @override
  String get goalsViewTicket => 'Tiket';

  @override
  String get goalsPrevious => 'Target sebelumnya';

  @override
  String get goalsNext => 'Target berikutnya';

  @override
  String goalsPosition(int at, int count) {
    return '$at dari $count';
  }

  @override
  String goalParts(int count) {
    return '$count rincian';
  }

  @override
  String get goalPartsTitle => 'Rincian';

  @override
  String get goalPartsEmpty =>
      'Bagi target ini jadi beberapa keperluan, misalnya tiket, penginapan, dan jajan.';

  @override
  String get goalPartsOpen => 'Belum dibagi';

  @override
  String get goalPartsAdd => 'Bagi target ini';

  @override
  String get goalPartsEdit => 'Ubah rincian';

  @override
  String get goalPartsSave => 'Simpan rincian';

  @override
  String goalPartsLeft(String left, String total) {
    return '$left dari $total belum dibagi. Tabungan mengisi dari yang paling atas.';
  }

  @override
  String goalPartsRaise(String total) {
    return 'Jumlah target naik jadi $total.';
  }

  @override
  String get goalPartsIncomplete => 'Setiap rincian butuh nama dan jumlah.';

  @override
  String get goalPartsOver => 'Rincian lebih besar dari jumlah target.';

  @override
  String goalPartSaved(String saved, String amount) {
    return '$saved dari $amount';
  }

  @override
  String get goalPartName => 'Untuk apa';

  @override
  String get goalPartAdd => 'Tambah rincian';

  @override
  String get goalPartRemove => 'Hapus rincian';

  @override
  String get goalPartPaid => 'Sudah dibayar';

  @override
  String goalPartPaidAmount(String amount) {
    return '$amount sudah dibayar';
  }

  @override
  String goalPartReady(String amount) {
    return '$amount terkumpul';
  }

  @override
  String goalPartMark(String name) {
    return 'Tandai $name sudah dibayar';
  }

  @override
  String goalPartUnmark(String name) {
    return '$name belum dibayar';
  }

  @override
  String goalPartPaidSaved(String name) {
    return '$name dibayar';
  }

  @override
  String get goalPartRecord => 'Catat';

  @override
  String get goalShare => 'Bagikan';

  @override
  String get goalShareTitle => 'Bagikan target';

  @override
  String get goalShareAmounts => 'Tampilkan nominal';

  @override
  String get goalShareSend => 'Bagikan gambar';

  @override
  String get targetNewHint => 'Ketik, ucapkan, atau isi sendiri.';

  @override
  String get targetQuickHint =>
      'Liburan Bali: tiket 2 juta, hotel 3 juta, Juni';

  @override
  String get goalsPick => 'Pilih target atau buat yang baru.';

  @override
  String get goalEdit => 'Ubah';

  @override
  String get targetSetAside => 'Sisihkan sekarang (opsional)';

  @override
  String get targetDateSave => 'Pakai tanggal ini';

  @override
  String get walletGroupAdd => 'Tambah';

  @override
  String get walletGroupOpen => 'Rincian';

  @override
  String walletGroupMore(int count) {
    return '+$count lagi';
  }

  @override
  String get transferSwap => 'Tukar';

  @override
  String get transferSwipe => 'Geser untuk transfer';

  @override
  String get transferBalance => 'Saldo';

  @override
  String get transferTotal => 'Total dipindahkan';

  @override
  String get registerKept => 'Datamu tersimpan sampai kamu menghapusnya.';

  @override
  String get registerDevices =>
      'Bisa dibuka di perangkat lain dengan akun yang sama.';

  @override
  String get registerNoBank => 'Tidak terhubung ke rekening bank mana pun.';

  @override
  String get welcomeLanguage => 'Bahasa';

  @override
  String get keepTitle =>
      'Pilih cara menyimpannya. Isianmu ikut, yang mana pun kamu pilih.';

  @override
  String get keepAccount => 'Buat akun';

  @override
  String get keepAnonymous => 'Lanjut tanpa akun';

  @override
  String get keepAnonymousHint =>
      'Datamu tersimpan 30 hari di server Simpul. Kalau nanti kamu masuk atau buat akun, datanya ikut.';

  @override
  String get cardSkinChange => 'Ganti skin kartu';

  @override
  String keepDemoLimit(int accounts, int budgets) {
    return 'Tanpa akun, paling banyak $accounts wallet dan pocket serta $budgets budget. Buat akun atau kurangi dulu.';
  }

  @override
  String get voiceStop => 'Selesai bicara';

  @override
  String get walletAddWhat => 'Tambah apa?';

  @override
  String get walletAddAsset => 'Investasi atau utang';

  @override
  String get cardsCategory => 'Kategori';

  @override
  String get cardsCategoryShopping => 'Belanja';

  @override
  String get cardsCategoryFood => 'Makan & minum';

  @override
  String get cardsCategorySport => 'Olahraga & kesehatan';

  @override
  String get cardsCategoryFun => 'Hiburan';

  @override
  String get cardsCategoryTravel => 'Perjalanan';

  @override
  String get cardsCategoryOther => 'Lainnya';

  @override
  String get memberGrouping => 'Susunan kartu';

  @override
  String get memberOneStack => 'Satu tumpukan';

  @override
  String get memberByCategory => 'Per kategori';

  @override
  String get memberMenuDetail => 'Kartu toko, gym, dan lainnya';

  @override
  String get walletGroupMoney => 'Kas';

  @override
  String walletGroupCards(int count) {
    return '$count kartu';
  }

  @override
  String get walletSort => 'Urutkan kartu';

  @override
  String get walletSortOwn => 'Urutanku';

  @override
  String get walletSortValue => 'Nilai terbesar';

  @override
  String get walletSortName => 'Nama A–Z';

  @override
  String get walletFilterNone => 'Tidak ada kartu jenis ini.';

  @override
  String get kindsAll => 'Semua';

  @override
  String get kindsCash => 'Kas';

  @override
  String get kindsCashDetail => 'Bank, e-wallet, tunai';

  @override
  String get kindsCashOnly => 'Kas saja';

  @override
  String get kindsInvestments => 'Investasi';

  @override
  String get kindsInvestmentsDetail =>
      'Saham, kripto, reksa dana, emas, deposito';

  @override
  String get kindsInvestmentsOnly => 'Investasi saja';

  @override
  String get kindsCustom => 'Pilih sendiri';

  @override
  String get kindsCustomDetail => 'Centang yang ingin dihitung';

  @override
  String get homeTileBudgets => 'Budget';

  @override
  String get homeTileCards => 'Member';

  @override
  String get homeTilesPick => 'Kartu di Home';

  @override
  String homeTilesMove(String name) {
    return 'Pindahkan $name';
  }

  @override
  String homeTilesMost(int count) {
    return 'Pilih paling banyak $count. Tarik untuk mengatur urutannya.';
  }

  @override
  String homeBudgetsUsedOn(String percent, String place) {
    return 'Hanya $place · $percent terpakai';
  }

  @override
  String homeBudgetsUsed(String percent) {
    return '$percent terpakai';
  }

  @override
  String homeBudgetsIn(String place) {
    return 'Budget di $place';
  }

  @override
  String homeBillsNone(int days) {
    return 'Tidak ada $days hari ke depan';
  }

  @override
  String get homeGoalsNone => 'Belum ada target';

  @override
  String homeNoTransactionsThen(int days) {
    return 'Tidak ada transaksi $days hari terakhir.';
  }

  @override
  String get homeTransactionsFailed => 'Transaksi periode ini gagal dimuat.';

  @override
  String get kindsHint => 'Pilih yang dihitung';

  @override
  String kindsWithout(String kinds) {
    return 'Tanpa $kinds';
  }

  @override
  String get walletOfAssets => 'dari total aset';

  @override
  String walletAssetsCount(int count) {
    return '$count aset';
  }

  @override
  String get walletDetails => 'Detail';

  @override
  String get assetSwap => 'Tukar';

  @override
  String get assetSwapSwipe => 'Geser untuk tukar';

  @override
  String get assetSwapTitle => 'Tukar aset';

  @override
  String get assetSwapFrom => 'Dari aset';

  @override
  String get assetSwapTo => 'Ke aset';

  @override
  String get assetSwapHeld => 'Dimiliki';

  @override
  String assetSwapShort(String name, String quantity) {
    return '$name hanya ada $quantity.';
  }

  @override
  String get assetSwapNeedTwo =>
      'Belum ada aset yang bisa ditukar atau dijual. Yang bisa: saham, kripto, reksa dana, dan emas.';

  @override
  String get assetSwapNote =>
      'Yang masuk dihitung dibeli di harga sekarang. Tidak memindahkan uang di Wallet.';

  @override
  String assetSwapGone(String name) {
    return '$name habis dan diarsipkan.';
  }

  @override
  String get assetSwapValue => 'Nilai';

  @override
  String assetSwapSaved(String from, String to) {
    return '$from ditukar ke $to';
  }

  @override
  String get assetSwapUseMarket => 'Pakai harga sekarang';

  @override
  String get assetSwapNoRate =>
      'Isi jumlah yang diterima: kurs belum tersedia.';

  @override
  String get assetQuantity => 'Jumlah';

  @override
  String get assetPrice => 'Harga sekarang';

  @override
  String get assetAverage => 'Harga beli rata-rata';

  @override
  String get assetCost => 'Modal';

  @override
  String get assetGain => 'Untung/rugi';

  @override
  String get assetInterest => 'Bunga per tahun';

  @override
  String get assetMaturity => 'Jatuh tempo';

  @override
  String assetShare(String group) {
    return 'Porsi di $group';
  }

  @override
  String get assetEdit => 'Ubah aset';

  @override
  String get assetNote => 'Catatan';

  @override
  String get walletMenu => 'Kelola';

  @override
  String get walletInBudgets => 'Di Budget';

  @override
  String get walletRecent => 'Transaksi terakhir';

  @override
  String get homePeriodPick => 'Atur periode';

  @override
  String get periodCurrent => 'Periode ini';

  @override
  String get periodWeek => '7 hari terakhir';

  @override
  String get periodMonth => 'Bulan ini';

  @override
  String get periodLastMonth => 'Bulan lalu';

  @override
  String get periodApply => 'Terapkan';

  @override
  String get periodPickEnd => 'Pilih tanggal akhir';

  @override
  String get periodFailed => 'Angka periode ini gagal dimuat.';

  @override
  String get homeBudgetsNoneHere => 'Belum ada Budget di kartu ini.';

  @override
  String homeBillsCount(int count) {
    return '$count tagihan';
  }

  @override
  String get homeBillsTitle => 'Tagihan';

  @override
  String get allCards => 'Semua kartu';

  @override
  String get budgetFill => 'Isi sekarang';

  @override
  String get assetSell => 'Jual';

  @override
  String get assetSellTitle => 'Jual aset';

  @override
  String get assetSellTo => 'Masuk ke';

  @override
  String get assetSellSwipe => 'Geser untuk jual';

  @override
  String get assetSellNote =>
      'Isi sesuai uang yang benar-benar kamu terima. Masuk ke Dana Bebas, tidak dihitung pemasukan, dan tidak bisa dibatalkan.';

  @override
  String assetSellSaved(String amount, String name, String wallet) {
    return '$amount dari $name masuk ke $wallet';
  }

  @override
  String activitySale(String what) {
    return 'Jual $what';
  }

  @override
  String get activitySaleBare => 'Jual aset';

  @override
  String get journalTypeSale => 'Penjualan aset';

  @override
  String get crashText => 'Ada yang salah di layar ini. Datamu aman.';

  @override
  String get crashReload => 'Muat ulang';

  @override
  String get setupChooseTitle => 'Mau siapkan apa';

  @override
  String get setupChooseTitleRest => 'dari awal?';

  @override
  String get setupChooseHint =>
      'Yang tidak dipilih bisa ditambah kapan saja di aplikasi.';

  @override
  String get setupPickWallets => 'Wallet';

  @override
  String get setupPickWalletsHint =>
      'Rekening, e-wallet, tunai. Selalu disiapkan.';

  @override
  String get setupPickBudgets => 'Budget';

  @override
  String get setupPickBudgetsHint => 'Gajian dan jatah belanja.';

  @override
  String get setupPickGoalsHint => 'Hal yang ingin kamu tabung.';

  @override
  String get setupPickBills => 'Tagihan';

  @override
  String get setupPickBillsHint => 'Yang dibayar tiap bulan.';

  @override
  String get setupPickAssets => 'Aset';

  @override
  String get setupPickAssetsHint => 'Emas, saham, deposito.';

  @override
  String get setupPickCardsHint => 'Kode yang ditunjukkan di kasir.';

  @override
  String get setupSkip => 'Lewati';

  @override
  String get setupItemName => 'Nama';

  @override
  String setupItemRemove(String name) {
    return 'Hapus $name';
  }

  @override
  String get setupGoalsTitle => 'Mau menabung untuk apa?';

  @override
  String get setupGoalsHint =>
      'Isi nama, jumlah, dan tanggalnya. Uangnya bisa nanti.';

  @override
  String get setupGoalsAdd => 'Tambah target';

  @override
  String get setupGoalTarget => 'Jumlah yang dituju';

  @override
  String get setupGoalEmergency => 'Dana darurat';

  @override
  String get setupGoalHoliday => 'Liburan';

  @override
  String get setupGoalGadget => 'Gadget';

  @override
  String get setupBillsTitle => 'Apa yang kamu bayar tiap bulan?';

  @override
  String get setupBillsHint => 'Simpul menampilkannya sebelum jatuh tempo.';

  @override
  String get setupBillsAdd => 'Tambah tagihan';

  @override
  String get setupBillPower => 'Listrik';

  @override
  String get setupBillRent => 'Kos';

  @override
  String get setupBillPhone => 'Pulsa';

  @override
  String get setupAssetsTitle => 'Punya aset di luar Wallet?';

  @override
  String get setupAssetsHint => 'Nilainya ikut dihitung di kekayaan bersih.';

  @override
  String get setupAssetsAdd => 'Tambah aset';

  @override
  String get setupCardsTitle => 'Kartu member apa yang kamu bawa?';

  @override
  String get setupCardsHint => 'Isi nomornya, lalu tunjukkan kodenya dari HP.';

  @override
  String get setupCardsAdd => 'Tambah kartu member';

  @override
  String doneExtras(int count, String what) {
    return '$count $what';
  }

  @override
  String doneUnsaved(int count) {
    return '$count isian belum tersimpan. Wallet dan Budget kamu sudah aman.';
  }

  @override
  String get keepHeadline => 'Semua uangmu, jadi satu *simpul.*';

  @override
  String setupBillDay(int day) {
    return 'Tiap tanggal $day';
  }

  @override
  String homePeriod(String start, String end) {
    return 'Periode $start – $end';
  }

  @override
  String get homeMoreTransactions => 'Transaksi lebih lama ada di Aktivitas';

  @override
  String get googleMissing =>
      'Masuk dengan Google belum disiapkan di versi ini. Pakai email dulu.';

  @override
  String get accountSpacesFull =>
      'Akun itu sudah punya 5 Space, jadi data di sini tidak muat. Datamu di sini tetap ada.';

  @override
  String get settingsConnect => 'Simpan ke akun';

  @override
  String get settingsConnectHint => 'Datamu di sini ikut ke akunmu.';

  @override
  String get settingsTheme => 'Tampilan';

  @override
  String get themeSystem => 'Ikuti HP';

  @override
  String get themeLight => 'Terang';

  @override
  String get themeDark => 'Gelap';

  @override
  String get moneyKeysDone => 'Selesai';

  @override
  String get setupQuickAdd => 'Tambah cepat';

  @override
  String get setupBillDayPick => 'Jatuh tempo setiap tanggal';

  @override
  String get budgetsEdit => 'Ubah budget';

  @override
  String get setupCardGym => 'Gym';

  @override
  String get sheetPull => 'Tarik untuk layar penuh';

  @override
  String get keyDecimal => 'Koma';

  @override
  String get categoryInternet => 'Internet & pulsa';

  @override
  String get categoryTravel => 'Perjalanan';

  @override
  String get categoryTechnology => 'Teknologi';

  @override
  String get categoryPersonalCare => 'Perawatan diri';

  @override
  String get categoryKids => 'Anak';

  @override
  String get categorySocialLife => 'Sosial';

  @override
  String get categoryPets => 'Hewan peliharaan';

  @override
  String get categoryInstallments => 'Cicilan';

  @override
  String categoryPart(String part) {
    String _temp0 = intl.Intl.selectLogic(part, {
      'food_drinks_eating_out': 'Makan di luar',
      'food_drinks_coffee_snacks': 'Kopi & jajan',
      'food_drinks_delivery': 'Pesan antar',
      'groceries_monthly': 'Belanja bulanan',
      'groceries_fresh': 'Sayur & lauk',
      'groceries_household': 'Keperluan rumah',
      'transport_fuel': 'Bensin',
      'transport_ride_hailing': 'Ojek & taksi',
      'transport_public': 'Angkutan umum',
      'transport_parking_toll': 'Parkir & tol',
      'transport_service': 'Servis kendaraan',
      'shopping_clothes': 'Pakaian',
      'shopping_home_goods': 'Perabot',
      'shopping_hobby': 'Hobi',
      'bills_utilities_electricity': 'Listrik',
      'bills_utilities_water': 'Air',
      'bills_utilities_gas': 'Gas',
      'housing_rent': 'Sewa & kos',
      'housing_repairs': 'Perbaikan rumah',
      'housing_helper': 'Asisten rumah',
      'health_doctor': 'Dokter',
      'health_medicine': 'Obat & vitamin',
      'health_fitness': 'Olahraga',
      'health_insurance': 'Asuransi',
      'entertainment_movies': 'Bioskop',
      'entertainment_games': 'Gim',
      'entertainment_events': 'Konser & acara',
      'entertainment_books': 'Buku',
      'education_tuition': 'Uang sekolah',
      'education_courses': 'Kursus',
      'education_supplies': 'Alat tulis',
      'subscriptions_video': 'Video',
      'subscriptions_music': 'Musik',
      'subscriptions_software': 'Aplikasi',
      'subscriptions_cloud': 'Penyimpanan cloud',
      'family_gifts_parents': 'Orang tua',
      'family_gifts_gifts': 'Kado',
      'family_gifts_donations': 'Donasi & zakat',
      'fees_admin_bank_fees': 'Biaya bank',
      'fees_admin_taxes': 'Pajak',
      'fees_admin_fines': 'Denda',
      'internet_home': 'Wifi rumah',
      'internet_mobile': 'Pulsa & kuota',
      'travel_tickets': 'Tiket',
      'travel_hotels': 'Penginapan',
      'travel_activities': 'Wisata',
      'technology_gadgets': 'Gadget',
      'technology_accessories': 'Aksesori',
      'personal_care_haircut': 'Potong rambut',
      'personal_care_skincare': 'Skincare',
      'personal_care_laundry': 'Laundry',
      'kids_school': 'Sekolah anak',
      'kids_toys': 'Mainan',
      'kids_baby': 'Kebutuhan bayi',
      'social_life_hangouts': 'Nongkrong',
      'social_life_celebrations': 'Perayaan',
      'pets_food': 'Makanan hewan',
      'pets_vet': 'Dokter hewan',
      'installments_paylater': 'Paylater',
      'installments_vehicle': 'Cicilan kendaraan',
      'installments_mortgage': 'KPR',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get categoryNarrow => 'Lebih rinci';

  @override
  String get budgetIconsMore => 'Ikon lain';

  @override
  String get budgetIconsLess => 'Lebih sedikit';

  @override
  String get pocketRest => 'Sisa saldo, terhitung sendiri';

  @override
  String get wealthFollow => 'Ikuti harga pasar';

  @override
  String wealthFollowNote(String price, String source) {
    return '$price · $source';
  }

  @override
  String get wealthFollowGold =>
      'Harga emas dunia per gram. Harga jual toko bisa berbeda.';

  @override
  String get wealthFollowLoading => 'Mengambil harga…';

  @override
  String get wealthFollowNone => 'Harga belum bisa diambil. Isi sendiri dulu.';

  @override
  String get wealthGain => 'Untung atau rugi';

  @override
  String get billsFound => 'Sepertinya rutin';

  @override
  String billsFoundWave(String name) {
    return 'Bukan tagihan: $name';
  }

  @override
  String get keyClear => 'Hapus semua';

  @override
  String get keyEquals => 'Hitung';

  @override
  String get wealthDetectedHint => 'Dikenali dari namanya. Ketuk untuk ganti.';

  @override
  String get wealthPopular => 'Ketik namanya, atau pilih';

  @override
  String get wealthNoteAdd => 'Catatan';

  @override
  String billsDetected(String what) {
    return 'Dikenali: $what';
  }

  @override
  String get targetQuickAdd => 'Isi dari satu kalimat';

  @override
  String get targetNameHint => 'Nama target';

  @override
  String billsFirstOn(String date) {
    return 'Tagihan pertama $date';
  }

  @override
  String billsNextOn(String date) {
    return 'Berikutnya $date';
  }

  @override
  String get billsNoteHint => 'Nomor pelanggan, paket, atau catatan lain';

  @override
  String billsFoundLine(String name, String amount) {
    return '$name · $amount';
  }

  @override
  String get billsFoundAdd => 'Jadikan tagihan';

  @override
  String get billsFoundNot => 'Bukan tagihan';

  @override
  String billsChangedUp(String name) {
    return '$name naik';
  }

  @override
  String billsChangedDown(String name) {
    return '$name turun';
  }

  @override
  String billsChangedBody(String paid, String date, String bill) {
    return 'Dibayar $paid pada $date. Di tagihan tertulis $bill.';
  }

  @override
  String billsChangedUpdate(String amount) {
    return 'Ubah jadi $amount';
  }

  @override
  String get billsChangedIgnore => 'Abaikan';

  @override
  String billsPaidShare(int percent) {
    return '$percent% lunas';
  }

  @override
  String get billsCalendarShow => 'Kalender';

  @override
  String spaceRemoveTitle(String name) {
    return 'Hapus Space $name?';
  }

  @override
  String get spaceRemoveBody =>
      'Semua wallet, transaksi, budget, dan aset di Space ini dihapus selamanya dan tidak bisa dikembalikan. Space lain tetap ada.';

  @override
  String get spaceRemoveFailed =>
      'Space belum terhapus. Periksa koneksimu, lalu coba lagi.';

  @override
  String get spaceMainNote =>
      'Space utama ikut akunmu, jadi terhapus hanya bersama akunnya.';

  @override
  String get introGrowthTitle => 'Lihat uangmu *tumbuh.*';

  @override
  String get introGrowthBody => 'Target, aset, dan tagihan terpantau.';

  @override
  String get introQuickLine => 'kopi 25rb pakai gopay';

  @override
  String get welcomeLoginEmail => 'Masuk dengan email';

  @override
  String get welcomeSampleNote => 'Ini data contoh';
}
