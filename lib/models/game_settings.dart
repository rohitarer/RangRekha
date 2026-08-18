import 'package:flutter/foundation.dart';

/// Stores user preferences for RangRekha.
@immutable
class GameSettings {
  const GameSettings({
    this.musicEnabled = true,
    this.soundEnabled = true,
    this.hapticsEnabled = true,
  });

  final bool musicEnabled;
  final bool soundEnabled;
  final bool hapticsEnabled;

  GameSettings copyWith({
    bool? musicEnabled,
    bool? soundEnabled,
    bool? hapticsEnabled,
  }) {
    return GameSettings(
      musicEnabled: musicEnabled ?? this.musicEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'musicEnabled': musicEnabled,
      'soundEnabled': soundEnabled,
      'hapticsEnabled': hapticsEnabled,
    };
  }

  factory GameSettings.fromJson(
    Map<String, dynamic> json,
  ) {
    return GameSettings(
      musicEnabled:
          json['musicEnabled'] as bool? ?? true,
      soundEnabled:
          json['soundEnabled'] as bool? ?? true,
      hapticsEnabled:
          json['hapticsEnabled'] as bool? ?? true,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is GameSettings &&
            other.musicEnabled == musicEnabled &&
            other.soundEnabled == soundEnabled &&
            other.hapticsEnabled == hapticsEnabled;
  }

  @override
  int get hashCode => Object.hash(
        musicEnabled,
        soundEnabled,
        hapticsEnabled,
      );
}