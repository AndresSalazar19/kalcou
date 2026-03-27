import 'package:isar/isar.dart';

part 'exercise.g.dart';

enum MuscleGroup {
  chest, back, shoulders, biceps, triceps,
  quads, hamstrings, glutes, calves, core, fullBody
}

@collection
class Exercise {
  Id id = Isar.autoIncrement;

  @Index(type: IndexType.value)
  late String name;

  @enumerated
  MuscleGroup primaryMuscle = MuscleGroup.fullBody;

  bool isCompound = false;
  String? notes;
}
