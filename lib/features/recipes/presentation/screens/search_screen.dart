import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/serbian_plural.dart';
import '../../../../core/widgets/recipe_image.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/state_views.dart';
import '../../domain/entities/recipe_category.dart';
import '../../domain/entities/search_query.dart';
import '../providers/recipe_providers.dart';
import '../widgets/category_labels.dart';
import '../widgets/recipe_grid.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    FocusScope.of(context).unfocus();
    ref.read(searchQueryProvider.notifier).submitText(value);
  }

  void _clear() {
    _controller.clear();
    ref.read(searchQueryProvider.notifier).submitText('');
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final notifier = ref.read(searchQueryProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recepti'),
        actions: [
          IconButton(
            tooltip: 'Podešavanja',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: MaxWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SearchBar(
                controller: _controller,
                hintText: query.mode == SearchMode.name
                    ? 'Naziv recepta (npr. pasta, chicken)'
                    : 'Sastojak na engleskom (npr. garlic, salmon)',
                leading: const Icon(Icons.search),
                trailing: [
                  ListenableBuilder(
                    listenable: _controller,
                    builder: (context, _) => _controller.text.isEmpty
                        ? const SizedBox.shrink()
                        : IconButton(
                            tooltip: 'Obriši',
                            icon: const Icon(Icons.close),
                            onPressed: _clear,
                          ),
                  ),
                ],
                textInputAction: TextInputAction.search,
                onSubmitted: _submit,
              ),
            ),
            _FiltersBar(query: query),
            const Divider(height: 1),
            Expanded(
              child: query.isEmpty
                  ? _DiscoverView(onCategory: notifier.toggleCategory)
                  : const _ResultsView(),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltersBar extends ConsumerWidget {
  const _FiltersBar({required this.query});

  final SearchQuery query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(searchQueryProvider.notifier);
    final categories = ref.watch(categoriesProvider).valueOrNull ?? const <RecipeCategory>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              SegmentedButton<SearchMode>(
                segments: [
                  for (final mode in SearchMode.values)
                    ButtonSegment(value: mode, label: Text(mode.label)),
                ],
                selected: {query.mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => notifier.setMode(s.first),
              ),
              const SizedBox(width: 12),
              for (final diet in DietFilter.values.skip(1)) ...[
                FilterChip(
                  avatar: const Icon(Icons.eco_outlined, size: 18),
                  label: Text(diet.label),
                  selected: query.diet == diet,
                  onSelected: (selected) =>
                      notifier.setDiet(selected ? diet : DietFilter.all),
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        if (categories.isNotEmpty)
          SizedBox(
            height: 56,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = categories[index].name;
                return FilterChip(
                  label: Text(categoryLabel(category)),
                  selected: query.category == category,
                  onSelected: (_) => notifier.toggleCategory(category),
                );
              },
            ),
          )
        else
          const SizedBox(height: 8),
      ],
    );
  }
}

class _ResultsView extends ConsumerWidget {
  const _ResultsView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);
    return results.when(
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(
        message: errorMessage(error),
        onRetry: () => ref.invalidate(searchResultsProvider),
        secondaryLabel: 'Otvori favorite',
        onSecondary: () => context.go(AppRoutes.favorites),
      ),
      data: (recipes) {
        if (recipes.isEmpty) {
          return MessageView(
            icon: Icons.search_off,
            title: 'Nema rezultata',
            message:
                'Pokušajte drugi pojam, promenite filtere ili pretražite po sastojku.',
            actionLabel: 'Poništi filtere',
            onAction: () => ref.read(searchQueryProvider.notifier).reset(),
          );
        }
        return RecipeGrid(
          recipes: recipes,
          header: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              'Pronađeno: ${recipesLabel(recipes.length)}',
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        );
      },
    );
  }
}

/// Početni prikaz bez upita: predlog dana i kategorije.
class _DiscoverView extends ConsumerWidget {
  const _DiscoverView({required this.onCategory});

  final ValueChanged<String> onCategory;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text('Predlog za danas', style: theme.textTheme.titleMedium),
                ),
                IconButton(
                  tooltip: 'Drugi predlog',
                  icon: const Icon(Icons.refresh),
                  onPressed: () => ref.invalidate(randomRecipeProvider),
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: _RandomRecipeCard()),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
            child: Text('Kategorije', style: theme.textTheme.titleMedium),
          ),
        ),
        categories.when(
          loading: () => const SliverToBoxAdapter(
            child: Padding(padding: EdgeInsets.all(32), child: LoadingView()),
          ),
          error: (error, _) => SliverToBoxAdapter(
            child: ErrorView(
              message: errorMessage(error),
              onRetry: () => ref.invalidate(categoriesProvider),
              secondaryLabel: 'Otvori favorite',
              onSecondary: () => context.go(AppRoutes.favorites),
            ),
          ),
          data: (list) => SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 200,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 1.25,
              ),
              itemCount: list.length,
              itemBuilder: (context, index) => _CategoryTile(
                category: list[index],
                onTap: () => onCategory(list[index].name),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RandomRecipeCard extends ConsumerWidget {
  const _RandomRecipeCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final random = ref.watch(randomRecipeProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 200,
          child: random.when(
            loading: () => const LoadingView(),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Predlog nije dostupan bez mreže. Vaši favoriti i plan rade i offline.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
            data: (recipe) => InkWell(
              onTap: () => context.push(AppRoutes.recipe(recipe.id)),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  RecipeImage(url: recipe.thumbUrl),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black87],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleLarge?.copyWith(color: Colors.white),
                        ),
                        if (recipe.category != null)
                          Text(
                            [categoryLabel(recipe.category!), recipe.area ?? '']
                                .where((s) => s.isNotEmpty)
                                .join(' · '),
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                          ),
                      ],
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

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.onTap});

  final RecipeCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: RecipeImage(url: category.thumbUrl, fit: BoxFit.contain),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(categoryLabel(category.name), style: theme.textTheme.labelLarge),
            ),
          ],
        ),
      ),
    );
  }
}
