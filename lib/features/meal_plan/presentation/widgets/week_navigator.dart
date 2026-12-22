import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/week_utils.dart';
import '../providers/meal_plan_providers.dart';

/// Izbor nedelje (‹ 21.12. – 27.12.2026. ›). Koristi se na planu i spisku.
class WeekNavigator extends ConsumerWidget {
  const WeekNavigator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final week = ref.watch(selectedWeekProvider);
    final notifier = ref.read(selectedWeekProvider.notifier);
    final isCurrent = WeekUtils.isSameDay(week, WeekUtils.startOfWeek(DateTime.now()));
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Prethodna nedelja',
            onPressed: notifier.previous,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  WeekUtils.weekLabel(week),
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                Text(
                  isCurrent ? 'Ova nedelja' : 'Druga nedelja',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isCurrent
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (!isCurrent)
            IconButton(
              tooltip: 'Ova nedelja',
              onPressed: notifier.goToCurrent,
              icon: const Icon(Icons.today),
            ),
          IconButton(
            tooltip: 'Sledeća nedelja',
            onPressed: notifier.next,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}
