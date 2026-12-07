# Comparison: Monveo vs Worthful vs Simpul (machine copy, 2026-12-08)

Read this instead of re-reading reference notes. Owner answers live in `simpul-comparison.xlsx`,
sheet `Pertanyaan` columns J (A/B/C) and K (note); other sheets column `KEPUTUSAN KAMU`.
Nothing here is a decision: change behaviour only via ADR + `docs/spec` update.

## Context
- Sumber: docs/design/references/{monveo,worthful}/notes.md (diambil 2026-12-08), docs/spec 01/02/05/12/16, branch tkt-00-design-system (DESIGN.md, D-55..D-61).
- 'Tidak terlihat / tidak diuji' berarti tidak teramati saat capture, bukan pasti tidak ada.
- Simpul = isi spec. Di kode baru fondasi dan auth (TKT-01..05); fitur uang belum dibangun.
- Jam per opsi adalah perkiraan kasar Claude terhadap rencana sekarang (negatif = menghemat). Bukan angka dari spec.
- Rencana spec 16.2: sekitar 646 jam, tersedia sekitar 600 jam. Tambahan fitur harus dibayar dengan cut list.
- Drift: `main` CLAUDE.md/HANDOFF say design PAUSED (D-51); branch `tkt-00-design-system` resumed it (ADR-0014, D-55..D-61, tokens.json, gallery). Main has ADR-0015/0016 and HANDOFF is stale on TKT-04/05 merge state. Reconcile before merging.
- Monveo screenshots show real owner data: never copy amounts, names or numbers into tracked files.
- `design/references/wondr-bni` and `Pasted *.png` (mood board) are not part of this comparison.
- Detail sources: notes.md section 5/6 (logic, motion); screens/ numbered per notes section 2.

