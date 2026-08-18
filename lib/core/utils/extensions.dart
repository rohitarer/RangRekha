import 'package:flutter/material.dart';

/// Common lightweight helpers used across RangRekha.
///
/// Keep this file small. Only utilities that are genuinely
/// reusable across multiple parts of the app should live here.

extension BuildContextExtensions on BuildContext {
  ThemeData get theme =>
      Theme.of(this);

  TextTheme get textTheme =>
      Theme.of(this).textTheme;

  ColorScheme get colorScheme =>
      Theme.of(this).colorScheme;

  MediaQueryData get mediaQuery =>
      MediaQuery.of(this);

  Size get screenSize =>
      MediaQuery.sizeOf(this);

  double get screenWidth =>
      MediaQuery.sizeOf(this).width;

  double get screenHeight =>
      MediaQuery.sizeOf(this).height;

  bool get isPortrait =>
      MediaQuery.orientationOf(this) ==
      Orientation.portrait;

  bool get isLandscape =>
      MediaQuery.orientationOf(this) ==
      Orientation.landscape;

  EdgeInsets get viewPadding =>
      MediaQuery.viewPaddingOf(this);

  EdgeInsets get viewInsets =>
      MediaQuery.viewInsetsOf(this);

  bool get keyboardVisible =>
      MediaQuery.viewInsetsOf(this).bottom > 0;

  NavigatorState get navigator =>
      Navigator.of(this);

  void pop<T extends Object?>([
    T? result,
  ]) {
    Navigator.of(this).pop<T>(
      result,
    );
  }

  Future<T?> push<T extends Object?>(
    Route<T> route,
  ) {
    return Navigator.of(this).push<T>(
      route,
    );
  }

  void showSnackBar(
    String message, {
    Duration duration = const Duration(
      seconds: 2,
    ),
  }) {
    final messenger =
        ScaffoldMessenger.of(this);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
          ),
          duration: duration,
        ),
      );
  }
}

extension NullableBuildContextExtensions
    on BuildContext? {
  bool get isMounted =>
      this?.mounted ?? false;
}

extension StringExtensions on String {
  bool get isBlank =>
      trim().isEmpty;

  bool get isNotBlank =>
      trim().isNotEmpty;

  String get capitalized {
    final value =
        trim();

    if (value.isEmpty) {
      return value;
    }

    if (value.length == 1) {
      return value.toUpperCase();
    }

    return '${value[0].toUpperCase()}${value.substring(1)}';
  }

  String get titleCase {
    final words =
        trim()
            .split(
              RegExp(r'\s+'),
            )
            .where(
              (word) =>
                  word.isNotEmpty,
            );

    return words
        .map(
          (word) =>
              word.capitalized,
        )
        .join(
          ' ',
        );
  }
}

extension IntExtensions on int {
  int clampInt(
    int minimum,
    int maximum,
  ) {
    return clamp(
      minimum,
      maximum,
    ).toInt();
  }

  bool get isPositive =>
      this > 0;

  bool get isNonNegative =>
      this >= 0;
}

extension DoubleExtensions on double {
  double clampDouble(
    double minimum,
    double maximum,
  ) {
    return clamp(
      minimum,
      maximum,
    ).toDouble();
  }

  double get asPercentage =>
      clamp(
        0.0,
        1.0,
      ).toDouble() *
      100.0;
}

extension IterableExtensions<T>
    on Iterable<T> {
  T? get firstOrNull {
    if (isEmpty) {
      return null;
    }

    return first;
  }

  T? get lastOrNull {
    if (isEmpty) {
      return null;
    }

    return last;
  }
}

extension ColorExtensions on Color {
  Color withSafeOpacity(
    double opacity,
  ) {
    final alpha =
        (opacity
                    .clamp(
                      0.0,
                      1.0,
                    ) *
                255)
            .round();

    return withAlpha(
      alpha,
    );
  }
}
