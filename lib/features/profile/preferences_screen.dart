import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/country.dart';
import '../../state/providers.dart';

/// Only settings that materially change the app are kept here.
class PreferencesScreen extends ConsumerWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final prefs = ref.watch(preferencesProvider);
    final controller = ref.read(preferencesProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.sm,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        children: [
          Text('Your app', style: text.displaySmall?.copyWith(fontSize: 38)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'A few essentials. Nothing more.',
            style: text.bodyLarge?.copyWith(color: colors.muted),
          ),
          const SizedBox(height: AppSpacing.xxl),
          _SettingLabel(label: 'MEMBERSHIP'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsSurface(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              leading: const _SettingIcon(
                icon: Icons.workspace_premium_outlined,
              ),
              title: const Text('Halal Lens Premium'),
              subtitle: Text(
                prefs.premiumUnlocked
                    ? 'Membership active'
                    : '3-day free trial',
              ),
              trailing: prefs.premiumUnlocked
                  ? const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.citron,
                    )
                  : const Icon(Icons.chevron_right_rounded),
              onTap: () => context.push(Routes.premium),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingLabel(label: 'LOCATION'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsSurface(
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              leading: const _SettingIcon(icon: Icons.public_rounded),
              title: const Text('Shopping region'),
              subtitle: Text(prefs.country.name),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _pickCountry(context, ref),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingLabel(label: 'APPEARANCE'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsSurface(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.sm),
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {prefs.themeMode},
                showSelectedIcon: false,
                onSelectionChanged: (value) =>
                    controller.setThemeMode(value.first),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingLabel(label: 'PRIVACY'),
          const SizedBox(height: AppSpacing.sm),
          _SettingsSurface(
            child: Column(
              children: [
                const ListTile(
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  leading: _SettingIcon(icon: Icons.lock_outline_rounded),
                  title: Text('Private by default'),
                  subtitle: Text('Scans and history stay on this device'),
                ),
                Divider(height: 1, color: colors.border),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.xs,
                  ),
                  leading: const _SettingIcon(icon: Icons.delete_outline),
                  title: const Text('Clear scan history'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmClearHistory(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _SettingLabel(label: 'ABOUT'),
          const SizedBox(height: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.onyx,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'HALAL LENS',
                  style: TextStyle(
                    color: AppColors.citron,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'A quick ingredient guide, not a religious ruling. Always '
                  'confirm the packaging and certification.',
                  style: text.bodyMedium?.copyWith(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Product data: Halal Open Food Facts · Version 1.0.0',
                  style: text.labelMedium?.copyWith(color: Colors.white54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingLabel extends StatelessWidget {
  const _SettingLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: Theme.of(context).textTheme.labelSmall?.copyWith(
      color: context.colors.muted,
      letterSpacing: 1.2,
    ),
  );
}

class _SettingsSurface extends StatelessWidget {
  const _SettingsSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.xl),
      side: BorderSide(color: context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class _SettingIcon extends StatelessWidget {
  const _SettingIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      color: AppColors.citron,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Icon(icon, color: AppColors.onyx, size: 20),
  );
}

Future<void> _pickCountry(BuildContext context, WidgetRef ref) async {
  final current = ref.read(preferencesProvider).country;
  final selected = await showModalBottomSheet<Country>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _CountrySheet(current: current),
  );
  if (selected != null) {
    await ref.read(preferencesProvider.notifier).setCountry(selected);
  }
}

class _CountrySheet extends StatelessWidget {
  const _CountrySheet({required this.current});

  final Country current;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .72,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            0,
            AppSpacing.sm,
            AppSpacing.lg,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.md,
              ),
              child: Text(
                'Shopping region',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final country in Country.all)
              ListTile(
                selected: country.code == current.code,
                selectedTileColor: AppColors.citron.withValues(alpha: .12),
                leading: const Icon(Icons.location_on_outlined),
                title: Text(country.name),
                trailing: country.code == current.code
                    ? const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.citron,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(country),
              ),
          ],
        ),
      ),
    );
  }
}

Future<void> _confirmClearHistory(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Clear scan history?'),
      content: const Text('This removes all scanned and saved products.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Clear'),
        ),
      ],
    ),
  );
  if (confirmed == true) await ref.read(historyProvider.notifier).clear();
}
