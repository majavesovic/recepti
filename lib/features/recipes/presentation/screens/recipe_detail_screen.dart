import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/widgets/recipe_image.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/servings_stepper.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../meal_plan/presentation/widgets/add_to_plan_sheet.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/services/measure_parser.dart';
import '../providers/recipe_providers.dart';
import '../widgets/category_labels.dart';

class RecipeDetailScreen extends ConsumerStatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  ConsumerState<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends ConsumerState<RecipeDetailScreen> {
  int? _servings;

  @override
  Widget build(BuildContext context) {
    final recipe = ref.watch(recipeDetailProvider(widget.recipeId));
    return recipe.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (error, _) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          message: errorMessage(error),
          onRetry: () => ref.invalidate(recipeDetailProvider(widget.recipeId)),
        ),
      ),
      data: _buildRecipe,
    );
  }

  Widget _buildRecipe(Recipe recipe) {
    final theme = Theme.of(context);
    final int defaultServings = ref.watch(defaultServingsProvider);
    final int servings = _servings ?? defaultServings;
    final factor = servings / AppConstants.baseServings;
    final isFavorite = ref.watch(isFavoriteProvider(recipe.id));
    final steps = recipe.steps;

    final ingredients = _IngredientsCard(recipe: recipe, factor: factor);
    final instructions = _StepsCard(steps: steps);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAddToPlanSheet(
          context,
          recipe: recipe,
          initialServings: servings,
        ),
        icon: const Icon(Icons.event_available),
        label: const Text('Dodaj u plan'),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton.filledTonal(
                tooltip: 'Nazad',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.pop(),
              ),
            ),
            actions: [
              IconButton.filledTonal(
                tooltip: isFavorite ? 'Ukloni iz favorita' : 'Dodaj u favorite',
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? theme.colorScheme.error : null,
                ),
                onPressed: () => _toggleFavorite(recipe),
              ),
              IconButton.filledTonal(
                tooltip: 'Podeli recept',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => Share.share(
                  _shareText(recipe, servings, factor),
                  subject: recipe.name,
                ),
              ),
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: RecipeImage(url: recipe.thumbUrl),
            ),
          ),
          SliverToBoxAdapter(
            child: MaxWidth(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 96),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.name, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (recipe.category != null)
                          Chip(
                            avatar: const Icon(Icons.category_outlined, size: 18),
                            label: Text(categoryLabel(recipe.category!)),
                          ),
                        if (recipe.area != null)
                          Chip(
                            avatar: const Icon(Icons.public, size: 18),
                            label: Text(recipe.area!),
                          ),
                        for (final tag in recipe.tags.take(4)) Chip(label: Text('#$tag')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('Broj porcija', style: theme.textTheme.titleSmall),
                                Text(
                                  'Količine su preračunate (recept je za '
                                  '${AppConstants.baseServings} osobe)',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            ServingsStepper(
                              value: servings,
                              onChanged: (v) => setState(() => _servings = v),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (Breakpoints.isExpanded(context))
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 2, child: ingredients),
                          const SizedBox(width: 16),
                          Expanded(flex: 3, child: instructions),
                        ],
                      )
                    else ...[
                      ingredients,
                      const SizedBox(height: 16),
                      instructions,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleFavorite(Recipe recipe) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final nowFavorite = await ref.read(favoritesProvider.notifier).toggle(recipe);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            nowFavorite
                ? 'Dodato u favorite – recept je dostupan i bez mreže.'
                : 'Uklonjeno iz favorita.',
          ),
        ),
      );
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  String _shareText(Recipe recipe, int servings, double factor) {
    final buffer = StringBuffer()
      ..writeln(recipe.name)
      ..writeln()
      ..writeln('Sastojci ($servings porc.):');
    for (final ingredient in recipe.ingredients) {
      final measure = MeasureParser.scale(ingredient.measure, factor);
      buffer.writeln('• ${ingredient.name}${measure.isEmpty ? '' : ' – $measure'}');
    }
    final steps = recipe.steps;
    if (steps.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Priprema:');
      for (var i = 0; i < steps.length; i++) {
        buffer.writeln('${i + 1}. ${steps[i]}');
      }
    }
    return buffer.toString();
  }
}

class _IngredientsCard extends StatelessWidget {
  const _IngredientsCard({required this.recipe, required this.factor});

  final Recipe recipe;
  final double factor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text(
                'Sastojci (${recipe.ingredients.length})',
                style: theme.textTheme.titleMedium,
              ),
            ),
            for (final ingredient in recipe.ingredients)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Icon(Icons.circle, size: 8, color: theme.colorScheme.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(ingredient.name, style: theme.textTheme.bodyLarge)),
                    const SizedBox(width: 12),
                    Flexible(
                      child: Text(
                        MeasureParser.scale(ingredient.measure, factor),
                        textAlign: TextAlign.end,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.steps});

  final List<String> steps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Priprema', style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            if (steps.isEmpty) const Text('Uputstvo nije dostupno.'),
            for (var i = 0; i < steps.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        '${i + 1}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(steps[i], style: theme.textTheme.bodyLarge)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
