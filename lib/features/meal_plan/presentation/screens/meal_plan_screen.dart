import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/serbian_plural.dart';
import '../../../../core/utils/week_utils.dart';
import '../../../../core/widgets/recipe_image.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/servings_stepper.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../recipes/presentation/providers/recipe_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/plan_entry.dart';
import '../providers/meal_plan_providers.dart';
import '../widgets/week_navigator.dart';

class MealPlanScreen extends ConsumerWidget {
  const MealPlanScreen({super.key});

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final week = ref.read(selectedWeekProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Obrisati plan?'),
        content: Text(
          'Svi obroci za nedelju ${WeekUtils.weekLabel(week)} biće uklonjeni '
          'zajedno sa čekiranim stavkama spiska.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Otkaži'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Obriši'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(mealPlanControllerProvider).clearWeek(week);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(weekPlanProvider);
    final hasEntries = plan.valueOrNull?.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Plan obroka'),
        actions: [
          if (hasEntries)
            IconButton(
              tooltip: 'Obriši plan nedelje',
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () => _confirmClear(context, ref),
            ),
          IconButton(
            tooltip: 'Spisak za kupovinu',
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => context.go(AppRoutes.shopping),
          ),
        ],
      ),
      body: MaxWidth(
        child: Column(
          children: [
            const WeekNavigator(),
            const Divider(height: 1),
            Expanded(
              child: plan.when(
                loading: () => const LoadingView(),
                error: (error, _) => ErrorView(
                  message: errorMessage(error),
                  onRetry: () => ref.invalidate(weekPlanProvider),
                ),
                data: (entries) => _WeekView(entries: entries),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeekView extends StatelessWidget {
  const _WeekView({required this.entries});

  final List<PlanEntry> entries;

  @override
  Widget build(BuildContext context) {
    final cards = [
      for (var day = 0; day < 7; day++)
        _DayCard(
          dayIndex: day,
          entries: entries.where((e) => e.dayIndex == day).toList(),
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : constraints.maxWidth >= 600
                ? 2
                : 1;
        if (columns == 1) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            children: cards,
          );
        }
        final rows = <Widget>[];
        for (var i = 0; i < cards.length; i += columns) {
          rows.add(
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var j = i; j < i + columns; j++)
                  Expanded(child: j < cards.length ? cards[j] : const SizedBox()),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
          children: rows,
        );
      },
    );
  }
}

class _DayCard extends ConsumerWidget {
  const _DayCard({required this.dayIndex, required this.entries});

  final int dayIndex;
  final List<PlanEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final week = ref.watch(selectedWeekProvider);
    final date = WeekUtils.dayOfWeek(week, dayIndex);
    final isToday = WeekUtils.isSameDay(date, DateTime.now());

    return Card(
      margin: const EdgeInsets.all(4),
      shape: isToday
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.primary, width: 2),
            )
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Row(
                children: [
                  Text(WeekUtils.dayNames[dayIndex], style: theme.textTheme.titleMedium),
                  const SizedBox(width: 8),
                  Text(
                    WeekUtils.formatDate(date),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const Spacer(),
                  if (isToday)
                    Text(
                      'Danas',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                ],
              ),
            ),
            for (final type in MealType.values)
              _MealSlot(
                dayIndex: dayIndex,
                mealType: type,
                entries: entries.where((e) => e.mealType == type).toList(),
              ),
          ],
        ),
      ),
    );
  }
}

class _MealSlot extends ConsumerWidget {
  const _MealSlot({
    required this.dayIndex,
    required this.mealType,
    required this.entries,
  });

  final int dayIndex;
  final MealType mealType;
  final List<PlanEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 4, 0),
          child: Row(
            children: [
              Text(
                mealType.label,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Dodaj recept – ${mealType.label.toLowerCase()}',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _pickRecipe(context, ref),
              ),
            ],
          ),
        ),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
            child: Text(
              'Nije planirano',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final entry in entries) _EntryTile(entry: entry),
      ],
    );
  }

  Future<void> _pickRecipe(BuildContext context, WidgetRef ref) async {
    final week = ref.read(selectedWeekProvider);
    final servings = ref.read(defaultServingsProvider);
    final recipeId = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _FavoritePickerSheet(),
    );
    if (recipeId == null) return;
    if (recipeId == _FavoritePickerSheet.searchResult) {
      if (context.mounted) context.go(AppRoutes.recipes);
      return;
    }
    try {
      await ref.read(mealPlanControllerProvider).addCachedRecipe(
            recipeId: recipeId,
            weekStart: week,
            dayIndex: dayIndex,
            mealType: mealType,
            servings: servings,
          );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMessage(e))));
      }
    }
  }
}

class _EntryTile extends ConsumerWidget {
  const _EntryTile({required this.entry});

  final PlanEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(mealPlanControllerProvider);
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 16, right: 4),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: RecipeImage(url: entry.thumbUrl, width: 48, height: 48),
      ),
      title: Text(entry.recipeName, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(servingsLabel(entry.servings)),
      onTap: () => context.push(AppRoutes.recipe(entry.recipeId)),
      trailing: PopupMenuButton<String>(
        tooltip: 'Opcije',
        onSelected: (value) async {
          switch (value) {
            case 'servings':
              final newServings = await _askServings(context, entry.servings);
              if (newServings != null && entry.id != null) {
                await controller.updateServings(entry.id!, newServings);
              }
            case 'remove':
              if (entry.id != null) await controller.remove(entry.id!);
          }
        },
        itemBuilder: (context) => const [
          PopupMenuItem(
            value: 'servings',
            child: ListTile(leading: Icon(Icons.people_outline), title: Text('Porcije')),
          ),
          PopupMenuItem(
            value: 'remove',
            child: ListTile(leading: Icon(Icons.delete_outline), title: Text('Ukloni')),
          ),
        ],
      ),
    );
  }

  Future<int?> _askServings(BuildContext context, int current) {
    var value = current;
    return showDialog<int>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Broj porcija'),
          content: ServingsStepper(
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Otkaži'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, value),
              child: const Text('Sačuvaj'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Izbor recepta iz favorita (radi bez mreže).
class _FavoritePickerSheet extends ConsumerWidget {
  const _FavoritePickerSheet();

  static const searchResult = '__search__';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favorites = ref.watch(favoritesProvider);
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text('Izaberite iz favorita', style: theme.textTheme.titleLarge),
          ),
          Flexible(
            child: favorites.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: LoadingView(),
              ),
              error: (error, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text(errorMessage(error)),
              ),
              data: (recipes) => recipes.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Nemate favorite. Pronađite recept u pretrazi i dodajte ga '
                        'u plan dugmetom „Dodaj u plan”.',
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: recipes.length,
                      itemBuilder: (context, index) {
                        final recipe = recipes[index];
                        return ListTile(
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: RecipeImage(url: recipe.thumbUrl, width: 48, height: 48),
                          ),
                          title: Text(recipe.name),
                          onTap: () => Navigator.pop(context, recipe.id),
                        );
                      },
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: OutlinedButton.icon(
              onPressed: () => Navigator.pop(context, searchResult),
              icon: const Icon(Icons.search),
              label: const Text('Pretraži sve recepte'),
            ),
          ),
        ],
      ),
    );
  }
}
