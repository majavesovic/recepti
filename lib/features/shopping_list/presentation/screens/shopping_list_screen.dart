import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/serbian_plural.dart';
import '../../../../core/utils/week_utils.dart';
import '../../../../core/widgets/responsive.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../meal_plan/presentation/providers/meal_plan_providers.dart';
import '../../../meal_plan/presentation/widgets/week_navigator.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/services/shopping_list_formatter.dart';
import '../providers/shopping_list_providers.dart';

class ShoppingListScreen extends ConsumerWidget {
  const ShoppingListScreen({super.key});

  Future<void> _share(WidgetRef ref, List<ShoppingItem> items) async {
    final week = ref.read(selectedWeekProvider);
    final text = ShoppingListFormatter.toShareText(
      'Spisak za kupovinu (${WeekUtils.weekLabel(week)})',
      items,
    );
    await Share.share(text, subject: 'Spisak za kupovinu');
  }

  Future<void> _addManual(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _AddItemDialog(),
    );
    if (name != null && name.trim().isNotEmpty) {
      await ref.read(shoppingListProvider.notifier).addManual(name);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(shoppingListProvider);
    final items = list.valueOrNull ?? const <ShoppingItem>[];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spisak za kupovinu'),
        actions: [
          IconButton(
            tooltip: 'Podeli spisak',
            icon: const Icon(Icons.share_outlined),
            onPressed: items.isEmpty ? null : () => _share(ref, items),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'reset') {
                ref.read(shoppingListProvider.notifier).resetChecks();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'reset', child: Text('Poništi čekiranja')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addManual(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Stavka'),
      ),
      body: MaxWidth(
        maxWidth: 800,
        child: Column(
          children: [
            const WeekNavigator(),
            const Divider(height: 1),
            Expanded(
              child: list.when(
                loading: () => const LoadingView(),
                error: (error, _) => ErrorView(
                  message: errorMessage(error),
                  onRetry: () => ref.invalidate(shoppingListProvider),
                ),
                data: (items) => items.isEmpty
                    ? MessageView(
                        icon: Icons.shopping_basket_outlined,
                        title: 'Spisak je prazan',
                        message: 'Dodajte recepte u plan za ovu nedelju – sastojci '
                            'se automatski sabiraju ovde.',
                        actionLabel: 'Otvori plan',
                        onAction: () => context.go(AppRoutes.plan),
                      )
                    : _ShoppingListView(items: items),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShoppingListView extends ConsumerWidget {
  const _ShoppingListView({required this.items});

  final List<ShoppingItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final toBuy = items.where((i) => !i.checked).toList();
    final bought = items.where((i) => i.checked).toList();
    final progress = items.isEmpty ? 0.0 : bought.length / items.length;

    return ListView(
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kupljeno ${bought.length} od ${items.length} '
                '${pluralSr(items.length, 'stavke', 'stavke', 'stavki')}',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
            ],
          ),
        ),
        for (final item in toBuy) _ItemTile(item: item),
        if (bought.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text('Kupljeno', style: theme.textTheme.titleSmall),
          ),
          for (final item in bought) _ItemTile(item: item),
        ],
      ],
    );
  }
}

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item});

  final ShoppingItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final notifier = ref.read(shoppingListProvider.notifier);
    final amount = item.amountLabel;
    final subtitleParts = [
      if (amount.isNotEmpty) amount,
      if (item.recipeNames.isNotEmpty) item.recipeNames.join(', '),
      if (item.isManual) 'dodato ručno',
    ];

    return CheckboxListTile(
      value: item.checked,
      onChanged: (_) => notifier.toggle(item),
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        item.name,
        style: item.checked
            ? theme.textTheme.bodyLarge?.copyWith(
                decoration: TextDecoration.lineThrough,
                color: theme.colorScheme.onSurfaceVariant,
              )
            : theme.textTheme.bodyLarge,
      ),
      subtitle: subtitleParts.isEmpty
          ? null
          : Text(subtitleParts.join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
      secondary: item.isManual
          ? IconButton(
              tooltip: 'Obriši stavku',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => notifier.removeManual(item),
            )
          : null,
    );
  }
}

/// Dijalog za ručno dodavanje stavke (sam upravlja svojim kontrolerom).
class _AddItemDialog extends StatefulWidget {
  const _AddItemDialog();

  @override
  State<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends State<_AddItemDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nova stavka'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(
          hintText: 'npr. hleb, deterdžent',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Otkaži'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Dodaj'),
        ),
      ],
    );
  }
}
