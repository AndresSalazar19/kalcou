import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/workout_provider.dart';
import '../../data/models/workout_routine.dart';

// ── RoutineBuilderScreen ──────────────────────────────────

class RoutineBuilderScreen extends ConsumerStatefulWidget {
  const RoutineBuilderScreen({super.key});

  @override
  ConsumerState<RoutineBuilderScreen> createState() =>
      _RoutineBuilderScreenState();
}

class _RoutineBuilderScreenState
    extends ConsumerState<RoutineBuilderScreen> {
  final _nameCtrl = TextEditingController();
  final List<PlannedSet> _exercises = [];

  void _addExercise() {
    setState(() {
      _exercises.add(PlannedSet()
        ..exerciseName = 'Nuevo ejercicio'
        ..plannedSets = 3
        ..plannedReps = 10);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva rutina'),
        actions: [
          TextButton(
            onPressed: () async {
              if (_nameCtrl.text.trim().isEmpty) return;
              final routine = WorkoutRoutine()
                ..name = _nameCtrl.text.trim()
                ..exercises = _exercises;
              await ref
                  .read(workoutNotifierProvider.notifier)
                  .addRoutine(routine);
              if (mounted) context.pop();
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre de la rutina',
              ),
            ),
          ),
          Expanded(
            child: ReorderableListView.builder(
              onReorder: (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex--;
                  final item = _exercises.removeAt(oldIndex);
                  _exercises.insert(newIndex, item);
                });
              },
              itemCount: _exercises.length,
              itemBuilder: (ctx, i) {
                final ex = _exercises[i];
                return ListTile(
                  key: ValueKey(i),
                  title: Text(ex.exerciseName),
                  subtitle: Text(
                      '${ex.plannedSets} series × ${ex.plannedReps} reps'),
                  trailing: const Icon(Icons.drag_handle_rounded),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addExercise,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

// ── ActiveWorkoutScreen ───────────────────────────────────

class ActiveWorkoutScreen extends ConsumerWidget {
  final int routineId;
  const ActiveWorkoutScreen({super.key, required this.routineId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(activeWorkoutNotifierProvider);
    final notifier = ref.read(activeWorkoutNotifierProvider.notifier);
    final routinesAsync = ref.watch(workoutNotifierProvider);

    final routine = routinesAsync.valueOrNull
        ?.firstWhere((r) => r.id == routineId,
            orElse: () => WorkoutRoutine()..name = 'Rutina');

    return Scaffold(
      appBar: AppBar(
        title: Text(routine?.name ?? 'Entrenamiento'),
        actions: [
          FilledButton.tonal(
            onPressed: () async {
              await notifier.finishWorkout();
              if (context.mounted) context.go('/workouts');
            },
            child: const Text('Finalizar'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: routine == null
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: routine.exercises.length,
              itemBuilder: (ctx, i) {
                final planned = routine.exercises[i];
                final doneSets = log?.sets
                        .where((s) =>
                            s.exerciseName == planned.exerciseName)
                        .length ??
                    0;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(planned.exerciseName,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        Text(
                            '${planned.plannedSets} series × ${planned.plannedReps} reps',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: LinearProgressIndicator(
                                value: planned.plannedSets > 0
                                    ? doneSets / planned.plannedSets
                                    : 0,
                                minHeight: 6,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text('$doneSets/${planned.plannedSets}'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: doneSets >= planned.plannedSets
                              ? null
                              : () {
                                  notifier.logSet(PerformedSet()
                                    ..exerciseName = planned.exerciseName
                                    ..exerciseId = 0
                                    ..setNumber = doneSets + 1
                                    ..repsCompleted = planned.plannedReps
                                    ..weightKg = planned.weightKg);
                                },
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Registrar serie'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
