# Setup ulang di akun Claude baru

Repo dan GitHub sama; yang hilang hanya riwayat percakapan di akun lama. File di Mac (repo, `~/.claude`, MCP, file FigCraft) tetap ada.

## Cek dulu di Mac

1. `gh auth status` (akun `radityawisnucn`).
2. Di Claude Code: plugin/skill yang dipakai `CLAUDE.md` masih aktif (superpowers 2-coding, antislop, golang-*, flutter-*, mp-code-review). Pasang ulang bila hilang.
3. MCP `figcraft` dan `mirroir` terhubung (`claude mcp list`).

## Prompt pertama

```text
Saya baru pindah akun Claude. Proyek ini Simpul (repo GitHub sama, folder ~/Coding/simpul).
Baca berurutan: CLAUDE.md, docs/HANDOFF.md, docs/spec/README.md, docs/spec/16-delivery-plan-tickets-risks.md, lalu ADR-0017 s.d. 0020 di docs/adr/.
Setelah itu:
1. Simpan ke memory: cara kerja saya (balas Bahasa Indonesia, keputusan sebagai ronde bernomor dengan rekomendasi, tanya sebelum instal), hosting ditunda ke TKT-02D, dan keputusan desain dari bagian "Keputusan desain" di HANDOFF.
2. Cek git status, branch docs-product-flow-v1.1, dan PR terbuka (gh pr list).
3. Ringkas dalam 10 baris: status, yang belum selesai, dan tiket berikutnya.
4. Ajukan ronde keputusan bernomor untuk membuka blokir TKT-07: PR docs-product-flow-v1.1, readings ADR-0018/0019/0020, dan nasib PR #4.
Jangan menulis kode sebelum saya menjawab ronde itu.
```
