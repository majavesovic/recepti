import '../../domain/entities/plan_entry.dart';
import '../../domain/repositories/meal_plan_repository.dart';
import '../datasources/meal_plan_local_data_source.dart';

class MealPlanRepositoryImpl implements MealPlanRepository {
  MealPlanRepositoryImpl(this._local);

  final MealPlanLocalDataSource _local;

  @override
  Future<List<PlanEntry>> getWeek(DateTime weekStart) => _local.getWeek(weekStart);

  @override
  Future<void> addEntry(PlanEntry entry) => _local.insert(entry);

  @override
  Future<void> updateServings(int entryId, int servings) =>
      _local.updateServings(entryId, servings);

  @override
  Future<void> removeEntry(int entryId) => _local.delete(entryId);

  @override
  Future<void> clearWeek(DateTime weekStart) => _local.deleteWeek(weekStart);
}
