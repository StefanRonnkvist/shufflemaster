# Shuffle Master
Shuffle Master is a Flutter app for exploring a standard 52-card deck, learning deterministic Faro shuffles, emulating six-bit shuffle sequences, testing card-position predictions, and playing five-hand Black Jack. Card browsing, shuffle calculations, the challenge, and Black Jack run locally. Contact and Inquiries require an internet connection. On startup, the app posts only its app name, package name, developer name, and build date to `https://stefanronnkvist.com/appdata.php`, which keeps one public row per app in [`appdata.csv`](https://stefanronnkvist.com/appdata.csv). The same request is available as `uploadCurrentAppData()` in `lib/services/app_data_reporter.dart`; it returns `false` on any failure and never throws.

## What you can do
- Browse the complete 52-card deck (face up, grouped by suit) and choose from 10 card-back designs that persist between sessions.
- Animate and step through perfect out-Faro (8-step cycle) and in-Faro (52-step cycle) shuffles. These reorder cards deterministically; they do not randomize them.
- Convert values from 0 to 51 into six-bit shuffle sequences: set bits perform in-Faro and clear processed bits perform out-Faro.
- Set a Faro Challenge shuffle and predict where a card lands among 52 positions.
- Play five hands of Black Jack against the dealer using an In, Out, or Binary ordered deck. Game state is saved locally.
- Contact the developer or view inquiries filtered to this app (internet required).
- Open the in-app Privacy Policy from the shield button in the top bar.

## Tabs
- **Card Backs** — select a card-back design, remembered between sessions; used by the Faro Challenge and Black Jack tabs.
- **Card Deck** — browse all 52 cards face up, grouped by suit (Spades, Hearts, Diamonds, Clubs).
- **Out-Faro Shuffle** — manually or automatically advance the 8-shuffle cycle.
- **In-Faro Shuffle** — manually or automatically advance the 52-shuffle cycle, with stage narration.
- **Binary Shuffle** — enter a value from 0 to 51, flip place-value bits, and emulate its six-bit sequence while tracking the top card.
- **Faro Challenge** — choose Out (1–8), In (1–52), or Binary (1–51); predict and reveal card positions.
- **Black Jack** — configure an In, Out, or Binary ordered deck, then play five player hands with Hit or Stand.
- **Information** — Contact submits the name, return email, question, and the app information box (AAB and MSIX versions, platform, orientation, layout) shown on the form; Inquiries downloads the hosted `submissions.csv` and lists this app's rows (App, Version, Series, Content, Date Time) without names or email addresses. Both need internet access.
- **Help** — this reference: guidance for all tabs, the startup app-data report, and the Privacy Policy.

**Privacy Policy** is not a tab: tap the shield icon in the top bar to open the policy in a dialog. It shows the programmer, package name, version, and date updated, and needs no network connection.

When the nine labels do not fit, the tab bar scrolls horizontally. Card browsing, Faro shuffling, the challenge, and Black Jack do not need internet access. Contact and Inquiries need internet access, and on startup the app sends the app-data report described at the top of this file.

## Shuffle and game rules
An out-Faro interlaces equal deck halves while leaving the original top and bottom cards in place; 8 out-shuffles restore a 52-card deck. An in-Faro starts with the lower half and moves the original top card to position 2; its cycle returns to the original order after 52 shuffles. Binary mode processes place values 32, 16, 8, 4, 2, and 1; places above the chosen value are ignored, and zero leaves the deck unchanged.

Black Jack deals two cards round-robin to five players and the dealer. Player turns end on Stand, bust, or 21. Once players finish, the dealer hits on 17 or less unless every player busted. Continue deals another round only when at least 12 cards remain. The deck, hands, turn, results, and shuffle settings are saved on the device.

## Project structure
```text
lib/
  main.dart                     entry point: starts the startup app-data report, then runs the app
  app/
    app_metadata.dart           app id, name, developer, version, build number, build date
  services/
    app_data_reporter.dart      startup app-data POST (uploadCurrentAppData, postAppData)
  shuffle_master_app.dart       MaterialApp shell: splash, card-back persistence
  splash_screen.dart            splash artwork
  home_tabs_page.dart           top bar (privacy shield), 9-tab TabBar and TabBarView
  card_back.dart                10 card-back designs and their painter
  card_back_selector.dart       Card Backs tab
  grouped_card_deck.dart        Card Deck tab (face-up deck grouped by suit)
  vertical_grouped_card_deck.dart  Out-Faro / In-Faro shuffle tabs
  animated_shuffle_deck.dart    animated two-row deck used by both Faro and Binary tabs
  face_down_deck.dart           Faro Challenge tab
  binary_shuffle_page.dart      Binary Shuffle tab
  binary_shuffle_selectors.dart six place-value selectors (32-1) shared by Binary and Challenge
  faro_shuffle.dart             pure Faro shuffle functions
  black_jack_page.dart          Black Jack tab
  black_jack_state.dart         versioned game snapshot and SharedPreferences store
  information_page.dart         Information tab (Contact / Inquiries sub-tabs)
  contact_page.dart             contact form; posts to contact.php
  submissions_csv_page.dart     downloads submissions.csv and lists this app's rows
  help_page.dart                Help tab
  privacy_policy_tab.dart       privacy policy dialog opened from the shield button
  card_table_surface.dart       green felt background and themed surface

test/                            unit, widget, and HTTP-mock tests (same file names as lib/)
assets/                          splash artwork
store_listing/                   Google Play descriptions
scripts/                         build, version, cleanup, and docs-audit helpers
.vscode/tasks.json               VS Code build/release tasks
android/ ios/ web/ windows/ macos/ linux/   Flutter platform projects
```

Tests live under `test/` with the same file names as their subjects (`test/app_data_reporter_test.dart`, `test/black_jack_page_test.dart`, `test/black_jack_state_test.dart`, `test/face_down_deck_test.dart`, `test/faro_shuffle_test.dart`, `test/home_tabs_page_test.dart`, `test/privacy_policy_test.dart`).

Runtime web requests are limited to Contact submission (`contact.php`), Inquiries CSV loading (`submissions.csv`), and the startup app-data report (`appdata.php`). No other network requests are made.

## Requirements and setup
Install Flutter with the Dart SDK version supported by `pubspec.yaml` (currently `^3.13.2`), then run:

```powershell
flutter pub get
flutter run
```

To select a device, use `flutter devices` and `flutter run -d <device-id>`.

## Quality checks
```powershell
flutter analyze
flutter test
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/audit-docs.ps1
```

The docs audit checks that README, the Help tab, and the Play store copy still match the app, and writes `build/docs-audit.txt`. (If running a `.ps1` directly is blocked by the execution policy, prefix it with `powershell -NoProfile -ExecutionPolicy Bypass -File`.)

## Releases and store copy
Standard release builds:

```powershell
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows --release
```

The `scripts/build-release.ps1 -Target <apk|appbundle|msix>` helper wraps these, and the VS Code "Build All Release Targets" task runs all five targets. Google Play copy is in `store_listing/google_play_short_description.txt` (80-character limit) and `store_listing/google_play_full_description.txt` (4,000-character limit). Release builds currently target **Android**, **web**, and **Windows**.

The current app version is `0.1.49+50` in `pubspec.yaml`; the Windows `msix_version` is `0.1.49.50`. `scripts/bump-version.ps1` updates both formats plus the `appVersion` and `appBuildNumber` constants in `lib/app/app_metadata.dart`.

`web/` holds only the web template sources (`index.html`, `manifest.json`, `favicon.ico`, `icons/`). Never copy web build output back into `web/`; Flutter generates it under `build/web/`, and committed output there would overwrite fresh builds.











