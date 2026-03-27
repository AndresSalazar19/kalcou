import 'package:isar/isar.dart';

part 'food_item.g.dart';

enum FoodSource { manual, search, aiEstimated }

@collection
class FoodItem {
  FoodItem();
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String name;

  // Macros per 100g
  late double caloriesPer100g;
  late double proteinPer100g;
  late double carbsPer100g;
  late double fatsPer100g;
  double fiberPer100g = 0.0;

  @enumerated
  FoodSource source = FoodSource.manual;

  String? aiOriginalPrompt;
  double? aiConfidenceScore;
  bool wasEditedByUser = false;

  DateTime createdAt = DateTime.now();

  Map<String, double> macrosForGrams(double grams) {
    final f = grams / 100.0;
    return {
      'calories': caloriesPer100g * f,
      'protein': proteinPer100g * f,
      'carbs': carbsPer100g * f,
      'fats': fatsPer100g * f,
      'fiber': fiberPer100g * f,
    };
  }

  factory FoodItem.fromAiEstimation({
    required String name,
    required double calories,
    required double protein,
    required double carbs,
    required double fats,
    double fiber = 0.0,
    double confidenceScore = 0.0,
    String? prompt,
  }) {
    return FoodItem()
      ..name = name
      ..caloriesPer100g = calories
      ..proteinPer100g = protein
      ..carbsPer100g = carbs
      ..fatsPer100g = fats
      ..fiberPer100g = fiber
      ..source = FoodSource.aiEstimated
      ..aiConfidenceScore = confidenceScore
      ..aiOriginalPrompt = prompt
      ..wasEditedByUser = false;
  }
}
