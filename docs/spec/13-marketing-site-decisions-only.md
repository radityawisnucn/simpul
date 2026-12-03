<!-- Source of truth. Part of Simpul Spec Pack v1.0. Edit here, not in the archived single-file pack. -->

## 13. Marketing Site (decisions only)

The full spec is written after M6 as a separate short document. Decisions already made:

- Astro, static output, hosted on Cloudflare Pages at `simpul.my.id`.
- Built in M7 (May 2027), right after the mobile beta.
- Content: hero, features, "Try in browser" link to `app.simpul.my.id` (not embedded, to protect LCP), APK download with checksum, PWA install guide for iOS, FAQ, privacy policy and terms, engineering showcase (repo, Swagger, CI and QA reports).
- Targets: Lighthouse performance ≥ 95 on mobile, SEO metadata, sitemap, Open Graph, JSON-LD SoftwareApplication.
