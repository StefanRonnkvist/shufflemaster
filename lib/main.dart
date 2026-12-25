import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'app/shuffle_master_app.dart';
import 'services/app_data_reporter.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(uploadCurrentAppData());
  runApp(const ShuffleMasterApp());
}
