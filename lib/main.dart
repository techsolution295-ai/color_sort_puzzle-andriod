import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'state/app_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final app = AppController();
  await app.hydrate();
  runApp(
    ChangeNotifierProvider.value(
      value: app,
      child: const ColorSortApp(),
    ),
  );
  await app.load();
}
