import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/week_utils.dart';
import '../../../../core/widgets/servings_stepper.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../domain/entities/plan_entry.dart';
import '../providers/meal_plan_providers.dart';

/// Otvara donji panel za dodavanje recepta u nedeljni plan.
Future<void> showAddToPlanSheet(
  BuildContext context, {
  required Recipe recipe,
  required int initialServings,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => AddToPlanSheet(recipe: recipe, initialServings: initialServings),
  );
}

class AddToPlanSheet extends ConsumerStatefulWidget {
  const AddToPlanSheet({
    super.key,
    required this.recipe,
    required this.initialServings,
  });

  final Recipe recipe;
  final int initialServings;

  @override
  ConsumerState<AddToPlanSheet> createState() => _AddToPlanSheetState();
}

class _AddToPlanSheetState extends ConsumerState<AddToPlanSheet> {
  late DateTime _week;
  late int _day;
  late int _servings;
  MealType _mealType = MealType.lunch;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _week = WeekUtils.startOfWeek(now);
    _day = now.weekday - 1;
    _servings = widget.initialServings;
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    try {
      await ref.read(mealPlanControllerProvider).addRecipe(
            recipe: widget.recipe,
            weekStart: _week,
            dayIndex: _day,
            mealType: _mealType,
            servings: _servings,
          );
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '${widget.recipe.name} → ${WeekUtils.dayNames[_day]}, ${_mealType.label.toLowerCase()}',
          ),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Dodaj u plan obroka', style: theme.textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(
            widget.recipe.name,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              IconButton(
                tooltip: 'Prethodna nedelja',
                onPressed: () => setState(() => _week = WeekUtils.addWeeks(_week, -1)),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  WeekUtils.weekLabel(_week),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: 'Sledeća nedelja',
                onPressed: () => setState(() => _week = WeekUtils.addWeeks(_week, 1)),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Dan', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < 7; i++)
                ChoiceChip(
                  label: Text(
                    '${WeekUtils.shortDayNames[i]} '
                    '${WeekUtils.formatDate(WeekUtils.dayOfWeek(_week, i))}',
                  ),
                  selected: _day == i,
                  onSelected: (_) => setState(() => _day = i),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Obrok', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<MealType>(
              segments: [
                for (final type in MealType.values)
                  ButtonSegment(value: type, label: Text(type.label)),
              ],
              selected: {_mealType},
              onSelectionChanged: (s) => setState(() => _mealType = s.first),
            ),
          ),
          const SizedBox(height: 16),
          Text('Porcije', style: theme.textTheme.labelLarge),
          const SizedBox(height: 8),
          ServingsStepper(
            value: _servings,
            onChanged: (v) => setState(() => _servings = v),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check),
              label: const Text('Dodaj u plan'),
            ),
          ),
        ],
      ),
    );
  }
}
