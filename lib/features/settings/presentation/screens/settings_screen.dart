import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/servings_stepper.dart';
import '../../domain/settings_repository.dart';
import '../providers/settings_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final themePreference = ref.watch(themePreferenceProvider);
    final servings = ref.watch(defaultServingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Podešavanja')),
      body: MaxWidth(
        maxWidth: 700,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Izgled', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            SegmentedButton<ThemePreference>(
              segments: const [
                ButtonSegment(
                  value: ThemePreference.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('Sistemska'),
                ),
                ButtonSegment(
                  value: ThemePreference.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Svetla'),
                ),
                ButtonSegment(
                  value: ThemePreference.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Tamna'),
                ),
              ],
              selected: {themePreference},
              onSelectionChanged: (s) =>
                  ref.read(themePreferenceProvider.notifier).change(s.first),
            ),
            const SizedBox(height: 28),
            Text('Podrazumevan broj porcija', style: theme.textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              'Koristi se na detaljima recepta i pri dodavanju u plan.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: ServingsStepper(
                value: servings,
                onChanged: (v) => ref.read(defaultServingsProvider.notifier).change(v),
              ),
            ),
            const SizedBox(height: 28),
            const Divider(),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.restaurant_menu),
              title: Text(AppConstants.appName),
              subtitle: Text('Verzija 1.0.0 · Projekat iz Mobilnih aplikacija, Tema 5'),
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.group_outlined),
              title: Text('Tim'),
              subtitle: Text('Maja Vesović · Kristina Timić'),
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.cloud_outlined),
              title: Text('Izvor recepata'),
              subtitle: Text(
                'TheMealDB (themealdb.com), javni API sa test ključem za razvoj '
                'i edukativnu upotrebu. Recepti su na engleskom jeziku.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
