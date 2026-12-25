// Build metadata reported to the app-data endpoint at startup.

/// Android applicationId, iOS/macOS bundle id, Linux application id, and the
/// package name used by every store listing.
const String appPackageName = 'com.stefanronnkvist.paid.shufflemaster';

/// Human-readable app name shown on store listings.
const String appDisplayName = 'Shuffle Master';

/// Publisher reported with every build.
const String appDeveloper = 'Stefan Ronnkvist';

/// Version as published (keep in sync with `pubspec.yaml`; maintained by
/// `scripts/bump-version.ps1`).
const String appVersion = '0.1.45';

/// Build number of [appVersion] (the `+N` part of `pubspec.yaml`'s version).
const String appBuildNumber = '46';

/// Returns a full reverse-DNS id, rejecting placeholders such as com.example.*.
String resolveFullPackageName(String candidate) {
  final String trimmed = candidate.trim();
  final bool valid =
      trimmed.contains('.') &&
      trimmed.isNotEmpty &&
      !trimmed.startsWith('com.example.');
  return valid ? trimmed : appPackageName;
}

/// Returns the build date as YYYY-MM-DD.
///
/// CI or release tooling can override this with
/// `--dart-define=BUILD_DATE=YYYY-MM-DD`.
String resolveBuildDate() {
  const String override = String.fromEnvironment('BUILD_DATE');
  if (override.isNotEmpty) {
    return override;
  }

  final DateTime now = DateTime.now();
  final String month = now.month.toString().padLeft(2, '0');
  final String day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}
