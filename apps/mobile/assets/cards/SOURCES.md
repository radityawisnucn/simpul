# Card art sources

Written for ADR-0021 and ADR-0029. The images are built into this folder by `scripts/build-card-art.py` and stay out of git (public repository). The card designs and logos belong to the banks. The file names below are the originals; in this folder `cimbniaga-` becomes `cimb-` and `.png` becomes `.webp`.

## Diambil 2026-12-11

| File | Bank / produk | Halaman sumber | URL gambar atau dokumen | Ukuran asli | Cara ambil |
| --- | --- | --- | --- | --- | --- |
| `permata-debit-plus.png` | PermataBank, Debit Plus (Visa) | https://www.permatabank.com/sites/default/files/2025-12/Guidebook_Debit_Card_08Des25.pdf (hlm. 5) | sama | 588×384 | Screenshot PDF di browser (unduhan langsung ditolak) |
| `cimbniaga-octo-debit.png` | CIMB Niaga, OCTO Debit (merah) | https://www.cimbniaga.co.id/id/personal/kartu-debit/octo-debit-digital | https://www.cimbniaga.co.id/content/dam/cimb/tabungan/octo-debit-card-mobile3.png | 702×1067 (potret) | Unduh; warna lain: `mobile1` abu, `mobile2` hitam, `mobile4` ungu |
| `ocbc-nyala-global-debit.png` | OCBC, Nyala Global Debit | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-debit/ocbc-debit | https://cdn1.ocbc.id/asset/media/Feature/Banner/nyalacards/global-debit-card.png | 4500×2885 | Unduh |
| `danamon-debit-regular.png` | Danamon, Global Currency Card (Regular) | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | https://www.danamon.co.id/Personal/Simpanan/Tabungan/-/media/ALL-CONTENT-PERSONAL-BANKING/PDF-DLL/Libs/v6/e-Flyer-Danamon-Global-Currency-Card | 301×477 (potret) | Gambar tertanam di PDF, mask alfa digabung |
| `bsi-debit-bisnis.png` | BSI, Debit Bisnis (Visa Platinum) | https://www.bankbsi.co.id/produk&layanan/tipe/kartu | https://www.bankbsi.co.id/storage/file_manager/49Z37uD4NVrboANPt92qfcaKS7NIqYVAPTK1H5bm.pdf | 155×245 (potret) | Dipotong dari gambar tertanam di PDF |
| `jenius-ecard.png` | Jenius (SMBC Indonesia), e-Card | https://www.jenius.com/en/cards | https://assets.jenius.com/assets/2018/10/15090435/img_card-e.png | 2910×1896 | Unduh |
| `jenius-xcard.png` | Jenius, x-Card (hijau) | sama | https://assets.jenius.com/assets/2018/10/15090507/x-card-ijo.png | 980×625 | Unduh |
| `jenius-mcard.png` | Jenius, m-Card | sama | https://assets.jenius.com/assets/2024/12/04080441/update-hal-kartu-debit-utama_m-Card.png | 980×631 | Unduh |
| `allo-visa.png` | Allo Bank, Allo Visa virtual | https://allobank.com/promo/kartu-virtual-allo-visa | https://www.allobank.com/api/assets/21808d34-655f-4aab-bc61-f8ea345e7870 | 410×292 (dari banner 1636×1068) | Dipotong, diluruskan perspektifnya, sudut luar ditutup hitam; rasio mengikuti gambar di banner, bukan rasio kartu ISO |

## Diambil 2026-12-10

URL dicocokkan dari log sesi tersebut, tidak diunduh ulang untuk diperiksa.

