import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/local_storage/isar_service.dart';
import '../../data/models/workout_routine.dart';
part 'workout_provider.g.dart';

@riverpod
class WorkoutNotifier extends _$WorkoutNotifier {
  Isar get _isar => IsarService.instance.isar;

  @override
  Future<List<WorkoutRoutine>> build() async {
    return _isar.workoutRoutines.where().findAll();
  }

  Future<void> addRoutine(WorkoutRoutine routine) async {
    await _isar.writeTxn(() => _isar.workoutRoutines.put(routine));
    ref.invalidateSelf();
  }

  Future<void> deleteRoutine(int id) async {
    await _isar.writeTxn(() => _isar.workoutRoutines.delete(id));
    ref.invalidateSelf();
  }

  Future<void> seedTemplates() async {
    final existing = await _isar.workoutRoutines.count();
    if (existing > 0) return;
    await _isar.writeTxn(() async {
      await _isar.workoutRoutines.putAll([
        WorkoutRoutine.upperA(),
        WorkoutRoutine.lowerA(),
      ]);
    });
    ref.invalidateSelf();
  }
}

@riverpod
class ActiveWorkoutNotifier extends _$ActiveWorkoutNotifier {
  @override
  WorkoutLog? build() => null;

  void startWorkout(WorkoutRoutine routine) {
    state = WorkoutLog()
      ..routineId = routine.id
      ..routineName = routine.name;
  }

  void logSet(PerformedSet s) {
    if (state == null) return;
    state = state!..sets.add(s);
  }

  Future<void> finishWorkout() async {
    if (state == null) return;
    state!.finishedAt = DateTime.now();
    final isar = IsarService.instance.isar;
    await isar.writeTxn(() => isar.workoutLogs.put(state!));
    state = null;
  }
}
