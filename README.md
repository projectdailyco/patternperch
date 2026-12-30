# PatternPerch (temporary name) — knitting/crochet pattern tool prototype

Core prototype only. **Name not yet checked** for App Store collisions/trademark;
do not list under this name without the naming check.

## Selling point
Import your own pattern PDF, drag a highlight line to the row you're on,
tap a big row counter, get a repeat reminder — fully offline, no account,
no ads, **US$7.99 one-time buyout** (planned; paywall is a placeholder,
no real IAP wired). Free tier: 1 project.

**Differentiation layer — stitch decoder （針法解碼）:** paste one pattern
line (e.g. `k2, *p2, k2; rep from * 3 times, (k2tog, yo) x4`), tap each
abbreviation chip for its Traditional Chinese + plain-English meaning,
see repeats expanded, and check stitches consumed → produced for the line
against the pattern's stated total. US/UK crochet terminology differences
(dc/sc/tr/hdc) are flagged in orange; unknown abbreviations are flagged
red with 「以織圖 key 為準」. Aimed at Chinese-speaking knitters/crocheters
working from English patterns — the gap US$4.99–7.99 buyout competitors
(KnitCounter, RowCraft) don't serve. Dictionary is local, no AI/network.

## Evidence (2026-12-30 research)
- knitCompanion: ~7,000 ratings, pattern marking behind **US$29.99/year**.
- My Row Counter: ~4,100 ratings, free version has ads, Premium is a subscription.
- Differentiation is not "another counter": PDF highlight + counter + repeat
  reminder in one workflow, buyout instead of subscription, no ads/account.
- Still unverified: ASO keyword competition ("knitting row counter",
  "crochet pattern tracker"), name collisions, willingness to pay US$7.99.

## What's implemented
- Multiple projects, saved locally (JSON in Documents; PDFs copied into
  Documents/Patterns, never uploaded).
- PDF import via fileImporter; page display via PDFKit (rendered page image),
  prev/next page navigation, current page saved per project.
- Draggable highlight band; position saved per project as page-height fraction.
- Big row counter +/−, reset with confirmation; optional link that nudges
  the highlight when the counter changes.
- Repeat reminder: every N rows, badge on repeat rows + "next repeat in X".
- Yarn and needle/hook notes per project, autosaved.
- Free-1-project gate UI with US$7.99 buyout paywall placeholder
  (includes a clearly-labelled prototype unlock for testing).
- Stitch decoder (`Decoder.swift`): local dictionary of ~50 common
  knit/crochet abbreviations (k, p, sc, dc, hdc, tr, sl st, ch, inc, dec,
  k2tog, ssk, yo, m1, bo, co, rep, pm, sm, RS, WS, cables c4f/c6b, …)
  with zh-TW + English meanings and per-stitch consume/produce counts.
  Tokenizes a pasted line, expands `(k2, p2) x4`, `[…] 3 times` and
  `*…; rep from * N times` repeats, handles `sc in next 3 sts`, computes
  stitches in/out and net change, checks a trailing `(48 sts)` total,
  warns on US/UK crochet differences, flags unknowns. Last line is kept
  per project (UserDefaults).

## Limits / not done
- Prototype: not compile-verified beyond `swiftc -parse` syntax check locally;
  needs Codemagic unsigned build to verify. Unsigned IPA can't install on iPhone.
- No app icon (empty AppIcon set), no real StoreKit IAP, no signing/listing.
- PDF page is a rendered image: no pinch zoom, no text selection, no chart
  symbol marking, no annotation. Highlight band is full-width, fixed height.
- No Ravelry sync, no pattern library/content, no multiple counters per project
  (single row counter + repeat interval only), no iCloud sync/backup.
- Decoder limits: one line at a time, no OCR/PDF text extraction (paste or
  type the line), no chart-symbol decoding, designer-specific abbreviations
  are flagged unknown rather than guessed; stitch math is approximate where
  a term's count varies (shell/cluster/picot) or repeats run "to end".
- Deleting a project deletes its copied PDF; original file untouched.
