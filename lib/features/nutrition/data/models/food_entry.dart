import 'package:isar/isar.dart';

part 'food_entry.g.dart';

enum MealType { breakfast, lunch, dinner, snack }

@embedded
class FoodEntry {
  late int foodItemId;
  late String foodName;

  @enumerated
  MealType meal = MealType.snack;

  late double gramsConsumed;

  // Cached totals at confirmation time
  late double totalCalories;
  late double totalProtein;
  late double totalCarbs;
  late double totalFats;

  DateTime loggedAt = DateTime.now();
}
