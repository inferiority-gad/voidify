import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'providers/audio_provider.dart';
import 'providers/navigation_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/search_screen.dart';
import 'theme/voidify_theme.dart';
import 'widgets/amoled_backdrop.dart';
import 'widgets/floating_dock.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const ProviderScope(child: VoidifyApp()));
}

class VoidifyApp extends ConsumerWidget {
  const VoidifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return MaterialApp(
      title: 'Voidify',
      debugShowCheckedModeBanner: false,
      theme: buildVoidifyTheme(settings),
      home: const VoidifyShell(),
    );
  }
}

class VoidifyShell extends ConsumerWidget {
  const VoidifyShell({super.key});

  static const _screens = <Widget>[
    HomeScreen(),
    LibraryScreen(),
    SearchScreen(),
    ProfileSettingsScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);
    final settings = ref.watch(settingsProvider);

    ref.listen<String?>(
      audioPlayerProvider.select((s) => s.errorMessage),
      (prev, next) {
        if (next != null && next != prev) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(next)),
          );
        }
      },
    );

    return Scaffold(
      backgroundColor: VoidifyColors.amoledBlack,
      body: AmoledBackdrop(
        settings: settings,
        child: Stack(
          children: [
            IndexedStack(
              index: selectedTab,
              children: _screens,
            ),
            const Align(
              alignment: Alignment.bottomCenter,
              child: FloatingDock(),
            ),
          ],
        ),
      ),
    );
  }
}
