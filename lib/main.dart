import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'services/app_data_reporter.dart';
import 'shuffle_master_app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(uploadCurrentAppData());
  runApp(const ShuffleMasterApp());
}
