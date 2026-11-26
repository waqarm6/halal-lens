import 'package:flutter/services.dart';

/// Thin wrapper around platform haptics so call sites read as intent
/// ("lock confirmed") rather than mechanism.
abstract final class Haptics {
  static Future<void> selection() => HapticFeedback.selectionClick();

  static Future<void> light() => HapticFeedback.lightImpact();

  static Future<void> medium() => HapticFeedback.mediumImpact();

  static Future<void> warn() => HapticFeedback.mediumImpact();
}
