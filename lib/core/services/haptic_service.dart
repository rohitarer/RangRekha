import 'package:flutter/services.dart';

/// Small wrapper around Flutter haptic feedback.
///
/// Keeping haptics behind a service means GameplayScreen does not need
/// to know which platform API should be called for each game event.
class HapticService {
  HapticService._();

  static final HapticService instance = HapticService._();

  bool _enabled = true;

  bool get enabled => _enabled;

  /// Sync this with SettingsController when the app/settings initialize.
  void setEnabled(bool enabled) {
    _enabled = enabled;
  }

  /// Very light feedback for magnetic snapping onto a dot.
  Future<void> snap() async {
    if (!_enabled) return;

    await HapticFeedback.selectionClick();
  }

  /// Feedback for successfully completing one Rangoli path.
  Future<void> pathComplete() async {
    if (!_enabled) return;

    await HapticFeedback.lightImpact();
  }

  /// Feedback for an invalid or incomplete stroke.
  Future<void> mistake() async {
    if (!_enabled) return;

    await HapticFeedback.mediumImpact();
  }

  /// Stronger feedback when the whole Rangoli is completed.
  Future<void> levelComplete() async {
    if (!_enabled) return;

    await HapticFeedback.heavyImpact();
  }

  /// Standard button/select feedback.
  Future<void> buttonTap() async {
    if (!_enabled) return;

    await HapticFeedback.selectionClick();
  }
}
