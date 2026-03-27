import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/workout_provider.dart';
import '../../data/models/workout_routine.dart';

// ── RoutineListScreen ─────────────────────────────────────

class RoutineListScreen extends ConsumerWidget {
  const RoutineListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final routinesAsync = ref.watch(workoutNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rutinas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome_rounded),
            tooltip: 'Cargar plantillas',
            onPressed: () =>
                ref.read(workoutNotifierProvider.notifier).seedTemplates(),
          ),
        ],
      ),
      body: routinesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (routines) => routines.isEmpty
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.fitness_center_rounded,
                        size: 48, color: Colors.grey),
                    const SizedBox(height: 12),
                    const Text('Sin rutinas todavía'),
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () => ref
                          .read(workoutNotifierProvider.notifier)
                          .seedTemplates(),
                      child: const Text('Cargar plantillas Upper/Lower'),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                itemCount: routines.length,
                itemBuilder: (ctx, i) {
                  final r = routines[i];
                  return Card(
                    margin: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    child: ListTile(
                      leading: const Icon(Icons.fitness_center_rounded),
                      title: Text(r.name),
                      subtitle: Text('${r.exercises.length} ejercicios'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.play_arrow_rounded),
                            onPressed: () {
                              ref
                                  .read(activeWorkoutNotifierProvider.notifier)
                                  .startWorkout(r);
                              context.push('/workouts/active/${r.id}');
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline_rounded),
                            onPressed: () => ref
                                .read(workoutNotifierProvider.notifier)
                                .deleteRoutine(r.id),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/workouts/builder'),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
