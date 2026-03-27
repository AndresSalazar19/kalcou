import 'dart:typed_data';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../domain/entities/plate_estimation.dart';
import '../../data/datasources/ai_api_datasource.dart';
import '../../../nutrition/data/models/food_entry.dart';
import '../../../nutrition/data/nutrition_repository.dart';

part 'estimation_provider.g.dart';

// Usamos la llave que definimos en el comando de ejecución
const _apiKey = String.fromEnvironment('GEMINI_API_KEY');

@riverpod
AiApiDatasource aiApiDatasource(AiApiDatasourceRef ref) {
  return AiApiDatasource(apiKey: _apiKey);
}

@riverpod
class EstimationNotifier extends _$EstimationNotifier {

  @override
  AsyncValue<PlateEstimation?> build() => const AsyncValue.data(null);

  /// Este es el método que llama la pantalla de validación al cargar
  Future<void> estimate({
    required Uint8List? imageBytes,
    required MealType mealType,
    String prompt = '',
  }) async {
    // Si no hay imagen, Gemini 1.5 Flash puede intentar estimar solo por texto
    if (imageBytes == null && prompt.isEmpty) {
      state = AsyncValue.error('No se proporcionó imagen ni descripción.', StackTrace.current);
      return;
    }

    state = const AsyncValue.loading();
    
    try {
      final datasource = ref.read(aiApiDatasourceProvider);
      
      // Si imageBytes es null, el datasource debe manejarlo (ajustamos eso en el prompt)
      final result = await datasource.estimatePlate(
        imageBytes: imageBytes ?? Uint8List(0), // Evitamos null si el SDK lo requiere
        userPrompt: prompt,
        targetMeal: mealType,
      );
      
      state = AsyncValue.data(result);
    } catch (e, st) {
      state = AsyncValue.error('Error de Gemini: ${e.toString()}', st);
    }
  }

  // --- LÓGICA DE EDICIÓN MANUAL ---

  void updateMacro({
    double? calories,
    double? protein,
    double? carbs,
    double? fats,
  }) {
    final current = state.valueOrNull;
    if (current == null) return;
    
    state = AsyncValue.data(current.copyWith(
      estimatedCalories: calories ?? current.estimatedCalories,
      estimatedProtein: protein   ?? current.estimatedProtein,
      estimatedCarbs: carbs       ?? current.estimatedCarbs,
      estimatedFats: fats         ?? current.estimatedFats,
      wasEditedByUser: true,
    ));
  }

  void updateGrams(double grams) {
    final current = state.valueOrNull;
    if (current == null || current.gramsEstimated <= 0) return;
    
    final ratio = grams / current.gramsEstimated;
    
    state = AsyncValue.data(current.copyWith(
      gramsEstimated: grams,
      estimatedCalories: current.estimatedCalories * ratio,
      estimatedProtein: current.estimatedProtein * ratio,
      estimatedCarbs: current.estimatedCarbs * ratio,
      estimatedFats: current.estimatedFats * ratio,
      wasEditedByUser: true,
    ));
  }

  Future<void> confirmAndSave() async {
    final estimation = state.valueOrNull;
    if (estimation == null) return;
    
    final repo = ref.read(nutritionRepositoryProvider);
    await repo.addFromEstimation(estimation);
    
    state = const AsyncValue.data(null);
  }

  void reset() => state = const AsyncValue.data(null);
}