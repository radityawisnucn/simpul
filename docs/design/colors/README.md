# Amethyst: warna utama Simpul

Status: usulan visual, dicatat di ADR-0019 (Proposed). Menggantikan palet D-60 (indigo `#3020F2` dengan kuning `#FAFF01`) di mockup. Kuning dihapus.

Sumber: FigCraft, halaman `10 Warna`, koleksi variabel `Palet` dan `Warna`. File di folder ini diekspor dari sana. Komponen, text style, pratinjau Light/Dark, dan diagram alur ada di halaman `11 Design system`.

| File | Isi |
| --- | --- |
| `amethyst_colors.dart` | Konstanta `Color` untuk Flutter: kelas `Palet` dan satu kelas per mode `Warna` |
| `amethyst.css` | Custom properties; mode Dark di `[data-warna="Dark"]` |
| `amethyst.tokens.json` | Format DTCG, nilai kedua mode di `$extensions` |

## Nama

**Amethyst** adalah `#4A20D8`, titik 500. **Batu** adalah netral. **Tinta** `#0A0B12` adalah teks terang.

| Keluarga | Cara dibuat dari `#4A20D8` | Langkah |
| --- | --- | --- |
| Tints | ditambah putih | 400 (20%), 300 (40%), 200 (60%), 100 (80%), 50 (92%) |
| Shades | ditambah hitam | 600 (15%), 700 (30%), 800 (50%), 900 (70%), 950 (85%) |
| Tones | ditambah abu `#808080` | `amethyst-tone/25`, `50`, `75` |

Tones belum dipakai di screen mana pun.

## Token semantik

Kode memakai token di kolom pertama, bukan hex. Nilainya berganti menurut mode.

| Token | Terang | Gelap | Dipakai untuk |
| --- | --- | --- | --- |
| `bg` | batu/50 | batu/950 | latar layar |
| `surface` | putih | batu/900 | kartu dan sheet |
| `surfaceAlt` | batu/100 | batu/800 | isian, segmen, tombol sekunder |
| `line` | batu/200 | batu/750 | pemisah |
| `text` | tinta | batu/50 | teks utama |
| `textSub` | batu/500 | batu/400 | teks pendukung |
| `primary` | amethyst/500 | amethyst/400 | tombol utama, tautan, tab |
| `onPrimary` | putih | putih | teks di atas `primary` |
| `primaryContainer` | amethyst/50 | amethyst/900 | latar pilihan |
| `onPrimaryContainer` | amethyst/700 | amethyst/200 | teks di atas container |
| `chip` | batu/100 | batu/800 | latar chip, netral sejak ADR-0046 |
| `onChip` | tinta | batu/50 | teks chip |
| `heroFrom` | amethyst/500 | amethyst/700 | hero solid dengan motif cincin (`heroTo` tidak dipakai lagi) |
| `tile/*` | warna data | tint 50% | huruf monogram dan ikon kategori |
| `chart2` | amethyst/300 | amethyst/200 | seri kedua di grafik |
| `navBar` | tinta | batu/800 | pil navigasi |
| `navActive` | amethyst/500 | amethyst/400 | lingkaran tab aktif di pil navigasi |
| `onNavActive` | putih | putih | ikon tab aktif |
| `navIcon` | putih | batu/50 | ikon tab tidak aktif |
| `navActive` dipakai juga untuk ikon + di tengah pil | | | `fab` dan `onFab` tidak dipakai lagi |
| `danger` | `#C2362F` | `#FF8A80` | hanya aksi hapus |

Daftar lengkap ada di file ekspor.

## Aturan pakai

- Mode gelap memakai tint, bukan warna yang sama: `amethyst/500` di atas `#060607` hanya 2,4:1, `amethyst/400` 3,7:1 (dan putih di atasnya 5,5:1).
- Latar dan kartu netral di kedua mode. Ungu hanya untuk aksi, hero, dan pilihan.
- Peringatan memakai chip `chip` dengan teks `onChip`. Tidak ada warna peringatan lain.
- Pasangan teks dan latar utama sudah dihitung dan lolos WCAG AA.

## Sebelum dikoding

Perubahan palet menggantikan D-60 di `docs/design/DESIGN.md` dan `tokens.json` (branch `tkt-00-design-system`), yang masih berisi warna lama. Butuh ADR dan entri keputusan baru.
