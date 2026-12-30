# PatternPerch (temporary name) — knitting/crochet pattern tool prototype

Core prototype only. **Name not yet checked** for App Store collisions/trademark;
do not list under this name without the naming check.

## Selling point
Import your own pattern PDF, drag a highlight line to the row you're on,
tap a big row counter, get a repeat reminder — fully offline, no account,
no ads, **US$7.99 one-time buyout** (planned; paywall is a placeholder,
no real IAP wired). Free tier: 1 project.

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

## Limits / not done
- Prototype: not compile-verified beyond `swiftc -parse` syntax check locally;
  needs Codemagic unsigned build to verify. Unsigned IPA can't install on iPhone.
- No app icon (empty AppIcon set), no real StoreKit IAP, no signing/listing.
- PDF page is a rendered image: no pinch zoom, no text selection, no chart
  symbol marking, no annotation. Highlight band is full-width, fixed height.
- No Ravelry sync, no pattern library/content, no multiple counters per project
  (single row counter + repeat interval only), no iCloud sync/backup.
- Deleting a project deletes its copied PDF; original file untouched.