| File | Bank / produk | Halaman sumber | URL gambar | Ukuran file | Cara ambil |
| --- | --- | --- | --- | --- | --- |
| `bca-paspor-gpn-blue.png` / `.webp` | BCA, Paspor GPN Blue | https://www.bca.co.id/id/Individu/produk/simpanan/Tahapan/pasporBCAGPN | https://pustaka.bca.co.id/-/media/Images/individu/produk/Paspor-Nasional-GPN/20180412-GPN-Blue.webp | 553×348 | Unduh |
| `bca-paspor-mastercard-blue.png` / `.webp` | BCA, Paspor Mastercard Blue | https://www.bca.co.id/id/individu/produk/simpanan/tahapan/paspor-bca-mastercard | https://pustaka.bca.co.id/-/media/Images/individu/produk/simpanan/debit-mastercard-blue.webp | 785×537 | Unduh |
| `mandiri-visa-gold.png` | Mandiri, Visa Gold debit | https://www.bankmandiri.co.id/mandiri-debit | https://bankmandiri.co.id/documents/20143/614220401/VISA+Gold.png | 1016×638 | Unduh |
| `bni-gpn-ss.png` | BNI, debit GPN | https://bni.co.id/en-us/personal/others/debit-cards/bni-gpn-debit-card | https://bni.co.id/portals/1/BNI/Personal/Kartu%20Debit/Images/bni-card-gpn02-small.png | 800×509 (detail asli sekitar 480 px) | Screenshot browser |
| `bri-britama-ss.png` | BRI, BritAma debit (logo lama) | https://bri.co.id/en/britama | https://bri.co.id/documents/20123/57209/tabungan-BRITAMA.png | 800×506 (detail asli sekitar 480 px) | Screenshot browser |
| `jago-visa-debit.png`, `jago-card-landscape.png` | Jago, Visa debit | https://www.jago.com/en/blog/jago-visa-debit-card | https://assets.jago.com/web-assets/public/lfs-kartu-debit-jago-visa-sep26-1-v1-id.png | 700×733; potongan 258×146 | Dipotong dari mockup ponsel |

## Tanpa gambar (tetap skin tanpa logo)

SeaBank (belum ada kartu), blu (hanya render miring atau tertutup ilustrasi di situsnya), Bank Neo Commerce (tidak ditemukan kartu debit), GoPay, OVO, DANA, ShopeePay, LinkAja (tidak ditemukan kartu milik e-wallet), Tunai.

## Diambil 2026-12-11, pengumpulan massal (144 file)

Nama file: `<bank>-kk-<produk>` kartu kredit, selain itu debit. Kartu kredit belum masuk cakupan Simpul v1.0.

