import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kalcou/features/ai_estimation/domain/entities/plate_estimation.dart';
import 'package:kalcou/features/nutrition/data/models/food_entry.dart';
import '../providers/estimation_provider.dart';
import '../widgets/macro_edit_tile.dart';
// Importa el widget de banner si lo tienes en otra ruta, por ahora asumo que es local
import '../widgets/confidence_banner.dart'; 

class EstimationValidationScreen extends ConsumerStatefulWidget {
  final Uint8List? imageBytes;
  final MealType mealType;
  final String initialPrompt;

  const EstimationValidationScreen({
    super.key,
    this.imageBytes,
    required this.mealType,
    this.initialPrompt = '',
  });

  @override
  ConsumerState<EstimationValidationScreen> createState() => _EstimationValidationScreenState();
}

class _EstimationValidationScreenState extends ConsumerState<EstimationValidationScreen> {
  
  @override
  void initState() {
    super.initState();
    // Ejecutamos la estimación justo después del primer frame
    Future.microtask(() {
      ref.read(estimationNotifierProvider.notifier).estimate(
        imageBytes: widget.imageBytes,
        mealType: widget.mealType,
        prompt: widget.initialPrompt,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(estimationNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Revisar estimación'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(estimationNotifierProvider.notifier).reset();
              context.pop();
            },
            child: const Text('Cancelar'),
          ),
        ],
      ),
      body: state.when(
        loading: () => const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Gemini está analizando tu plato...'),
            ],
          ),
        ),
        error: (e, _) => _ErrorView(message: e.toString()),
        data: (estimation) {
          if (estimation == null) return const SizedBox.shrink();
          return _ValidationContent(estimation: estimation);
        },
      ),
    );
  }
}

class _ValidationContent extends ConsumerWidget {
  final PlateEstimation estimation; // Añadimos el tipo para autocompletado
  const _ValidationContent({required this.estimation});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(estimationNotifierProvider.notifier);

    return Column(
      children: [
        ConfidenceBanner(
          foodName: estimation.foodName,
          confidence: estimation.confidenceScore,
          wasEdited: estimation.wasEditedByUser,
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              MacroEditTile(
                label: 'Gramos estimados',
                value: estimation.gramsEstimated,
                unit: 'g',
                color: Colors.grey,
                onChanged: (v) => notifier.updateGrams(v),
              ),
              MacroEditTile(
                label: 'Calorías',
                value: estimation.estimatedCalories,
                unit: 'kcal',
                color: const Color(0xFF10B981),
                onChanged: (v) => notifier.updateMacro(calories: v),
              ),
              MacroEditTile(
                label: 'Proteína',
                value: estimation.estimatedProtein,
                unit: 'g',
                color: const Color(0xFF3B82F6),
                onChanged: (v) => notifier.updateMacro(protein: v),
              ),
              MacroEditTile(
                label: 'Carbohidratos',
                value: estimation.estimatedCarbs,
                unit: 'g',
                color: const Color(0xFFF59E0B),
                onChanged: (v) => notifier.updateMacro(carbs: v),
              ),
              MacroEditTile(
                label: 'Grasas',
                value: estimation.estimatedFats,
                unit: 'g',
                color: const Color(0xFFEF4444),
                onChanged: (v) => notifier.updateMacro(fats: v),
              ),
              const SizedBox(height: 8),
              if (estimation.wasEditedByUser)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.edit_rounded, size: 14,
                          color: Theme.of(context).colorScheme.tertiary),
                      const SizedBox(width: 6),
                      Text(
                        'Valores editados por ti',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.tertiary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: FilledButton.icon(
              onPressed: () async {
                await notifier.confirmAndSave();
                if (context.mounted) {
                  context.go('/nutrition');
                }
              },
              icon: const Icon(Icons.check_rounded),
              label: const Text('Confirmar y guardar'),
            ),
          ),
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error al analizar el plato',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(message,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}