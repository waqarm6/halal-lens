import 'package:flutter/material.dart';

/// Semantic color tokens for Halal Lens.
///
/// Direction: "warm editorial utility" - a quiet cream base, deep green ink,
/// living teal for action, amber for ambiguity and red only for explicit harm.
/// Colours are exposed through a [ThemeExtension] so light and dark themes can
/// swap values without any widget hardcoding a hex value.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  static const citron = Color(0xFFDFF56A);
  static const lavender = Color(0xFFDCD6F7);
  static const onyx = Color(0xFF101010);
  static const porcelain = Color(0xFFF6F6F6);

  const AppColors({
    required this.ink,
    required this.inkSoft,
    required this.action,
    required this.softAction,
    required this.background,
    required this.surface,
    required this.review,
    required this.softReview,
    required this.harm,
    required this.softHarm,
    required this.muted,
    required this.border,
    required this.onAction,
  });

  /// Headlines, navigation, key data.
  final Color ink;

  /// Slightly softened ink for secondary headlines.
  final Color inkSoft;

  /// Primary CTA, selected states, links.
  final Color action;

  /// Cards, highlights, success surfaces.
  final Color softAction;

  /// Main canvas; warmer than pure white.
  final Color background;

  /// Elevated card surface.
  final Color surface;

  /// Mushbooh / needs review / caution.
  final Color review;

  /// Tinted surface for review states.
  final Color softReview;

  /// Haram and destructive actions only.
  final Color harm;

  /// Tinted surface for harm states.
  final Color softHarm;

  /// Secondary information.
  final Color muted;

  /// Hairline separators and card outlines.
  final Color border;

  /// Text/icon colour placed on top of [action].
  final Color onAction;

  static const light = AppColors(
    ink: onyx,
    inkSoft: Color(0xFF353535),
    action: Color(0xFF168A58),
    softAction: Color(0xFFE5F3EA),
    background: porcelain,
    surface: Color(0xFFFFFFFF),
    review: Color(0xFF9A681D),
    softReview: Color(0xFFF5EBD8),
    harm: Color(0xFFA83A32),
    softHarm: Color(0xFFF6E5E2),
    muted: Color(0xFF747474),
    border: Color(0xFFE7E7E7),
    onAction: Color(0xFFFFFFFF),
  );

  static const dark = AppColors(
    ink: Color(0xFFF0F2EE),
    inkSoft: Color(0xFFC5CCC7),
    action: Color(0xFF69C5AA),
    softAction: Color(0xFF1A382F),
    background: onyx,
    surface: Color(0xFF191919),
    review: Color(0xFFE0B05F),
    softReview: Color(0xFF382C18),
    harm: Color(0xFFE98B82),
    softHarm: Color(0xFF3B211E),
    muted: Color(0xFF98A19B),
    border: Color(0xFF303030),
    onAction: Color(0xFF071E17),
  );

  @override
  AppColors copyWith({
    Color? ink,
    Color? inkSoft,
    Color? action,
    Color? softAction,
    Color? background,
    Color? surface,
    Color? review,
    Color? softReview,
    Color? harm,
    Color? softHarm,
    Color? muted,
    Color? border,
    Color? onAction,
  }) {
    return AppColors(
      ink: ink ?? this.ink,
      inkSoft: inkSoft ?? this.inkSoft,
      action: action ?? this.action,
      softAction: softAction ?? this.softAction,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      review: review ?? this.review,
      softReview: softReview ?? this.softReview,
      harm: harm ?? this.harm,
      softHarm: softHarm ?? this.softHarm,
      muted: muted ?? this.muted,
      border: border ?? this.border,
      onAction: onAction ?? this.onAction,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      ink: Color.lerp(ink, other.ink, t)!,
      inkSoft: Color.lerp(inkSoft, other.inkSoft, t)!,
      action: Color.lerp(action, other.action, t)!,
      softAction: Color.lerp(softAction, other.softAction, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      review: Color.lerp(review, other.review, t)!,
      softReview: Color.lerp(softReview, other.softReview, t)!,
      harm: Color.lerp(harm, other.harm, t)!,
      softHarm: Color.lerp(softHarm, other.softHarm, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      border: Color.lerp(border, other.border, t)!,
      onAction: Color.lerp(onAction, other.onAction, t)!,
    );
  }
}

/// Convenience access to the Halal Lens palette.
extension AppColorsX on BuildContext {
  AppColors get colors =>
      Theme.of(this).extension<AppColors>() ?? AppColors.light;
}
