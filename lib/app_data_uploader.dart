import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

const appDataUploadUrl = 'https://stefanronnkvisdt.com/appdata.csv';
const _defaultDeveloper = 'Stefan Ronnkvist';
const _defaultPackageName = 'com.stefanronnkvist.paid.shufflemaster';

/// Sends this installation's identity and build metadata to the app-data endpoint.
///
/// Returns `true` when the server responds with a successful status code. Errors,
/// including timeouts and unavailable package metadata, return `false`.
Future<bool> uploadCurrentAppData({
  http.Client? client,
  PackageInfo? packageInfo,
  DateTime? now,
}) async {
  final http.Client httpClient = client ?? http.Client();
  final bool closeClient = client == null;

  try {
    final PackageInfo info = packageInfo ?? await PackageInfo.fromPlatform();
    final DateTime date = now ?? DateTime.now();
    final String buildDate =
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.day.toString().padLeft(2, '0')}/'
        '${date.year.toString().padLeft(4, '0')}';
    final String packageName = info.packageName.trim().isEmpty
        ? _defaultPackageName
        : info.packageName.trim();
    final String appName = info.appName.trim().isEmpty
        ? 'Shuffle Master'
        : info.appName.trim();
    final String version = info.version.trim().isEmpty
        ? '0.1.37+38'
        : info.version.trim();

    final http.Response response = await httpClient
        .post(
          Uri.parse(appDataUploadUrl),
          headers: const {
            'Accept': 'text/plain, */*',
            'Content-Type': 'application/x-www-form-urlencoded',
          },
          body: {
            'developer': _defaultDeveloper,
            'appName': appName,
            'app_name': appName,
            'packageName': packageName,
            'package_name': packageName,
            'buildDate': buildDate,
            'build_date': buildDate,
            'versionNumber': version,
            'version_number': version,
          },
        )
        .timeout(const Duration(seconds: 15));

    return response.statusCode >= 200 && response.statusCode < 300;
  } catch (_) {
    return false;
  } finally {
    if (closeClient) {
      httpClient.close();
    }
  }
}
