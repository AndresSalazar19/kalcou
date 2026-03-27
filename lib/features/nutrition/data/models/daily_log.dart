import 'package:isar/isar.dart';
import 'food_entry.dart';

part 'daily_log.g.dart';

@collection
class DailyLog {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  late String dateKey; // 'yyyy-MM-dd'

  List<FoodEntry> entries = [];

  double totalCalories = 0;
  double totalProtein  = 0;
  double totalCarbs    = 0;
  double totalFats     = 0;

  double? bodyWeightKg;

  DateTime createdAt = DateTime.now();
  DateTime updatedAt = DateTime.now();

  List<FoodEntry> entriesForMeal(MealType meal) =>
      entries.where((e) => e.meal == meal).toList();

  void recalculateTotals() {
    totalCalories = entries.fold(0, (s, e) => s + e.totalCalories);
    totalProtein  = entries.fold(0, (s, e) => s + e.totalProtein);
    totalCarbs    = entries.fold(0, (s, e) => s + e.totalCarbs);
    totalFats     = entries.fold(0, (s, e) => s + e.totalFats);
    updatedAt     = DateTime.now();
  }

  static String keyFromDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
