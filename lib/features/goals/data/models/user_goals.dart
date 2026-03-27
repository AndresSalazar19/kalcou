import 'package:isar/isar.dart';

part 'user_goals.g.dart';

enum TrainingPhase { deficit, maintenance, bulk }

@collection
class UserGoals {
  UserGoals();

  Id id = Isar.autoIncrement;

  @enumerated
  TrainingPhase phase = TrainingPhase.maintenance;

  double targetCalories = 2200;
  double targetProteinG = 150;
  double targetCarbsG   = 250;
  double targetFatsG    = 70;

  // Body stats
  double? currentWeightKg;
  double? targetWeightKg;
  double? heightCm;
  int?    age;

  DateTime updatedAt = DateTime.now();

  factory UserGoals.forPhase(TrainingPhase phase, double bodyWeightKg) {
    final protein = bodyWeightKg * 2.0; // 2g per kg
    switch (phase) {
      case TrainingPhase.deficit:
        return UserGoals()
          ..phase = phase
          ..targetCalories = bodyWeightKg * 22
          ..targetProteinG = protein
          ..targetCarbsG   = bodyWeightKg * 2
          ..targetFatsG    = bodyWeightKg * 0.8;
      case TrainingPhase.maintenance:
        return UserGoals()
          ..phase = phase
          ..targetCalories = bodyWeightKg * 28
          ..targetProteinG = protein
          ..targetCarbsG   = bodyWeightKg * 3.5
          ..targetFatsG    = bodyWeightKg * 1.0;
      case TrainingPhase.bulk:
        return UserGoals()
          ..phase = phase
          ..targetCalories = bodyWeightKg * 34
          ..targetProteinG = protein
          ..targetCarbsG   = bodyWeightKg * 5
          ..targetFatsG    = bodyWeightKg * 1.2;
    }
  }
}
