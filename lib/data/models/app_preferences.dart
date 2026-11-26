import 'package:flutter/material.dart';

import 'country.dart';
import 'rule_set.dart';

/// User-controlled settings surfaced in Preferences and echoed on every result
/// that depends on them.
@immutable
class AppPreferences {
  const AppPreferences({
    this.country = Country.unknown,
    this.ruleSet = RuleSet.general,
    this.themeMode = ThemeMode.system,
    this.notificationsEnabled = false,
    this.onboardingComplete = false,
    this.premiumUnlocked = false,
  });

  final Country country;
  final RuleSet ruleSet;
  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool onboardingComplete;
  final bool premiumUnlocked;

  AppPreferences copyWith({
    Country? country,
    RuleSet? ruleSet,
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? onboardingComplete,
    bool? premiumUnlocked,
  }) {
    return AppPreferences(
      country: country ?? this.country,
      ruleSet: ruleSet ?? this.ruleSet,
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      onboardingComplete: onboardingComplete ?? this.onboardingComplete,
      premiumUnlocked: premiumUnlocked ?? this.premiumUnlocked,
    );
  }

  Map<String, dynamic> toJson() => {
    'country': country.code,
    'ruleSet': ruleSet.id,
    'themeMode': themeMode.name,
    'notifications': notificationsEnabled,
    'onboarding': onboardingComplete,
    'premium': premiumUnlocked,
  };

  factory AppPreferences.fromJson(Map<String, dynamic> json) {
    return AppPreferences(
      country: Country.fromCode(json['country'] as String?),
      ruleSet: RuleSet.fromId(json['ruleSet'] as String?),
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => ThemeMode.system,
      ),
      notificationsEnabled: json['notifications'] == true,
      onboardingComplete: json['onboarding'] == true,
      premiumUnlocked: json['premium'] == true,
    );
  }
}
