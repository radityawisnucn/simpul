# ADR-0021: Real bank card art in the app, at the owner's risk

Date: 2026-12-11. Status: Accepted (owner decision, 2026-12-11). Supersedes the "no official bank logos" rule of CLAUDE.md and spec 17, and the release note in `docs/design/skins/README.md`.

## Context
ADR-0020 gave every institution a logo-free skin (brand colours, an original motif, a monogram) and kept real card images in mockups only, until a bank gave written permission. No bank has given permission. The owner asked to use real card art in the app, as Worthful does, and accepted the risk in writing: Simpul is the owner's own project with a small audience, not a product on Worthful's scale.

Worthful showing card art is not evidence of a licence. Logos and card designs are registered marks and copyrighted artwork, and a bank can ask for removal. This ADR records that the owner knows this and decides anyway.

## Decision
- The app may show real card art for an institution, taken from the bank's own public product page, in the wallet picker, the wallet card and the active card.
- Institutions without usable art (SeaBank, blu, BSI, e-wallets, Tunai) keep the logo-free skin of ADR-0020. The skin is also the fallback when an image is missing or fails to load.
- No image is modified to look like another bank's, and no bank is shown as partner or sponsor. The app says the card art is for recognition only.
- On request from a bank or rights holder the image is removed within one release.
- Assets live in `apps/mobile/assets/cards/` with a `SOURCES.md` listing bank, source page, date fetched and original size. Files keep the original colours; none is recoloured or cropped to hide a mark.
- **Repository visibility:** while these files are committed, the repository stays private. Before the repository is opened (CLAUDE.md says it will be), either remove `assets/cards/`, or move it to a private submodule or a build-time download, and ship the logo-free skins only. This is a release gate for TKT-02D and the public release.
- CLAUDE.md "No official bank logos" becomes: card art only as listed in `SOURCES.md`; no other bank logos; institutions without art use colored monograms.

## Consequences
- Risk accepted by the owner: takedown notice, store or hosting complaint, forced removal. Not a legal opinion.
- Low-resolution sources (BNI and BRI images are about 480 px wide) look soft on a 2x screen; use them at card size only.
- `docs/design/skins/README.md` keeps the colour table; the sentence "tetap memakai skin tanpa logo sampai ada izin tertulis" no longer applies.
- Semantics: each card image needs a text alternative (institution name).

## Alternatives
Logo-free skins only (ADR-0020, the safe default; rejected by the owner). Ask each bank for written permission first (still welcome; permission would remove the risk and the visibility gate).
