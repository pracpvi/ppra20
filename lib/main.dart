import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app/settings_controller.dart';
import 'app/theme.dart';
import 'data/hive_adapters.dart';
import 'state/bookmarks_store.dart';
import 'state/insights_store.dart';
import 'state/library_manager.dart';
import 'state/notes_store.dart';
import 'state/tools_store.dart';
import 'state/update_store.dart';
import 'ui/root_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  if (!Hive.isAdapterRegistered(PPRARuleAdapter().typeId)) {
    Hive.registerAdapter(PPRARuleAdapter());
  }

  // Open frequently used boxes once at startup.
  await Hive.openBox('rules_cache');
  await Hive.openBox('insights');

  final settings = SettingsController();
  await settings.load();

  runApp(PPRAApp(settings: settings));
}

class PPRAApp extends StatelessWidget {
  final SettingsController settings;
  const PPRAApp({super.key, required this.settings});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider(create: (_) => LibraryManager(settings)..loadMetaOnly()),
        ChangeNotifierProvider(create: (_) => BookmarksStore()..load()),
        ChangeNotifierProvider(create: (_) => NotesStore()..load()),
        ChangeNotifierProvider(create: (_) => ToolsStore()),
        ChangeNotifierProvider(create: (_) => UpdateStore()..load()),
        ChangeNotifierProvider(create: (_) => InsightsStore()..load()),
      ],
      child: Consumer<SettingsController>(
        builder: (context, s, _) {
          return MaterialApp(
            title: 'PPRA Navigator',
            theme: buildCorporateTheme(s, brightness: Brightness.light),
            darkTheme: buildCorporateTheme(s, brightness: Brightness.dark),
            themeMode: s.themeMode,
            debugShowCheckedModeBanner: false,
            home: const RootShell(),
          );
        },
      ),
    );
  }
}
