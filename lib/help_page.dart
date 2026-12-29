import 'package:material_ui/material_ui.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  static const _sections = [
    (
      icon: Icons.style_outlined,
      title: 'Card Backs',
      description:
          'Choose one of 10 card-back designs: Crimson Lattice, Midnight Star, '
          'Emerald Crown, Black Diamond, Royal Sun, Violet Constellation, '
          'Ocean Chevron, Burgundy Orbit, Silver Mosaic, and Teal Current. '
          'Your selection is used by the Faro Challenge and Black Jack tabs '
          'and is remembered when you reopen the app.',
    ),
    (
      icon: Icons.view_carousel_outlined,
      title: 'Card Deck',
      description:
          'Browse all 52 cards face up in a standard deck, grouped by suit '
          '(Spades, Hearts, Diamonds, and Clubs) for quick reference.',
    ),
    (
      icon: Icons.shuffle,
      title: 'Out-Faro Shuffle',
      description:
          'A perfect out-Faro deterministically interlaces the two equal halves '
          'rather than randomly mixing them, while keeping the original top and '
          'bottom cards in place. Tap Shuffle for one step, Auto Increment to '
          'shuffle once per second, or Reset to restore the original deck. The '
          'counter returns to 0 when the deck returns to its original order '
          'after eight out-shuffles, and Auto Increment stops at the end of '
          'the cycle.',
    ),
    (
      icon: Icons.swap_vert,
      title: 'In-Faro Shuffle',
      description:
          'A perfect in-Faro deterministically interlaces the halves starting '
          'with the lower half, moving the original top card to position 2. Tap '
          'Shuffle for one step, Auto Increment to shuffle once per second, or '
          'Reset to restore the original deck. The 52-step cycle stops '
          'automatically and describes its stages: early separation, maximum '
          'apparent randomness at shuffle 26, then realignment and a snap back '
          'at 51.',
    ),
    (
      icon: Icons.pin_outlined,
      title: 'Binary Shuffle',
      description:
          'Enter a value from 0 to 51 to make a six-bit sequence with place '
          'values 32, 16, 8, 4, 2, and 1. Each processed 0 performs an Out '
          'shuffle and each 1 performs an In shuffle. Places above the selected '
          'value are ignored. Tap a place value to flip its bit, or select '
          'Emulate to watch the steps and track the original top card. A value '
          'of 0 leaves the deck unchanged.',
    ),
    (
      icon: Icons.layers_outlined,
      title: 'Faro Challenge',
      description:
          'Choose Out (1-8), In (1-52), or Binary (1-51), then predict where a '
          'card will land in the resulting deck. The deck has 52 numbered '
          'positions. Tap any face-down card to reveal it, and tap again to '
          'hide it. Changing the shuffle mode or value hides all revealed cards '
          'and recalculates the deck order. Cards are drawn with the Card Backs '
          'design you picked.',
    ),
    (
      icon: Icons.casino_outlined,
      title: 'Black Jack',
      description:
          'Choose In (1-52), Out (1-8), or Binary (1-51), set its value, and '
          'tap Deal to give two cards to each of five players and the dealer. '
          'Play the highlighted hand with Hit or Stand; a bust or 21 ends the '
          'turn automatically. After all players finish, the dealer hits on '
          '17 or less unless every player busted. Non-busted hands are marked '
          'Win, Lose, or Push. Continue deals a new round when at least 12 '
          'cards remain; Shuffle rebuilds the selected order and clears the '
          'round. Game progress and settings are saved on this device and '
          'restored after restart.',
    ),
    (
      icon: Icons.info_outline,
      title: 'Information',
      description:
          'Contact sends the name, return email, question, and the displayed '
          'app information box (AAB and MSIX versions, platform, orientation, '
          'and layout) that you submit to the developer. Inquiries downloads '
          'the submissions CSV and shows the rows for this app (App, Version, '
          'Series, Content, and Date Time), without names or email addresses. '
          'Both views require an internet connection. Card browsing, shuffling, '
          'the challenge, and Black Jack work locally.',
    ),
    (
      icon: Icons.cloud_upload_outlined,
      title: 'Startup App-Data Report',
      description:
          'On startup, the app uploads only its app name, package name, '
          'developer name, and build date to stefanronnkvist.com, which keeps '
          'one public row per app in its app-data list. The report is made once '
          'per launch, without waiting for it, and never sends card or game '
          'data. If it fails, the app still starts normally and tries again on '
          'the next launch.',
    ),
    (
      icon: Icons.privacy_tip_outlined,
      title: 'Privacy Policy',
      description:
          'Tap the shield icon in the top bar to display the Privacy Policy '
          'inside the app, with no network request. The dialog shows the '
          'programmer, package name, version, and date updated, and can be '
          'closed to return to the tab you were on.',
    ),
    (
      icon: Icons.help_outline,
      title: 'Help',
      description:
          'Help is this list: a quick reference for every tab in the app. '
          'Swipe between tabs or tap a tab at the top to switch; when the '
          'labels do not fit, scroll the tab bar sideways.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return ColoredBox(
      color: colors.surface,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        itemCount: _sections.length + 1,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Shuffle Master Help',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Tap a tab or swipe between pages. If all nine labels do '
                    'not fit, scroll the tab bar horizontally to reach them. '
                    'Tap the shield icon in the top bar for the Privacy Policy. '
                    'Card browsing, shuffling, the challenge, and Black Jack '
                    'work offline. Contact and Inquiries need internet '
                    'access. On startup the app also sends a small app-data '
                    'report (see Startup App-Data Report below).',
                  ),
                ],
              ),
            );
          }

          final section = _sections[index - 1];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 8,
            ),
            leading: Icon(section.icon, color: colors.primary),
            title: Text(
              section.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(section.description),
            ),
          );
        },
      ),
    );
  }
}
