import 'package:flutter/material.dart';

import '../screens/gameplay/gameplay_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/levels/level_map_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';

/// Central navigation configuration for RangRekha.
///
/// Keeping route names here avoids scattering raw route strings
/// throughout the application.
abstract final class AppRoutes {
  AppRoutes._();

  static const String splash = '/';
  static const String home = '/home';
  static const String levels = '/levels';
  static const String gameplay = '/gameplay';
  static const String settings = '/settings';

  /// Creates routes used by MaterialApp.onGenerateRoute.
  static Route<dynamic> generateRoute(
    RouteSettings routeSettings,
  ) {
    switch (routeSettings.name) {
      case splash:
        return _pageRoute(
          settings: routeSettings,
          child: const SplashScreen(),
        );

      case home:
        return _pageRoute(
          settings: routeSettings,
          child: const HomeScreen(),
        );

      case levels:
        return _pageRoute(
          settings: routeSettings,
          child: const LevelMapScreen(),
        );

      case gameplay:
        final arguments = _resolveGameplayArguments(
          routeSettings.arguments,
        );

        if (arguments == null) {
          return _errorRoute(
            routeSettings,
            message:
                'Gameplay requires a valid level number.',
          );
        }

        return _pageRoute(
          settings: routeSettings,
          child: GameplayScreen(
            levelNumber: arguments.levelNumber,
            gridSize: arguments.gridSize,
            referenceAsset:
                arguments.referenceAsset,
          ),
        );

      case settings:
        return _pageRoute(
          settings: routeSettings,
          child: const SettingsScreen(),
        );

      default:
        return _errorRoute(
          routeSettings,
          message:
              'Route "${routeSettings.name}" was not found.',
        );
    }
  }

  /// Convenient helper for opening a gameplay level.
  static Future<T?> openGameplay<T>(
    BuildContext context, {
    required int levelNumber,
    int? gridSize,
    String? referenceAsset,
    bool replace = false,
  }) {
    final arguments = GameplayRouteArguments(
      levelNumber: levelNumber,
      gridSize: gridSize,
      referenceAsset: referenceAsset,
    );

    if (replace) {
      return Navigator.of(context)
          .pushReplacementNamed<T, dynamic>(
        gameplay,
        arguments: arguments,
      );
    }

    return Navigator.of(context).pushNamed<T>(
      gameplay,
      arguments: arguments,
    );
  }

  /// Opens the campaign level map.
  static Future<T?> openLevels<T>(
    BuildContext context, {
    bool replace = false,
  }) {
    if (replace) {
      return Navigator.of(context)
          .pushReplacementNamed<T, dynamic>(
        levels,
      );
    }

    return Navigator.of(context).pushNamed<T>(
      levels,
    );
  }

  /// Opens the settings screen.
  static Future<T?> openSettings<T>(
    BuildContext context,
  ) {
    return Navigator.of(context).pushNamed<T>(
      settings,
    );
  }

  /// Returns to the home screen while removing screens above it.
  static void goHome(
    BuildContext context,
  ) {
    Navigator.of(context).pushNamedAndRemoveUntil(
      home,
      (route) => false,
    );
  }

  static GameplayRouteArguments?
      _resolveGameplayArguments(
    Object? arguments,
  ) {
    if (arguments is GameplayRouteArguments) {
      return arguments;
    }

    /// Allows simple calls such as:
    ///
    /// Navigator.pushNamed(
    ///   context,
    ///   AppRoutes.gameplay,
    ///   arguments: 5,
    /// );
    if (arguments is int && arguments > 0) {
      return GameplayRouteArguments(
        levelNumber: arguments,
      );
    }

    /// Also supports Map arguments if needed by older code.
    if (arguments is Map) {
      final levelNumber =
          arguments['levelNumber'];

      if (levelNumber is! int ||
          levelNumber <= 0) {
        return null;
      }

      final gridSize =
          arguments['gridSize'];

      final referenceAsset =
          arguments['referenceAsset'];

      return GameplayRouteArguments(
        levelNumber: levelNumber,
        gridSize:
            gridSize is int ? gridSize : null,
        referenceAsset:
            referenceAsset is String
                ? referenceAsset
                : null,
      );
    }

    return null;
  }

  static MaterialPageRoute<T> _pageRoute<T>({
    required RouteSettings settings,
    required Widget child,
  }) {
    return MaterialPageRoute<T>(
      settings: settings,
      builder: (_) => child,
    );
  }

  static Route<dynamic> _errorRoute(
    RouteSettings settings, {
    required String message,
  }) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'RangRekha',
            ),
          ),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(
                24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .bodyLarge,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context)
                          .pushNamedAndRemoveUntil(
                        home,
                        (route) => false,
                      );
                    },
                    child: const Text(
                      'GO HOME',
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Arguments passed when opening [GameplayScreen].
class GameplayRouteArguments {
  const GameplayRouteArguments({
    required this.levelNumber,
    this.gridSize,
    this.referenceAsset,
  }) : assert(
          levelNumber > 0,
          'levelNumber must be greater than zero.',
        );

  final int levelNumber;

  /// Legacy compatibility with the existing GameplayScreen.
  final int? gridSize;

  /// Optional fallback reference asset.
  final String? referenceAsset;
}
