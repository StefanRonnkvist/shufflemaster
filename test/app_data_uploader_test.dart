import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shufflemaster/app_data_uploader.dart';

void main() {
  test('uploads current app metadata to the configured endpoint', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Shuffle Master',
      packageName: 'com.example.shuffle',
      version: '2.3.4',
      buildNumber: '42',
      buildSignature: '',
      installerStore: null,
    );
    Uri? requestedUri;
    Map<String, String>? submittedFields;
    final client = MockClient((request) async {
      requestedUri = request.url;
      submittedFields = request.bodyFields;
      return http.Response('accepted', 200);
    });

    final uploaded = await uploadCurrentAppData(
      client: client,
      now: DateTime(2026, 12, 10),
    );

    expect(uploaded, isTrue);
    expect(requestedUri.toString(), appDataUploadUrl);
    expect(submittedFields, containsPair('developer', 'Stefan Ronnkvist'));
    expect(submittedFields, containsPair('app_name', 'Shuffle Master'));
    expect(
      submittedFields,
      containsPair('package_name', 'com.example.shuffle'),
    );
    expect(submittedFields, containsPair('build_date', '12/10/2026'));
    expect(submittedFields, containsPair('version_number', '2.3.4'));
  });

  test('returns false for an unsuccessful server response', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Shuffle Master',
      packageName: 'com.example.shuffle',
      version: '2.3.4',
      buildNumber: '42',
      buildSignature: '',
      installerStore: null,
    );
    final client = MockClient((_) async => http.Response('failure', 503));

    expect(await uploadCurrentAppData(client: client), isFalse);
  });
}
