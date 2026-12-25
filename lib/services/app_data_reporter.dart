import 'package:http/http.dart' as http;

import '../app/app_metadata.dart';

/// Endpoint that receives this app's build metadata.
const String appDataEndpoint = 'https://stefanronnkvist.com/appdata.php';

/// Public CSV where the server keeps one row per package name.
const String appDataCsvUrl = 'https://stefanronnkvist.com/appdata.csv';

/// Builds the four camelCase fields the app-data endpoint accepts.
Map<String, String> buildAppDataPayload() {
  return <String, String>{
    'developer': appDeveloper,
    'appName': appDisplayName,
    'packageName': resolveFullPackageName(appPackageName),
    'buildDate': resolveBuildDate(),
  };
}

/// Uploads the current app's metadata to [appDataEndpoint].
///
/// The endpoint deduplicates its public CSV (`appDataCsvUrl`) by package name
/// and keeps only the most recent `buildDate`. Errors, timeouts, and
/// non-success HTTP responses return `false` and never throw.
Future<bool> uploadCurrentAppData({http.Client? client}) {
  return _postAppData(client: client);
}

/// Posts the app identity at startup (same request as [uploadCurrentAppData]).
Future<bool> postAppData({http.Client? client}) {
  return _postAppData(client: client);
}

Future<bool> _postAppData({http.Client? client}) async {
  final bool ownsClient = client == null;
  final http.Client httpClient = client ?? http.Client();
  try {
    final http.Response response = await httpClient
        .post(Uri.parse(appDataEndpoint), body: buildAppDataPayload())
        .timeout(const Duration(seconds: 10));
    return response.statusCode >= 200 && response.statusCode < 300;
  } catch (_) {
    return false;
  } finally {
    if (ownsClient) {
      httpClient.close();
    }
  }
}
