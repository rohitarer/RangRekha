import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app_theme.dart';
import '../screens/splash/splash_screen.dart';
import '../state/progress_controller.dart';
import '../state/settings_controller.dart';

class RangoliApp extends StatelessWidget {
  const RangoliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<ProgressController>(
          create: (_) => ProgressController()..initialize(),
        ),
        ChangeNotifierProvider<SettingsController>(
          create: (_) => SettingsController()..initialize(),
        ),
      ],
      child: MaterialApp(
        title: 'RangRekha: Rangoli Puzzle',

        debugShowCheckedModeBanner: false,

        theme: AppTheme.lightTheme,

        home: const SplashScreen(),

        builder: (context, child) {
          final mediaQuery = MediaQuery.of(context);

          return MediaQuery(
            data: mediaQuery.copyWith(
              textScaler: mediaQuery.textScaler.clamp(
                minScaleFactor: 0.85,
                maxScaleFactor: 1.30,
              ),
            ),
            child: child ?? const SizedBox.shrink(),
          );
        },
      ),
    );
  }
}