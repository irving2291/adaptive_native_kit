# AGENTS.md — adaptive_native_kit

Guide for AI coding agents (Claude Code, Codex, Cursor, Copilot…) that
**use** this package in an app or **change** it in this repo.

> **Package identity.** Name `adaptive_native_kit`, import
> `package:adaptive_native_kit/adaptive_native_kit.dart`, repo
> `irving2291/adaptive_native_kit`, skill `skills/adaptive-native-kit/`.
> A rename only needs a find-and-replace of these strings here, in
> `skills/`, `llms.txt`, `README.md`, `pubspec.yaml`, the podspec (file name
> and `s.name`) and the `import`s. Widget names (`Glass*`, `M3*`) don't
> depend on the package name.

## What it is

One Flutter package, one widget per UI component, native on each device:

- **iOS 26+ (iPhone, iPad):** the real UIKit / SwiftUI control embedded as a
  platform view, with the system's Liquid Glass, morphing and haptics
  (through `cupertino_native_better` plus the kit's own SwiftUI view in
  `ios/Classes/`).
- **iOS < 26:** a Cupertino fallback drawn in Flutter.
- **Android:** Material 3 / Material 3 Expressive, from `lib/src/material/`
  (the `M3*` widgets, formerly the separate package
  `material_expressive_kit`).

`Glass*` widgets and `showGlass*` functions are the adaptive API; `M3*`
widgets are the Android half and can be used on their own.

## Using the package in an app

Read **`skills/adaptive-native-kit/SKILL.md`** before writing UI. It has the
"I need X → use Y" tables for iOS and Android, the iOS 26 HIG and Material 3
rules, theme setup, verified examples and common mistakes.
`skills/adaptive-native-kit/references/api.md` lists every signature.

To install it as a Claude Code skill in an app, copy the folder:

```sh
cp -r <path-to-package>/skills/adaptive-native-kit .claude/skills/
```

Other agents: point them at `AGENTS.md` / `llms.txt` of this package, or
copy `SKILL.md` into the app's own agent instructions.

The short version:

1. Use a `Glass*` piece whenever one exists; don't use loose Material or
   Cupertino widgets (`AlertDialog`, `showModalBottomSheet`,
   `PopupMenuButton`, `Switch`, `CupertinoActionSheet`, `AppBar`…) or
   `cupertino_native_better`'s `CN*` widgets in app screens.
2. No hard-coded colors: `LiquidGlassThemeData` + the app's `ColorScheme`.
3. Liquid Glass only on the navigation layer and floating controls, never
   on content.
4. Every icon has an `sfSymbol`; every icon-only control has a `tooltip`.
5. Branch with `GlassSupport.isNative(context)` /
   `GlassSupport.usesMaterial(context)`, never with `Platform.isIOS`.

## Changing this repo

Layout:

| Path | What |
|---|---|
| `lib/adaptive_native_kit.dart` | The only public library: exports `lib/src/glass_*.dart` and `lib/src/material/material.dart` |
| `lib/src/glass_*.dart` | Adaptive widgets: native iOS 26 path, Cupertino fallback, delegate to `material/` on Android |
| `lib/src/material/m3_*.dart` | Material 3 / Expressive pieces (no iOS code) |
| `ios/Classes/*.swift` | The kit's own SwiftUI view (`GlassMenuGroup`) and plugin registration |
| `test/`, `test/material/` | Widget tests (fallback paths and that native paths build) |
| `example/` | Catalog app with every piece |
| `skills/adaptive-native-kit/` | Agent guide (this package's SKILL.md and API reference) |
| `tool/api_reference.sh` | Regenerates the signature list for `references/api.md` |

Rules:

- **Checks before any commit:**
  `flutter analyze && flutter test && (cd example && flutter analyze && flutter test)`.
- **Swift** can only be compiled on macOS with Xcode 26 (CI job `ios`, or
  the app's Xcode Cloud). If you change `ios/Classes` from another OS, say
  that it is unverified.
- **No app-specific code**: no colors, strings, assets or models of any
  app. Colors come from the theme; text comes from parameters.
- **Doc comments** on every public member, in the existing language of the
  file (Spanish today), with the HIG / Material links that justify the
  behavior. The agent-facing docs (`AGENTS.md`, `skills/`, `llms.txt`) are
  in English.
- **Native identifiers** keep their historical names on purpose:
  `LiquidGlassKitPlugin`, the platform view type `liquid_glass_kit/menu_group`
  and its method channel. Renaming them must change Dart and Swift together
  and be verified on a device.
- **Releases**: one commit per version (`0.X.Y: summary`) on `main` with
  `pubspec.yaml` version, podspec `s.version` and `CHANGELOG.md` updated,
  then an annotated tag `v0.X.Y`. Apps pull the tag with
  `git subtree pull --prefix=packages/adaptive_native_kit <repo> v0.X.Y --squash`.
- **Keeping the guide in sync**: when the public API changes, update the
  tables in `skills/adaptive-native-kit/SKILL.md` and `README.md`, and
  regenerate the signatures of `references/api.md` with
  `bash tool/api_reference.sh`. Every Dart snippet in `SKILL.md` must
  compile against the current API (paste them into a scratch file in
  `example/lib/` and run `flutter analyze`, then delete it).
- **Publishing** is done by the owner only, never by agents: see
  `PUBLISHING.md`.
