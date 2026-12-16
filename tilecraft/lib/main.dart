import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/splash_screen.dart';
import 'services/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const TilecraftApp());
}

class TilecraftApp extends StatefulWidget {
  const TilecraftApp({super.key});

  @override
  State<TilecraftApp> createState() => _TilecraftAppState();
}

class _TilecraftAppState extends State<TilecraftApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _state,
      builder: (_, __) {
        return MaterialApp(
          title: 'Tilecraft',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _state.matchPhoneTheme ? ThemeMode.system : ThemeMode.light,
          home: SplashScreen(state: _state),
        );
      },
    );
  }
}
