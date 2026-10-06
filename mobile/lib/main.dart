import 'package:flutter/material.dart';

import 'app.dart';
import 'core/providers/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.I.load();
  runApp(const BahbashinApp());
}
