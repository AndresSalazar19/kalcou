import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/local_storage/isar_service.dart';
import '../data/models/daily_log.dart';
import '../data/models/food_entry.dart';
import '../data/models/food_item.dart';
import '../../ai_estimation/domain/entities/plate_estimation.dart';

part 'nutrition_repository.g.dart';

@riverpod
NutritionRepository nutritionRepository(NutritionRepositoryRef ref) {
  return NutritionRepository(IsarService.instance.isar);
}

class NutritionRepository {
  final Isar _isar;
  NutritionRepository(this._isar);

  // ── DailyLog ─────────────────────────────────────────────

  Future<DailyLog> getOrCreateLog(DateTime date) async {
    final key = DailyLog.keyFromDate(date);
    return await _isar.writeTxn(() async {
      final existing = await _isar.dailyLogs
          .where()
          .dateKeyEqualTo(key)
          .findFirst();
      if (existing != null) return existing;
      final log = DailyLog()..dateKey = key;
      await _isar.dailyLogs.put(log);
      return log;
    });
  }

  Stream<DailyLog?> watchLog(DateTime date) {
    final key = DailyLog.keyFromDate(date);
    return _isar.dailyLogs
        .where()
        .dateKeyEqualTo(key)
        .watch(fireImmediately: true)
        .map((list) => list.isEmpty ? null : list.first);
  }

  Future<void> addFoodEntry({
    required DateTime date,
    required FoodEntry entry,
  }) async {
    await _isar.writeTxn(() async {
      final log = await getOrCreateLog(date);
      log.entries.add(entry);
      log.recalculateTotals();
      await _isar.dailyLogs.put(log);
    });
  }

  Future<void> removeFoodEntry({
    required DateTime date,
    required int entryIndex,
  }) async {
    await _isar.writeTxn(() async {
      final log = await getOrCreateLog(date);
      log.entries.removeAt(entryIndex);
      log.recalculateTotals();
      await _isar.dailyLogs.put(log);
    });
  }

  // ── AI Estimation → Log ───────────────────────────────────

  /// Saves a FoodItem if it's new, then adds a FoodEntry to today's log.
  Future<void> addFromEstimation(PlateEstimation estimation) async {
    await _isar.writeTxn(() async {
      // Check if food already exists by name
      var item = await _isar.foodItems
          .where()
          .nameEqualTo(estimation.foodName)
          .findFirst();

      if (item == null) {
        item = FoodItem.fromAiEstimation(
          name: estimation.foodName,
          calories: estimation.estimatedCalories,
          protein: estimation.estimatedProtein,
          carbs: estimation.estimatedCarbs,
          fats: estimation.estimatedFats,
          confidenceScore: estimation.confidenceScore,
          prompt: estimation.originalPrompt,
        )..wasEditedByUser = estimation.wasEditedByUser;
        await _isar.foodItems.put(item);
      }

      final macros = item.macrosForGrams(estimation.gramsEstimated);
      final entry = FoodEntry()
        ..foodItemId = item.id
        ..foodName = item.name
        ..meal = estimation.targetMeal
        ..gramsConsumed = estimation.gramsEstimated
        ..totalCalories = macros['calories']!
        ..totalProtein = macros['protein']!
        ..totalCarbs = macros['carbs']!
        ..totalFats = macros['fats']!;

      final log = await getOrCreateLog(DateTime.now());
      log.entries.add(entry);
      log.recalculateTotals();
      await _isar.dailyLogs.put(log);
    });
  }

  // ── FoodItem catalog ──────────────────────────────────────

  Future<List<FoodItem>> searchFoodItems(String query) async {
    return _isar.foodItems
        .where()
        .nameStartsWith(query)
        .findAll();
  }
}
