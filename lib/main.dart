import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'config/brand.dart';
import 'screens/splash_screen.dart';
import 'services/sound_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock portrait mode for consistent mobile arcade ergonomics
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: BrandConfig.bgDark,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final storage = await StorageService.init();
  final sound = SoundService(storage)..preload();

  runApp(ProSnakeApp(storage: storage, sound: sound));
}

class ProSnakeApp extends StatelessWidget {
  const ProSnakeApp({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: BrandConfig.appName,
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: BrandConfig.bgDark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: BrandConfig.emerald,
          brightness: Brightness.dark,
          surface: BrandConfig.bgCard,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: BrandConfig.bgDark,
          foregroundColor: BrandConfig.textPrimary,
          elevation: 0,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: BrandConfig.bgCard,
          contentTextStyle: const TextStyle(color: BrandConfig.textPrimary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          behavior: SnackBarBehavior.floating,
        ),
      ),
      home: SplashScreen(storage: storage, sound: sound),
    );
  }
}