## Features (Y=Ya, P=Sebagian, N=Tidak)
area | feature | M | W | S | simpul spec | suggestion | prio
Akun | Login email/Google/tanpa akun | Y | Y | Y | Email, Google, demo 24 jam (kode sudah ada) | Pertahankan | -
Akun | Demo dengan data contoh | N | Y | P | Demo KOSONG, harus lewati onboarding (FR-AUTH-09) | Isi demo dengan data contoh, langsung ke Home (Q4) | Tinggi
Rekening | Rekening bank, e-wallet, tunai | Y | Y | Y | BANK/EWALLET/CASH, grup per institusi, sub-pocket jadi rekening | Pertahankan, grup institusi jadi pembeda | -
Rekening | Kustomisasi kartu | Y | Y | P | Warna + monogram (tanpa logo bank) | Cukup 8 warna kurasi | Rendah
Rekening | Koreksi saldo | Y | P | Y | Adjust balance, jurnal ADJUSTMENT (FR-ACC-06) | Tambah preview selisih + 1 kalimat efek | Rendah
Budget | Amplop (alokasi uang nyata per rekening) | N | N | Y | Amplop x Rekening (sel), Dana Bebas, jurnal ganda | Pembeda utama. Jadikan pusat UI | -
Budget | Periode mengikuti gajian | P | N | Y | Harian, mingguan, 2 mingguan, bulanan | Pertahankan | -
Budget | Aman belanja per hari + penanda laju | N | Y | P | Proyeksi sisa sampai gajian (BR-31), bar limit | Tambah 'aman per hari' dan tick waktu (Q8) | Tinggi
Budget | Rollover / salin bulan lalu | N | Y | Y | Saldo sel terbawa; Repeat last, Fill shortfalls | Pertahankan | -
Budget | Target tabungan | Y | Y | Y | Amplop SAVINGS: target, tanggal, kontribusi per periode | Cukup, tidak perlu menu Goal terpisah | -
Transaksi | Input manual | Y | Y | Y | Numpad custom, akun, amplop, kategori, tanggal, catatan | Tiru chip + sembunyikan field jarang (Q6) | Tinggi
Transaksi | Hitung di keypad (+ - x /) | Y | Y | N | Belum disebut di spec | Tambah, murah dan sering dipakai (Q7) | Sedang
Transaksi | Input teks cepat ('kopi 25k gopay') | P | Y | N | Tidak (AI non-goal; field source disiapkan) | Parser aturan sederhana tanpa AI, v1.1 (Q9) | Sedang
Transaksi | Suara, scan struk, otomatisasi notifikasi | Y | Y | N | Tidak | Tunda. Mahal, PWA terbatas | Rendah
Transaksi | Import mutasi (CSV/PDF) | Y | P | N | Tidak | Tunda v1.1 | Rendah
Transaksi | Export data | Y | Y | N | Tidak ada requirement | Tambah export CSV, murah (Q12) | Sedang
Transaksi | Split transaksi | N | Y | N | Tidak di UI (model posting sebenarnya mampu) | Kandidat v1.1 | Rendah
Transaksi | Edit dan batalkan | P | Y | Y | Amend + reversal, undo 5 detik (D-57, branch desain) | Tambah warning buang perubahan form | Sedang
Transaksi | Riwayat, filter, cari | Y | Y | P | Activity di dalam menu Lainnya | Naikkan jadi tab (Q1) | Tinggi
Transfer | Antar rekening dan kurs | Y | Y | Y | Antar amplop/rekening, FX + review sheet | Tambah tombol swap, saldo live, biaya admin (Q10) | Sedang
Tagihan | Tagihan berulang | Y | Y | Y | Recurring EXPENSE/INCOME, settle 1 ketuk | Pertahankan; pemasukan berulang jadi pembeda | -
Tagihan | Deteksi pola dan perubahan harga | N | Y | N | Tidak | Saat settle beda nominal, tawarkan update | Rendah
Utang | Kartu kredit / PayLater | P | Y | N | Non-goal v1.0; utang hanya angka di Wealth | Keputusan besar: sangat umum di Indonesia (Q11) | Tinggi
Utang | Piutang / pinjaman teman | Y | Y | N | Tidak | Pertimbangkan (Q13) | Sedang
Aset | Net worth | Y | Y | Y | Cash + aset - utang, IDR/USD, donut, PnL | Tambah delta vs periode lalu | Rendah
Aset | Harga aset otomatis | Y | Y | P | Manual; hanya kurs USD/IDR otomatis | Tetap manual di v1.0 | -
Insight | Ringkasan / dashboard | Y | Y | Y | Cashflow, per amplop/kategori, kalender, rasio 50/30/20 | Cukup; skor kesehatan jangan | Rendah
Habit | Streak / gamifikasi | Y | Y | Y | Streak NEEDS dan SAVINGS (cut list #5) | Checklist setup lebih berguna daripada koin (Q5) | Sedang
Privasi | Sembunyikan nominal | Y | Y | P | Hanya baris net worth (D-56, branch desain) | Toggle global, murah | Sedang
Privasi | Kunci aplikasi | Y | Y | Y | PIN + biometrik Android (cut list #2) | Pertahankan | -
Lain | Kartu member (QR/barcode) offline | N | N | Y | Ya, offline | Pembeda. Beri jalan pintas dari Home | Sedang
Lain | Multi space / berbagi pasangan | Y | Y | N | Tidak | Jangan di v1.0 | Rendah
Lain | Offline input | Y | Y | N | Offline hanya baca; tulis dimatikan | Risiko pemakaian di kasir (Q14) | Sedang
Lain | Notifikasi | Y | Y | P | H-1 tagihan, Android saja | Pakai aturan jam tenang Worthful | Rendah
Lain | Harga | - | - | - | Gratis | Gratis tanpa limit jadi nilai jual | -

## UI
aspect | monveo | worthful | simpul | suggestion
Navigasi | Pil mengambang 4 tab (Home, History, Wallet, Net worth) + tombol + | 3 tombol bulat; sub-halaman tersembunyi di dropdown judul (susah ditemukan) | Home, Amplop, Kekayaan, Lainnya + tombol Add; pil gelap di branch desain (D-61) | Home, Amplop, Aktivitas, Kekayaan + Add. 'Lainnya' pindah ke avatar (Q1)
Angka utama Home | Pengeluaran vs pemasukan periode | Left to spend + hari tersisa | Spec: kartu net worth. Branch desain: Dana Bebas (D-56) | Dana Bebas + 'aman per hari' (Q2)
Isi Home | Ringkasan, 8 quick action, donut kategori, grafik, kalender (padat) | Home = stack kartu; Overview mosaik terpisah | 7 blok: net worth, Dana Bebas, proyeksi, amplop, rekening, tagihan, streak | Maks 4 blok: Dana Bebas, Amplop, tagihan 7 hari, transaksi terakhir (Q3)
Tema | Terang abu-putih dua lapis (ada gelap) | Gelap hampir hitam (ada terang), 8 aksen | Dirancang terang+gelap; palet tinta/indigo/kuning/lavender (D-60, belum di main) | Pastikan satu arah resmi (Q15)
Kartu/permukaan | Section card abu + kartu putih di dalamnya | Satu level; satu bentuk kartu ringkasan di semua halaman | Grouped inset list (iOS) | Satu bentuk kartu ringkasan (label, angka, status, 2-5 baris)
Rekening | Stack kartu bank, tap membesar | Stack kartu art bank, tap buka detail | List grup institusi + monogram | List monogram (lebih terbaca, aman merek)
Form | Bottom sheet, 1 tombol bawah, abu sampai valid | Sheet X / judul / centang; angka besar dulu; chip putus-putus | Layar Add dengan numpad; alasan inline saat tombol mati | Sheet: angka besar, chip, tombol Simpan bawah, alasan inline
Picker | Radio list penuh + '+ Add' | Menu anchored, grid tanggal 1-31 | Sheet akun/amplop dengan saldo | Pertahankan (saldo terlihat = keunggulan)
Warna uang | Merah keluar, hijau masuk, biru transfer | Merah, hijau, amber, biru | Merah hanya overspent; hijau ditahan (D-60) | Pertahankan hemat warna, selalu ada tanda +/-
Angka | Penuh di list, singkat di header/grafik (format campur) | Penuh di list, singkat di tile; simbol mati default | Rp1.240.000, tidak pernah dipotong | Singkat hanya di sumbu grafik
Empty state | Ikon, judul, 1 kalimat, 1 tombol | Checklist 'Get started 2 of 5' | Ilustrasi, 1 kalimat, 1 aksi | Home kosong pakai checklist (Q5)
Motion | Sheet 0,3 dtk, pull to refresh | Spring 0,4-0,5 dtk, parent mengecil, toast | 120/220/320 ms, hanya menjelaskan perubahan | Pertahankan, jangan spring berlebihan
Aksesibilitas | Angka mengecil sampai tak terbaca di detail aset | Teks kecil di tile padat | WCAG AA, teks 200%, uang dibaca sebagai kata | Keunggulan, jaga lewat golden test

## Flows
flow | monveo | worthful | simpul | suggestion
Onboarding | Welcome, nama space + mata uang, kedalaman tracking, kategori (4 langkah) | Tanpa wizard; tur 3 aksi nyata: tambah wallet, catat belanja, tambah tagihan | 7 langkah + review: locale, gajian, institusi, rekening, aset, amplop+alokasi, tagihan | 3 langkah: gajian, rekening+saldo, amplop preset. Sisanya checklist (Q16)
Masuk pertama | Bisa tanpa akun | Demo data bisa dinyalakan kapan saja | Register / demo / login lalu wajib onboarding | Demo langsung ke Home berisi data (Q4)
Catat pengeluaran | + buka suara dulu; manual 1 ketuk lagi | + menu, lalu form; kategori 5 pintasan | Add, tipe, nominal, rekening, amplop, kategori, tanggal, simpan | Add langsung ke numpad; rekening+amplop default terakhir; 3 ketukan (Q6)
Pemasukan | Biasa, bisa link ke goal | Biasa | Masuk Dana Bebas lalu sheet Bagikan Pemasukan | Keunggulan. Tambah Pita Alokasi sebagai umpan balik
Transfer | From, To, nominal, tanggal | Blok From/To + saldo, swap, admin fee, 'tidak dihitung belanja' | Pilih mode, field, review sheet, hasil | Mode otomatis dari pilihan; kalimat efek (Q10)
Bayar tagihan | Reminder mengisi transaksi | Mark as Paid prefilled; PayLater tanpa konfirmasi (buruk) | Mark as paid, sheet nominal+tanggal, hasil | Pertahankan
Sesudah simpan | Kembali ke halaman | Sheet tutup + toast | Spec: layar Result. Branch desain: SnackBar Batalkan (D-57) | SnackBar Batalkan
Hapus | Merah di menu | Konfirmasi menyebut apa yang ikut hilang | Void = reversal; riwayat tetap | Tiru kalimat dampak di konfirmasi
Koreksi overspent | Tidak ada | Tidak ada | 'Cover' dari Dana Bebas/sel lain | Keunggulan, tampilkan di Home

## Logic
rule | monveo | worthful | simpul | note
Saldo awal | Dihitung sebagai pemasukan (savings rate ~100%, salah) | Tidak diamati | Jurnal OPENING_BALANCE, tidak masuk laporan (BR-35) | Simpul benar, jaga
Total uang | Jumlah saldo wallet | 'Remaining' mencampur sisa limit kredit dengan uang sendiri | Saldo rekening saja; net worth = kas + aset - utang | Jangan tiru Worthful
Budget | Per kategori, % = terpakai/budget | Left = budget - terpakai; per hari = left / sisa hari | Soft limit per amplop; sisa boleh negatif (BR-25) | Per hari bisa dihitung di app tanpa ubah ledger
Transfer | Tidak dihitung belanja; tidak bisa diedit | 'Not counted in Spending' | Tidak masuk laporan; bisa amend | Simpul lebih kuat
Kurs | Satu mata uang per space | Belanja pakai kurs harinya, saldo kurs hari ini | IDR/USD, ECB harian, laporan per tanggal transaksi | Sudah setara
Definisi angka | 4 layar beri 4 jumlah transaksi berbeda | Total net worth selisih 1 dari bagian | Invarian + rekonsiliasi harian | Nilai jual portofolio

## Open questions
id | round | topic | question | A | B | C | rec | why | hA | hB | hC
Q1 | 1 | Navigasi | Tab bawah mau yang mana? | Home, Amplop, Aktivitas, Kekayaan (Lainnya di avatar) | Tetap spec: Home, Amplop, Kekayaan, Lainnya | Home, Aktivitas, Rekening, Kekayaan | A | Riwayat sering dibuka dan kini terkubur; Amplop tetap pusat | 2 | 0 | 4
Q2 | 1 | Home | Angka utama di Home? | Dana Bebas + aman belanja per hari | Dana Bebas saja (D-56) | Net worth (spec lama) | A | Menjawab 'masih bisa belanja berapa' (masalah utama di product brief) | 4 | 0 | 0
Q4 | 1 | Demo | Demo 'tanpa akun' berisi apa? | Data contoh, langsung ke Home, banner demo | Kosong + onboarding (spec) | Pilih saat mulai: contoh atau kosong | A | Pengunjung portofolio menilai dalam hitungan detik (G4) | 12 | 0 | 16
Q11 | 1 | Kartu kredit / PayLater | Masuk cakupan v1.0? | Tidak; tetap angka utang di Wealth | Versi ringan: tagihan jatuh tempo via recurring | Penuh: akun kredit di ledger | B | Penting di Indonesia, tapi akun kredit mengubah invarian saldo >= 0 | 0 | 8 | 60
Q15 | 1 | Desain resmi | Branch tkt-00-design-system (palet D-60) diapakan? | Pakai sebagai dasar, rombak layout sesuai jawaban, lalu merge | Ambil token saja, mockup diulang | Mulai ulang dari referensi Monveo/Worthful | A | Token, komponen, golden test sudah ada; main masih menulis 'dijeda' | 10 | 18 | 35
Q16 | 1 | Onboarding | Panjang onboarding? | 3 langkah + checklist di Home | 7 langkah (spec) | Tur interaktif tanpa wizard | A | 7 langkah berisiko ditinggal; langkah 5 dan 7 sudah ada di cut list | -8 | 0 | 10
Q3 | 2 | Isi Home | Blok apa saja? | 4 blok: Dana Bebas, Amplop, tagihan, transaksi terakhir | 7 blok sesuai spec | Bisa diatur pengguna | A | Satu layar, tanpa scroll panjang | -4 | 0 | 16
Q5 | 2 | Panduan awal | Home kosong tampil apa? | Checklist 'Mulai 2 dari 5' | Empty state biasa | Coach mark | A | Diturunkan dari data, tanpa tabel baru | 6 | 0 | 12
Q6 | 2 | Form catat | Susunan form pengeluaran? | Angka, chip rekening/amplop (default terakhir), sisanya chip '+' | Semua field tampil (spec) | Input teks sebagai pintu utama | A | Pencatatan harian harus cepat; kategori otomatis dari amplop | 4 | 0 | 40
Q7 | 2 | Keypad | Kalkulator di keypad? | Ya (+ - x /, 000) | Hanya angka dan 000 | Hanya angka | A | Murah, dipakai saat patungan | 5 | 1 | 0
Q8 | 2 | Budget pace | Penanda laju belanja? | Tick waktu + label 'Terlalu cepat' | Tick waktu saja | Tidak ada | B | Nada tenang: tunjukkan posisi, jangan menghakimi | 8 | 4 | 0
Q9 | 3 | Input cepat | Input teks 'kopi 25k gopay'? | v1.0, parser aturan | v1.1 | Tidak | B | Jadwal M3-M6 tanpa buffer | 30 | 0 | 0
Q10 | 3 | Transfer | Biaya admin antar bank? | Field biaya admin (jurnal expense terpisah) | Dicatat manual sebagai pengeluaran | Tunda | A | BI-Fast Rp2.500 sering terjadi; perlu cek ledger | 10 | 0 | 0
Q12 | 3 | Export | Export CSV? | Ya di v1.0 | v1.1 | Tidak | A | Kepercayaan: data bisa dibawa keluar | 8 | 0 | 0
Q13 | 3 | Piutang | Catat uang dipinjam teman? | Pakai rekening tracking 'Piutang' | Fitur piutang penuh | Tidak | C | Bisa disusul; hindari model baru sekarang | 4 | 40 | 0
Q14 | 3 | Offline | Catat saat offline? | Antrean offline (kirim saat online) | Tetap hanya baca (spec) | Simpan draft lokal saja | C | Antrean berisiko ke saldo >= 0; draft cukup | 40 | 0 | 8

## Owner answers, round 1 (2026-12-08)
- Q1 A: tabs Home, Amplop, Aktivitas, Kekayaan; Lainnya behind avatar.
- Q2 A: Home hero = Dana Bebas + safe-to-spend per day.
- Q4 C: at onboarding the user picks sample data or start fresh (owner typed "3a"; the note matches Q4 C).
- Q11 C: credit card is a real feature (ledger account), low priority. Needs ADR: breaks balance >= 0, spec 1.5 non-goal, envelope interaction undecided.
- Q15 A: branch tkt-00-design-system is the base; rework layout, then merge.
- Q16 B: keep the 7-step onboarding.
- Rough added hours after round 1: about 92 (plan 646 of about 600 available).
- Q17 (new, round 2): when to build credit card. A v1.1 (rec), B after beta, C before beta. A removes the 60 h from v1.0.

## Owner answers, round 2 (2026-12-08)
- Q3 A: Home has 4 blocks: Dana Bebas, Amplop, bills, recent transactions.
- Q5 B: plain empty state, no checklist.
- Q6 A: add form = amount, account and envelope chips (last used default), other fields behind "+" chips.
- Q7 A: calculator keypad (+ - x /, 000).
- Q8 B: elapsed-time tick on budget bars, no judgement label.
- Q17 A: credit card moves to v1.1 (refines Q11 C).
- Rough added hours after round 2: about 41 (plan about 687 of 600).
- Round 3 pending: Q9, Q10, Q12, Q13, Q14, Q18 (new: cover overrun by A cut list (rec), B move dates, C more hours).

## Owner answers, round 3 (2026-12-08). All 18 answered.
- Q9 A: quick text entry in v1.0, rule-based parser, no AI.
- Q10 B: transfer admin fee recorded manually as an expense.
- Q12 A: CSV export in v1.0.
- Q13 A: receivables use a tracking account named "Piutang" (no model change).
- Q14 C: offline keeps a local draft only; no write queue.
- Q18 A: cover the overrun with the cut list (spec 16.6).
- Rough added hours: 91 (plan about 737 of 600).
- UNRESOLVED before ADR: cut list #10 drops the demo workspace (conflicts with Q4 C); #3 and #7 drop onboarding steps 7 and 5 (conflicts with Q16 B). The whole list is only about 84 h (Claude estimate; spec gives no hours), less than the overrun.
- Next: resolve the above, then ADR + spec updates (05, 12, 16, 02). ADR/D numbering must account for ADR-0014 and D-55..D-61 on tkt-00-design-system.

- Written up 2026-12-08: ADR-0017, D-62..D-66, spec v1.2 on branch `docs-product-flow-v1.1` (uncommitted). BR-46 confirmed by owner.
