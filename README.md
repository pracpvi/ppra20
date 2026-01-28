# ProcureNova (Fresh design, complete features)

## What you get
- Offline rule library (Federal bundled)
- Human search: number/title/tags/full-text + highlights + next-hit jump
- Bookmarks + per-rule notes + share
- Library switcher (Federal + provincial placeholders)
- Update Center: paste RAW JSON URL and download library for offline use
- Compare: side-by-side rule viewing
- Tender Tracker: save tender links + quick links
- Settings: dark mode + font scaling

## Notes on “all rules”
Federal rules are bundled in `assets/rules/ppra_rules.json` and the app displays:
- Total rules loaded
- A small integrity fingerprint of the loaded JSON

For provincial rules, add them via Update Center (downloaded JSON saved offline).

## Build (Codemagic)
Use workflow `android-release`. Artifact: `ppra_nova_release.apk`
