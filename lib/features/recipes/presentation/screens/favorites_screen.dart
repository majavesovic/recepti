import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/serbian_plural.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/state_views.dart';
import '../providers/recipe_providers.dart';
import '../widgets/recipe_grid.dart';

/// Favoriti se čitaju isključivo iz lokalne baze – rade bez mreže.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favoriti')),
      body: MaxWidth(
        child: favorites.when(
          loading: () => const LoadingView(),
          error: (error, _) => ErrorView(
            message: errorMessage(error),
            onRetry: () => ref.invalidate(favoritesProvider),
          ),
          data: (recipes) => recipes.isEmpty
              ? MessageView(
                  icon: Icons.favorite_border,
                  title: 'Još nema favorita',
                  message:
                      'Otvorite recept i dodirnite srce. Omiljeni recepti se čuvaju '
                      'na telefonu i dostupni su i bez interneta.',
                  actionLabel: 'Pretraži recepte',
                  onAction: () => context.go(AppRoutes.recipes),
                )
              : RecipeGrid(
                  recipes: recipes,
                  header: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.offline_pin_outlined,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${recipesLabel(recipes.length)} – dostupno bez mreže',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
