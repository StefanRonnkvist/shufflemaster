import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app/shuffle_master_app.dart';
import 'features/privacy/privacy_kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PrivacyKit.captureBootVariables();
  unawaited(PrivacyKit.reportAppData());
  runApp(const ShuffleMasterApp());
}
