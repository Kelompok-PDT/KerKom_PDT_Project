import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/auth/token_storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      // No automatic retries: a 401 or a validation error will not fix itself,
      // and a dead backend should show an error, not an endless spinner.
      retry: (_, _) => null,
      overrides: [
        tokenStorageProvider.overrideWithValue(PrefsTokenStorage(prefs)),
      ],
      child: const HelloMondayApp(),
    ),
  );
}
