import '../entities/plan_entry.dart';

abstract interface class MealPlanRepository {
  Future<List<PlanEntry>> getWeek(DateTime weekStart);
  Future<void> addEntry(PlanEntry entry);
  Future<void> updateServings(int entryId, int servings);
  Future<void> removeEntry(int entryId);
  Future<void> clearWeek(DateTime weekStart);
}
