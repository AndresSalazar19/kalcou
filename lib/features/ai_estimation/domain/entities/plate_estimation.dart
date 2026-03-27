import '../../../nutrition/data/models/food_entry.dart';

class PlateEstimation {
  final String foodName;
  final double estimatedCalories;
  final double estimatedProtein;
  final double estimatedCarbs;
  final double estimatedFats;
  final double gramsEstimated;
  final MealType targetMeal;
  final double confidenceScore;
  final bool wasEditedByUser;
  final String? originalPrompt;

  const PlateEstimation({
    required this.foodName,
    required this.estimatedCalories,
    required this.estimatedProtein,
    required this.estimatedCarbs,
    required this.estimatedFats,
    required this.gramsEstimated,
    this.targetMeal = MealType.snack,
    this.confidenceScore = 0.0,
    this.wasEditedByUser = false,
    this.originalPrompt,
  });

  PlateEstimation copyWith({
    String? foodName,
    double? estimatedCalories,
    double? estimatedProtein,
    double? estimatedCarbs,
    double? estimatedFats,
    double? gramsEstimated,
    MealType? targetMeal,
    double? confidenceScore,
    bool? wasEditedByUser,
    String? originalPrompt,
  }) {
    return PlateEstimation(
      foodName: foodName ?? this.foodName,
      estimatedCalories: estimatedCalories ?? this.estimatedCalories,
      estimatedProtein: estimatedProtein ?? this.estimatedProtein,
      estimatedCarbs: estimatedCarbs ?? this.estimatedCarbs,
      estimatedFats: estimatedFats ?? this.estimatedFats,
      gramsEstimated: gramsEstimated ?? this.gramsEstimated,
      targetMeal: targetMeal ?? this.targetMeal,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      wasEditedByUser: wasEditedByUser ?? this.wasEditedByUser,
      originalPrompt: originalPrompt ?? this.originalPrompt,
    );
  }
}
