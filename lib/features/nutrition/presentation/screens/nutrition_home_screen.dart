import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/daily_log_provider.dart';
import '../widgets/macro_progress_bar.dart';
import '../widgets/meal_section_card.dart';
import '../widgets/protein_alert_banner.dart';
import '../../data/models/food_entry.dart';
import '../../../../core/constants/macro_targets.dart';

class NutritionHomeScreen extends ConsumerWidget {
  const NutritionHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final logAsync = ref.watch(todayLogProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Kalcou'),
            actions: [
              IconButton(
                icon: const Icon(Icons.camera_alt_rounded),
                tooltip: 'Analizar plato con IA',
                onPressed: () => context.push('/camera'),
              ),
            ],
          ),
          logAsync.when(
            loading: () => const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => SliverFillRemaining(
              child: Center(child: Text('Error: $e')),
            ),
            data: (log) {
              final calories = log?.totalCalories ?? 0;
              final protein  = log?.totalProtein ?? 0;
              final carbs    = log?.totalCarbs ?? 0;
              final fats     = log?.totalFats ?? 0;

              return SliverList(
                delegate: SliverChildListDelegate([
                  // Protein alert
                  if (protein >= MacroTargets.defaultProteinG)
                    const ProteinAlertBanner(),

                  // Macro summary card
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hoy',
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text(
                              '${calories.toStringAsFixed(0)} / ${MacroTargets.defaultCalories.toStringAsFixed(0)} kcal',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            MacroProgressBar(
                              label: 'Proteína',
                              current: protein,
                              target: MacroTargets.defaultProteinG,
                              color: const Color(0xFF3B82F6),
                              unit: 'g',
                            ),
                            MacroProgressBar(
                              label: 'Carbohidratos',
                              current: carbs,
                              target: MacroTargets.defaultCarbsG,
                              color: const Color(0xFFF59E0B),
                              unit: 'g',
                            ),
                            MacroProgressBar(
                              label: 'Grasas',
                              current: fats,
                              target: MacroTargets.defaultFatsG,
                              color: const Color(0xFFEF4444),
                              unit: 'g',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Meal sections
                  for (final meal in MealType.values)
                    MealSectionCard(
                      meal: meal,
                      entries: log?.entriesForMeal(meal) ?? [],
                    ),

                  const SizedBox(height: 100),
                ]),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/nutrition/search'),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Añadir alimento'),
      ),
    );
  }
}
