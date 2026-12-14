# Skin wallet per bank

Status: usulan visual (ADR-0020, bagian skin). Sumber gambar: FigCraft halaman `13 Skin bank`, component set `Skin wallet` dan `Skin mini`.

Aturan: tidak ada logo resmi bank (CLAUDE.md). Logo bank adalah merek terdaftar; memakainya di aplikasi pihak ketiga butuh izin pemiliknya (misalnya halaman brand assets BCA, pedoman GoPay dan ShopeePay). Skin hanya memakai warna merek, motif abstrak orisinal Simpul, nama institusi dalam huruf Simpul, dan monogram huruf. Warna saja jarang dilindungi, tetapi warna yang digabung dengan ciri khas visual (pita emas Mandiri, bentuk logo BRI atau Permata) bisa terkesan berafiliasi; karena itu motifnya tidak meniru.

Keyakinan: tinggi = pedoman merek resmi; sedang = katalog logo pihak ketiga; perkiraan = belum terverifikasi, cek ke situs atau aplikasi bank sebelum dirilis. Warna teks dipilih agar kontras minimal 4,5:1 di kedua ujung gradasi (skin bertulisan gelap memakai gradasi yang menerang).

| Institusi | Utama | Aksen | Motif | Teks | Keyakinan | Sumber |
| --- | --- | --- | --- | --- | --- | --- |
| BCA | `#0060AF` | `#4FA3E0` | rings | putih | sedang | logotyp.us |
| Mandiri | `#003D79` | `#FFB700` | waves | putih | tinggi | bankmandiri.co.id/brandguideline |
| BRI | `#00529C` | `#5FA8E8` | arcs | putih | sedang (warna lama) | logotyp.us (warna sebelum logo baru 16 Des 2025) |
| BNI | `#005E6A` | `#F15A23` | split | putih | sedang | logotyp.us |
| BSI | `#00A39D` | `#F2B705` | dots | tinta | perkiraan | deskripsi warna saja (UII journal) |
| CIMB Niaga | `#9A141B` | `#EE494F` | stripes | putih | sedang | whatthelogo |
| Permata | `#0A5BD7` | `#7FB2FF` | petals | putih | perkiraan | deskripsi 'active blue' saja |
| Danamon | `#EF9826` | `#FFD930` | waves | tinta | sedang | whatthelogo |
| OCBC | `#EE2722` | `#FF8A80` | rings | tinta | sedang | logotyp.us |
| Jago | `#FFC800` | `#FF8A00` | arcs | tinta | perkiraan | pengumuman 'Say Yellow' Jun 2026, tanpa hex |
| SeaBank | `#FF6A13` | `#FFB27D` | dots | tinta | perkiraan | tidak ditemukan |
| blu | `#00AEEF` | `#7FDBFF` | split | tinta | perkiraan | tidak ditemukan |
| Jenius | `#00A1E4` | `#66D4FF` | stripes | tinta | perkiraan | tidak ditemukan |
| GoPay | `#00AED6` | `#0A0B12` | rings | tinta | tinggi | GoPay Logo Guidelines V1 |
| OVO | `#3F298D` | `#B1A5E3` | petals | putih | sedang | whatthelogo |
| DANA | `#118EEA` | `#7CC4FF` | arcs | tinta | perkiraan | angka beredar tanpa sumber |
| ShopeePay | `#EE4D2D` | `#FFB199` | dots | tinta | perkiraan | pedoman merek menyebut warna tanpa hex |
| LinkAja | `#E21A1A` | `#FF7B7B` | split | putih | sedang | whatthelogo |
| Tunai | `#475569` | `#A3AAB4` | stripes | putih | Simpul | warna Simpul (batu-biru) |

Perubahan merek yang perlu diikuti: BRI memakai logo baru sejak 16 Des 2025 (hex baru belum dipublikasikan), Jago beralih ke kuning sejak 11 Jun 2026, Permata memakai logo lotus sejak Sep 2024, Danamon mengusulkan identitas "Bank MUFG Danamon" (Okt 2026). Allo Bank dan Bank Neo Commerce belum punya skin karena warnanya tidak ditemukan.

Riset dilakukan 2026-12-10 tanpa mengunduh logo atau gambar kartu.

## Gambar kartu asli di mockup (2026-12-10)

Atas persetujuan pemilik, mockup FigCraft memakai gambar kartu asli untuk BCA (Paspor debit GPN), Mandiri (Visa Gold debit), BNI (debit GPN), BRI (BritAma debit, logo lama) dan Jago (Visa debit) di layar setup O03b sampai O03d dan di halaman `13 Skin bank`. File ada di `docs/design/figcraft/card-art/`, yang di-gitignore: tidak di-commit dan tidak dipakai di aplikasi.

- Sumber: halaman produk resmi tiap bank. BNI dan BRI menolak unduhan langsung, jadi diambil dengan screenshot browser (resolusi asli hanya sekitar 470 sampai 490 px). Gambar Jago dipotong dari mockup ponsel di situs Jago (258×146).
- SeaBank, blu, BSI dan e-wallet tidak punya gambar kartu datar di situs resminya; mereka tetap memakai skin.
- Tidak ada bank yang memberi lisensi untuk gambar ini. Per ADR-0021 (2026-12-11) pemilik menerima risikonya dan gambar kartu boleh dipakai di aplikasi; skin tanpa logo menjadi cadangan.
