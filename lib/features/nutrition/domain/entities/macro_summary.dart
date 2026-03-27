class MacroSummary {
  final double calories;
  final double protein;
  final double carbs;
  final double fats;

  final double targetCalories;
  final double targetProtein;
  final double targetCarbs;
  final double targetFats;

  const MacroSummary({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fats,
    required this.targetCalories,
    required this.targetProtein,
    required this.targetCarbs,
    required this.targetFats,
  });

  double get caloriesProgress  => (calories / targetCalories).clamp(0, 1);
  double get proteinProgress   => (protein / targetProtein).clamp(0, 1);
  double get carbsProgress     => (carbs / targetCarbs).clamp(0, 1);
  double get fatsProgress      => (fats / targetFats).clamp(0, 1);

  bool get proteinGoalReached => protein >= targetProtein;
  bool get caloriesExceeded   => calories > targetCalories;
}
