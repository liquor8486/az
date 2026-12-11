import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:media_kit/media_kit.dart';

import 'app/app.dart';
import 'app/router.dart';

void main(List<String> args) {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();

  String initialRoute = '/home';
  for (final arg in args) {
    if (arg.startsWith('--route=')) {
      final candidate = arg.substring('--route='.length).trim();
      if (candidate.startsWith('/')) {
        initialRoute = candidate;
      }
    }
  }

  runApp(
    ProviderScope(
      overrides: [initialRouteProvider.overrideWithValue(initialRoute)],
      child: const AzApp(),
    ),
  );
}
