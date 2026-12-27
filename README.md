# Shuffle Master
Shuffle Master is a Flutter app for exploring a standard 52-card deck, learning deterministic Faro shuffles, emulating six-bit shuffle sequences, testing card-position predictions, and playing five-hand Black Jack. Card browsing, shuffle calculations, the challenge, and Black Jack run locally. Contact and Inquiries require an internet connection. On startup, the app posts only its app name, package name, developer name, and build date to `https://stefanronnkvist.com/appdata.php`, which keeps one public row per app in [`appdata.csv`](https://stefanronnkvist.com/appdata.csv). The same request is available as `uploadCurrentAppData()` in `lib/services/app_data_reporter.dart`; it returns `false` on any failure and never throws.

## What you can do
- Browse the complete 52-card deck grouped by suit and choose from 10 persistent card-back designs.
- Animate and step through perfect out-Faro (8-step cycle) and in-Faro (52-step cycle) shuffles. These reorder cards deterministically; they do not randomize them.
- Convert values from 0 to 51 into six-bit shuffle sequences: set bits perform in-Faro and clear processed bits perform out-Faro.
- Set a Faro Challenge shuffle and predict where a card lands among 52 positions.
- Play five hands of Black Jack against the dealer using an In, Out, or Binary ordered deck. Game state is saved locally.
- Contact the developer or view inquiries filtered to this app (internet required).
- Open the in-app Privacy Policy from the shield button in the top bar.

## Tabs
- **Card Backs** — select a card-back design, remembered between sessions.
- **Card Deck** — browse all 52 cards, grouped by suit.
- **Out-Faro Shuffle** — manually or automatically advance the 8-shuffle cycle.
- **In-Faro Shuffle** — manually or automatically advance the 52-shuffle cycle, with stage narration.
- **Binary Shuffle** — enter a value from 0 to 51 and emulate its six-bit sequence.
- **Faro Challenge** — choose Out (1–8), In (1–52), or Binary (1–51); predict and reveal card positions.
- **Black Jack** — configure a Faro-ordered deck, then play five player hands with Hit or Stand.
- **Information** — Contact submits the information you provide and displayed app diagnostics; Inquiries downloads and filters the hosted submissions CSV. Both need internet access.
- **Help** — in-app guidance for all tabs and online features.

**Privacy Policy** is not a tab: tap the shield icon in the top bar to open the policy in a dialog. It shows the programmer, package name, version, and date updated, and needs no network connection.

When labels do not fit, the tab bar scrolls horizontally. Faro shuffling, browsing, the challenge, and Black Jack do not need internet access. Contact and Inquiries retain their configured online requests. On startup, the app posts only its app name, package name, developer name, and build date to `https://stefanronnkvist.com/appdata.php`, which keeps one public row per app in [`appdata.csv`](https://stefanronnkvist.com/appdata.csv). The same request is available as `uploadCurrentAppData()` in `lib/services/app_data_reporter.dart`; it returns `false` on any failure and never throws.

## Shuffle and game rules
An out-Faro interlaces equal deck halves while leaving the original top and bottom cards in place; 8 out-shuffles restore a 52-card deck. An in-Faro starts with the lower half and moves the original top card to position 2; its cycle returns to the original order after 52 shuffles. Binary mode processes place values 32, 16, 8, 4, 2, and 1; places above the chosen value are ignored, and zero leaves the deck unchanged.

Black Jack deals two cards round-robin to five players and the dealer. Player turns end on Stand, bust, or 21. Once players finish, the dealer hits on 17 or less unless every player busted. Continue deals another round only when at least 12 cards remain. The deck, hands, turn, results, and shuffle settings are saved on the device.

## Project structure
```text
lib/
  main.dart                     Flutter entry point
  app/                          startup, app shell, and top-level navigation
  features/                     tab UIs and feature-specific state
    binary_shuffle/             six-bit sequence UI
    black_jack/                 game UI and persisted state model
    card_backs/                 card-back selection
    deck/                       standard deck browser
    faro/                         Faro controls, animation, and challenge
    help/                         in-app Help content
    information/                  Contact and Inquiries tab, Contact form, and CSV reader
  shared/                       reusable card widgets, Faro logic, and shared widgets
    widgets/                      animated deck, binary selectors, privacy policy
  services/                     startup app-data reporting (uploadCurrentAppData)
  app/app_metadata.dart         app id, name, developer, version, build number, build date

test/                            widget, logic, and HTTP-mock tests
assets/                          app artwork
store_listing/                   Google Play descriptions
scripts/                         build, version, cleanup, and docs-audit helpers
android/ ios/ web/ windows/ macos/ linux/   Flutter platform projects
```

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
./scripts/audit-docs.ps1
```

## Releases and store copy
Standard release builds:

```powershell
flutter build apk --release
flutter build appbundle --release
flutter build web --release
flutter build windows --release
```

The `scripts/build-release.ps1` helper supports `apk`, `appbundle`, and `msix` targets. Google Play copy is in `store_listing/google_play_short_description.txt` (80-character limit) and `store_listing/google_play_full_description.txt` (4,000-character limit).

The current app version is `0.1.48+49` in `pubspec.yaml`; the Windows `msix_version` is `0.1.48.49`. `scripts/bump-version.ps1` updates both formats plus the `appVersion` and `appBuildNumber` constants in `lib/app/app_metadata.dart`.