| File | Halaman sumber | URL gambar | Ukuran file | Cara ambil |
| --- | --- | --- | --- | --- |
| `bca-kk-amex.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-AMEX-contactless.webp | 1130×756 | unduh |
| `bca-kk-blibli-tiket.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2025/kartu-blibli-tiket-card.webp | 1133×757 | unduh |
| `bca-kk-everyday.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Everyday-Card.webp | 785×537 | unduh |
| `bca-kk-indonesia.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/Kartu-Kredit/KKI/20260814-kartu-kredit-indonesia.webp | 1004×638 | unduh |
| `bca-kk-jcb-black.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/Kartu-Kredit/JCB/BCA-Black-JCB.webp | 1133×757 | unduh |
| `bca-kk-mastercard-black.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Mastercard-Black-2-Front.webp | 1133×757 | unduh |
| `bca-kk-mastercard-platinum.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Mastercard-Platinum-Front.webp | 1133×757 | unduh |
| `bca-kk-mastercard-world.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Mastercard-World-Front.webp | 1133×757 | unduh |
| `bca-kk-platinum-batik.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Card-Platinum-Batik-Front.webp | 1080×734 | unduh |
| `bca-kk-sq-krisflyer-infinite.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-SQ-KF-Visa-Infinite-Front.webp | 1133×757 | unduh |
| `bca-kk-sq-pps-infinite.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-SQ-PPS-Visa-Infinite-Front.webp | 1133×757 | unduh |
| `bca-kk-sq-visa-signature.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-SQ-Visa-Signature-Front.webp | 1133×757 | unduh |
| `bca-kk-unionpay.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Union-Pay-Card-Final-Front.webp | 1122×756 | unduh |
| `bca-kk-visa-batman.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Visa-Batman-Front.webp | 757×1133 | unduh |
| `bca-kk-visa-black.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/pilihan-kartu | https://pustaka.bca.co.id/-/media/Feature/Card/List-Card/2022/BCA-Visa-Black-2-Front.webp | 1133×757 | unduh |
| `bca-paspor-gpn-gold.png` | https://www.bca.co.id/id/Individu/produk/simpanan/Tahapan/pasporBCAGPN | https://pustaka.bca.co.id/-/media/Images/individu/produk/Paspor-Nasional-GPN/20180412-GPN-Gold.webp | 553×348 | unduh |
| `bca-paspor-gpn-platinum.png` | https://www.bca.co.id/id/Individu/produk/simpanan/Tahapan/pasporBCAGPN | https://pustaka.bca.co.id/-/media/Images/individu/produk/Paspor-Nasional-GPN/20180412-GPN-Platinum.webp | 553×348 | unduh |
| `bca-paspor-mastercard-gold.png` | https://www.bca.co.id/id/individu/produk/simpanan/tahapan/paspor-bca-mastercard | https://pustaka.bca.co.id/-/media/Images/individu/produk/simpanan/debit-mastercard-gold.webp | 785×537 | unduh |
| `bca-paspor-mastercard-platinum.png` | https://www.bca.co.id/id/individu/produk/simpanan/tahapan/paspor-bca-mastercard | https://pustaka.bca.co.id/-/media/Images/individu/produk/simpanan/debit-mastercard-platinum.webp | 785×537 | unduh |
| `bni-kk-affinity.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×250 | screenshot browser |
| `bni-kk-amex-vibe.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 188×294 | screenshot browser |
| `bni-kk-batik-air.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×249 | screenshot browser |
| `bni-kk-bjb.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 398×249 | screenshot browser |
| `bni-kk-buddha-tzu-chi.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×249 | screenshot browser |
| `bni-kk-corporate.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×248 | screenshot browser |
| `bni-kk-daily-plus.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 190×294 | screenshot browser |
| `bni-kk-emerald-visa-infinite.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×249 | screenshot browser |
| `bni-kk-garuda.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 398×249 | screenshot browser |
| `bni-kk-indonesia-pemerintah.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 398×249 | screenshot browser |
| `bni-kk-indonesia.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 398×248 | screenshot browser |
| `bni-kk-jcb-corporate.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 394×250 | screenshot browser |
| `bni-kk-jcb-platinum.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×249 | screenshot browser |
| `bni-kk-jcb-precious.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×249 | screenshot browser |
| `bni-kk-jcb-ultimate.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×248 | screenshot browser |
| `bni-kk-lotte-mart.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 398×248 | screenshot browser |
| `bni-kk-mapclub.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×248 | screenshot browser |
| `bni-kk-mastercard-world.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×248 | screenshot browser |
| `bni-kk-mitra10.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 188×294 | screenshot browser |
| `bni-kk-mypertamina.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×251 | screenshot browser |
| `bni-kk-private.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×249 | screenshot browser |
| `bni-kk-siloam.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 190×294 | screenshot browser |
| `bni-kk-telkomsel.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 190×295 | screenshot browser |
| `bni-kk-the-card.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 188×294 | screenshot browser |
| `bni-kk-titanium.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 190×294 | screenshot browser |
| `bni-kk-tunai.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×248 | screenshot browser |
| `bni-kk-university.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 396×250 | screenshot browser |
| `bni-kk-visa-platinum.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 190×294 | screenshot browser |
| `bni-kk-visa-signature.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 395×249 | screenshot browser |
| `bni-kk-wwf.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 187×294 | screenshot browser |
| `bni-kk-xl-prioritas.png` | https://www.bni.co.id/creditcard/id-id/produk/produkkartukreditbni | (dari halaman itu) | 190×294 | screenshot browser |
| `bri-kk-easy-card.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 880×561 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-indonesia.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 1012×639 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-infinite-private.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 493×784 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-infinite.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 527×833 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-jcb-platinum.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 1105×695 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-mastercard-platinum.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 588×930 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-touch.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 484×306 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-wonderful-indonesia.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 1011×638 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bri-kk-world-access.png` | https://kartukredit.bri.co.id/web/kartukredit/credit-card | (dari halaman itu) | 1589×1001 | unduh dari admin-webcorp.service-kjt.id (CMS halaman itu) |
| `bsi-kk-hasanah-gold.png` | https://www.bankbsi.co.id/produk&layanan/tipe/kartu/parent/produk/bsi-hasanah-card | (dari halaman itu) | 186×298 | screenshot browser |
| `bsi-kk-hasanah-indonesia.png` | https://www.bankbsi.co.id/produk&layanan/tipe/kartu/parent/produk/bsi-hasanah-card | (dari halaman itu) | 394×249 | screenshot browser |
| `bsi-kk-hasanah-lyfe.png` | https://www.bankbsi.co.id/produk&layanan/tipe/kartu/parent/produk/bsi-hasanah-card | (dari halaman itu) | 186×295 | screenshot browser |
| `bsi-kk-hasanah-platinum.png` | https://www.bankbsi.co.id/produk&layanan/tipe/kartu/parent/produk/bsi-hasanah-card | (dari halaman itu) | 185×294 | screenshot browser |
| `cimbniaga-kk-jcb-platinum.png` | https://www.cimbniaga.co.id/id/personal/kartu-kredit | (dari halaman itu) | 312×207 | unduh |
| `cimbniaga-kk-private-wealth.png` | https://www.cimbniaga.co.id/id/personal/kartu-kredit | (dari halaman itu) | 1442×946 | unduh |
| `cimbniaga-kk-visa-platinum.png` | https://www.cimbniaga.co.id/id/personal/kartu-kredit | (dari halaman itu) | 500×300 | unduh |
| `cimbniaga-octo-debit-abu.png` | https://www.cimbniaga.co.id/id/personal/kartu-kredit | (dari halaman itu) | 700×1067 | unduh |
| `cimbniaga-octo-debit-hitam.png` | https://www.cimbniaga.co.id/id/personal/kartu-kredit | (dari halaman itu) | 702×1067 | unduh |
| `cimbniaga-octo-debit-ungu.png` | https://www.cimbniaga.co.id/id/personal/kartu-kredit | (dari halaman itu) | 702×1067 | unduh |
| `danamon-debit-optimal.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 301×477 | gambar tertanam di e-flyer PDF |
| `danamon-debit-privilege.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 301×477 | gambar tertanam di e-flyer PDF |
| `danamon-kk-american-express-gold-0.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 191×121 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-american-express-gold-1.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 191×121 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-american-express-green.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 411×259 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-american-express-platinum.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×259 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-business-american-express-gold.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×259 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-grab.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 420×270 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-grcc-gold-0.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 398×251 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-grcc-gold-1.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 397×250 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-jcb-precious.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 411×263 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-mastercard-corporate.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×263 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-mastercard-platinum.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×264 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-mastercard-world-business.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 411×263 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-mastercard-world.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×263 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-paylight.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 411×260 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-visa-infinite.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×263 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-visa-platinum.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×263 | unduh thumbnail, bingkai putih dipotong |
| `danamon-kk-world-elite-mastercard.png` | https://www.danamon.co.id/Personal/KartuTransaksi/Kartu-Debit | (dari halaman itu) | 410×265 | unduh thumbnail, bingkai putih dipotong |
| `mandiri-bisnis-garuda.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/360180761/garuda-bisnis.png | 350×223 | unduh |
| `mandiri-bisnis-gold.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/360180761/gold-bisnis.png | 350×223 | unduh |
| `mandiri-bisnis-platinum.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/614220401/VISA+platinum+Bisnis.png | 1016×638 | unduh |
| `mandiri-debit-virtual-serentaun.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/175704414/debit+virtual_serentaun_tanpa+nama.png | 1536×969 | unduh |
| `mandiri-gpn-gold.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/614220401/GPN+GOLD+85%2C60mm+x+53%2C98mm.png | 1011×638 | unduh |
| `mandiri-gpn-platinum.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/614220401/GPN+PLATINUM_TARI+SAMAN_85%2C60mm+x+53%2C98mm_FINAL.png | 1011×638 | unduh |
| `mandiri-gpn-silver.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/614220401/GPN+SILVER_TARI+JAIPONG_85%2C60mm+x+53%2C98mm_FINAL.png | 1011×638 | unduh |
| `mandiri-gpn-simpel.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/360180761/gpn-simple.png | 350×223 | unduh |
| `mandiri-gpn-tabunganku.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/360180761/gpn-tabunganku.png | 350×223 | unduh |
| `mandiri-gpn-tabunganmu.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/360180761/gpn-tabunganmu.png | 350×223 | unduh |
| `mandiri-kk-buddha-tzu-chi.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/2024/november/MandirikkreditBuddhaTzuChi24Ok2024BENNY_Front.png | 1600×1035 | unduh, dibatasi 1600 px |
| `mandiri-kk-buttonscarves.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/Buttonscarves-Front-445x279px-1.jpg | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-corporate-platinum.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/redesign-kartu/Visa-Corporate-Platinum-Front.png | 444×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-duta-bio-energi.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/DUTA-BIO-ENERGI/Duta-Bio-Energi-Card-front.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-fengshui.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/kartu/fengshui-front.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-golf-platinum.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/page/golf-platinum-contactless.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-golf-signature.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/page/golf-signature-contactless.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-heritage-metal.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/GANANG/HERITAGE/MetalCard-Front-Product-Page-jpg.jpg | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-hog-jakarta.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/2024/sept/product/HOG-Jkt/HOG-SIGNATURE_Front.png | 1600×1036 | unduh, dibatasi 1600 px |
| `mandiri-kk-hog.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/2025/maret/prod-hog/37780af3-4b86-4824-9bbf-e4da4e2931ae.jpg | 1280×807 | unduh, dibatasi 1600 px |
| `mandiri-kk-ikapl.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/IKAPL-Frontweb.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-indonesia.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/KKI-MKK-Front-1.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-jcb.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/jcb-white.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-kanisius.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/GANANG/ICON/Kanisius-Card-Front-Product-Page.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-kkp-platinum.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/redesign-kartu/Visa-KKP-Platinum-Front.png | 444×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-lippo-malls.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/2024/Juli/lippo-malls/Lippo-Malls-Card-445x279px-Front.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-livin-everyday.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/fiestapoin/untung-terus/new-0906/fix-mandiri-kartu-kredit-livin-everyday_front.png | 1600×1035 | unduh, dibatasi 1600 px |
| `mandiri-kk-marriott-bonvoy.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/GANANG/MARRIOTT-BONVOY/Marriott-Bonvoy-7Jan26_Front2.png | 1600×1035 | unduh, dibatasi 1600 px |
| `mandiri-kk-morarepublic.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/sulis/171126-MoraRepublic-Card_FRONT.png | 1036×1600 | unduh, dibatasi 1600 px |
| `mandiri-kk-mypertamina.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/2024/product-MyPertamina/MyPertamina-Front.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-paper-id.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/PAPER-ID-CC_Front-2.png | 1600×1036 | unduh, dibatasi 1600 px |
| `mandiri-kk-plus.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/product/Plus-Card-Front-Web.png | 1008×1600 | unduh, dibatasi 1600 px |
| `mandiri-kk-prioritas.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/redesign-kartu/Mastercard-Prioritas-Front.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-shopee-platinum.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/icon-shopee/Shopee-Platinum-Card-Front-Product-Page.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-shopee-signature.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/indarto-baru/Shopee-Signature-Card-Front-Product-Page.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-skyz.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/skyz-t01-contactless.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-kk-sme.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/redesign-kartu/Mastercard-SME-Front.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-sumselbabel.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/Mandiri-x-Bank-Sumselbabel_Front-2.png | 1003×649 | unduh, dibatasi 1600 px |
| `mandiri-kk-traveloka.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/Traveloka-New-Depan.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-visa-platinum.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/redesign-kartu/Visa-Platinum-Front.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-visa-signature.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/redesign-kartu/Visa-Signature-Front.png | 445×281 | unduh, dibatasi 1600 px |
| `mandiri-kk-world-elite.png` | https://www.mandirikartukredit.com/produk | https://www.mandirikartukredit.com/uploads/media/world-elite-contactless.png | 445×279 | unduh, dibatasi 1600 px |
| `mandiri-visa-platinum.png` | https://www.bankmandiri.co.id/mandiri-debit | https://www.bankmandiri.co.id/documents/20143/614220401/VISA+PLATINUM.png | 1016×638 | unduh |
| `mega-kk-first.png` | https://www.bankmega.com/id/personal/kartu-kredit/ | (dari halaman itu) | 398×298 | screenshot browser |
| `mega-kk-platinum.png` | https://www.bankmega.com/id/personal/kartu-kredit/ | (dari halaman itu) | 394×253 | screenshot browser |
| `mega-kk-travel.png` | https://www.bankmega.com/id/personal/kartu-kredit/ | (dari halaman itu) | 395×252 | screenshot browser |
| `ocbc-debit-disney-mickey.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 1600×1017 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-debit-disney-run.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 419×266 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-debit-marvel.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 650×413 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-debit-pixar.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 650×413 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-debit-premier.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 1013×639 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-debit-stitch.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 650×413 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-kk-90n.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 304×192 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-kk-mastercard.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 304×192 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-kk-platinum-mickey.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 1371×871 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |
| `ocbc-kk-voyage-premier.png` | https://www.ocbc.id/id/individu/kartu-transaksi/kartu-kredit | (dari halaman itu) | 502×317 | unduh; marvel/stitch/pixar dipotong dari satu gambar gabungan |

## Diambil 2026-12-11, pembanding screenshot Worthful

| File | Halaman sumber | Ukuran file | Cara ambil |
| --- | --- | --- | --- |
| `bca-kk-blibli-mastercard.png` | https://www.bca.co.id/id/Individu/produk/Kartu-Kredit/Kartu-Kredit-Cobrand-Blibli (pustaka.bca.co.id, 20211006-blibli-card.webp) | 445×283 | unduh, margin dipotong |
| `sinarmas-kk-alfamart.png` | https://www.banksinarmas.com/id/personal/produk/kartukredit | 257×162 | unduh |
| `sinarmas-kk-indigo.png` | https://www.banksinarmas.com/id/personal/produk/kartukredit | 257×162 | unduh |
| `sinarmas-kk-korporat.png` | https://www.banksinarmas.com/id/personal/produk/kartukredit | 257×163 | unduh |
| `sinarmas-kk-platinum.png` | https://www.banksinarmas.com/id/personal/produk/kartukredit | 256×158 | unduh |
| `sinarmas-kk-red-diamond.png` | https://www.banksinarmas.com/id/personal/produk/kartukredit | 200×200 | unduh |
