import 'package:isar/isar.dart';

part 'workout_routine.g.dart';

// ── WorkoutSet (embedded) ─────────────────────────────────

@embedded
class PlannedSet {
  late int exerciseId;
  late String exerciseName;
  int plannedSets  = 3;
  int plannedReps  = 10;
  double? weightKg;
  int? restSeconds;
  String? notes;
}

@embedded
class PerformedSet {
  PerformedSet();
  late int exerciseId;
  late String exerciseName;
  late int setNumber;
  late int repsCompleted;
  double? weightKg;
  bool isPR = false; // Personal record
  DateTime performedAt = DateTime.now();
}

// ── WorkoutRoutine ────────────────────────────────────────

enum RoutineTemplate { custom, upperLower, ppl, fullBody, arnoldSplit }

@collection
class WorkoutRoutine {
  WorkoutRoutine();
  Id id = Isar.autoIncrement;

  late String name;

  @enumerated
  RoutineTemplate template = RoutineTemplate.custom;

  List<PlannedSet> exercises = [];

  bool isActive = true;
  DateTime createdAt = DateTime.now();

  // Factory templates
  factory WorkoutRoutine.upperA() => WorkoutRoutine()
    ..name = 'Upper A'
    ..template = RoutineTemplate.upperLower
    ..exercises = [
      PlannedSet()..exerciseName = 'Press banca'      ..plannedSets = 4 ..plannedReps = 8,
      PlannedSet()..exerciseName = 'Remo con barra'   ..plannedSets = 4 ..plannedReps = 8,
      PlannedSet()..exerciseName = 'Press militar'    ..plannedSets = 3 ..plannedReps = 10,
      PlannedSet()..exerciseName = 'Curl bíceps'      ..plannedSets = 3 ..plannedReps = 12,
      PlannedSet()..exerciseName = 'Extensión tríceps'..plannedSets = 3 ..plannedReps = 12,
    ];

  factory WorkoutRoutine.lowerA() => WorkoutRoutine()
    ..name = 'Lower A'
    ..template = RoutineTemplate.upperLower
    ..exercises = [
      PlannedSet()..exerciseName = 'Sentadilla'        ..plannedSets = 4 ..plannedReps = 6,
      PlannedSet()..exerciseName = 'Peso muerto rumano'..plannedSets = 3 ..plannedReps = 10,
      PlannedSet()..exerciseName = 'Prensa'            ..plannedSets = 3 ..plannedReps = 12,
      PlannedSet()..exerciseName = 'Curl femoral'      ..plannedSets = 3 ..plannedReps = 12,
      PlannedSet()..exerciseName = 'Elevación de talones'..plannedSets = 4..plannedReps = 15,
    ];
}

// ── WorkoutLog ────────────────────────────────────────────

@collection
class WorkoutLog {
  WorkoutLog(); 
  Id id = Isar.autoIncrement;

  late int routineId;
  late String routineName;

  List<PerformedSet> sets = [];

  DateTime startedAt  = DateTime.now();
  DateTime? finishedAt;

  int get durationMinutes {
    final end = finishedAt ?? DateTime.now();
    return end.difference(startedAt).inMinutes;
  }

  double get totalVolumeKg =>
      sets.fold(0, (s, e) => s + ((e.weightKg ?? 0) * e.repsCompleted));
}
