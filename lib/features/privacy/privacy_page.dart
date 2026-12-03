import 'package:material_ui/material_ui.dart';

/// Privacy policy shown in the app, mirroring the content and layout of
/// https://privacy.stefanronnkvist.com.
class PrivacyPage extends StatelessWidget {
  const PrivacyPage({super.key});

  static const _sections = [
    (
      title: 'Information Collection',
      body:
          'This website may collect information that you provide directly, '
          'such as your name, email address, and the contents of messages you '
          'send through a contact form.',
    ),
    (
      title: 'Data Storage',
      body:
          'All storage is local to your device. Nothing is stored remotely, and '
          'no data is uploaded to a server or any cloud service.',
    ),
    (
      title: 'How Information Is Used',
      body:
          'Information you provide is used to respond to inquiries, maintain '
          'the website, and improve its content and functionality.',
    ),
    (
      title: 'Information Sharing',
      body:
          'Personal information is not sold or rented. It may be disclosed when '
          'required by law or when necessary to protect the website and its '
          'users.',
    ),
    (
      title: 'Third-Party Services',
      body:
          'No third-party services are used. Because no third-party services '
          'are involved, no data is collected by or shared with third parties.',
    ),
    (
      title: 'Projects',
      body:
          'This policy applies to each of the following projects. Package names '
          'are derived from the first web address of each project.',
    ),
    (title: 'Grammar Study', body: 'Package: com.stefanronnkvist.grammarstudy'),
    (title: 'Math Simple', body: 'Package: com.stefanronnkvist.mathsimple'),
    (title: 'Number Pick', body: 'Package: com.stefanronnkvist.numberpick'),
    (
      title: 'Airline Investor',
      body: 'Package: com.stefanronnkvist.airlineinvestor',
    ),
    (title: 'Play Poker', body: 'Package: com.stefanronnkvist.playpoker'),
    (title: 'Square Number', body: 'Package: com.stefanronnkvist.squarenumber'),
    (
      title: 'Shuffle Master',
      body: 'Package: com.stefanronnkvist.shufflemaster',
    ),
    (
      title: 'Maintenance Manager',
      body: 'Package: com.stefanronnkvist.maintenancemanager',
    ),
    (title: 'Image Resize', body: 'Package: com.stefanronnkvist.imageresize'),
    (
      title: 'Warranty Disclaimer',
      body:
          'The website and its content are provided as is, without warranties '
          'of any kind. Availability, accuracy, and fitness for a particular '
          'purpose are not guaranteed.',
    ),
    (
      title: 'Policy Changes',
      body:
          'This policy may be updated periodically. Any changes will be shown '
          'on this page with a revised effective date.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: colors.surface,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Privacy Policy and Warranty for StefanRonnkvist.com',
                      style: textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Effective Date: 12/02/2026',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 24),
              for (final section in _sections) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(section.title, style: textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(section.body, style: textTheme.bodyMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
