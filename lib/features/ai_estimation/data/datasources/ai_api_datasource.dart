import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../domain/entities/plate_estimation.dart';
import '../../../../features/nutrition/data/models/food_entry.dart';

/// Calls Gemini 1.5 Flash Vision with image bytes + text prompt.
/// The image bytes are NEVER written to disk — passed in RAM only.
class AiApiDatasource {
  final String apiKey;
  final String modelName;

  const AiApiDatasource({
    required this.apiKey,
    this.modelName = 'gemini-1.5-flash-latest',
  });

  Future<PlateEstimation> estimatePlate({
    required Uint8List imageBytes,
    required String userPrompt,
    required MealType targetMeal,
  }) async {
    // 1. Inicializamos el modelo de Gemini con instrucciones precisas
    final model = GenerativeModel(
      model: modelName,
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        responseMimeType: 'application/json', // Forzamos que la respuesta sea un JSON válido
      ),
      systemInstruction: Content.system('''You are a nutrition expert. Analyze the food image and user description.
Return ONLY valid JSON with this exact structure:
{
  "food_name": "string",
  "grams_estimated": number,
  "calories_per_100g": number,
  "protein_per_100g": number,
  "carbs_per_100g": number,
  "fats_per_100g": number,
  "confidence": number (0.0 to 1.0)
}'''),
    );

    // 2. Preparamos los datos (imagen y texto)
    final imagePart = DataPart('image/jpeg', imageBytes);
    final textPrompt = userPrompt.isEmpty
        ? 'Estimate the nutritional content of this dish.'
        : userPrompt;
    final textPart = TextPart(textPrompt);

    // 3. Hacemos la llamada a la API
    final response = await model.generateContent([
      Content.multi([textPart, imagePart])
    ]);

    final responseText = response.text;
    if (responseText == null || responseText.isEmpty) {
      throw Exception('Gemini API returned an empty response.');
    }

    // 4. Decodificamos el JSON y calculamos los macros finales
    final data = jsonDecode(responseText) as Map<String, dynamic>;

    final grams = (data['grams_estimated'] as num).toDouble();
    final cal100 = (data['calories_per_100g'] as num).toDouble();
    final pro100 = (data['protein_per_100g'] as num).toDouble();
    final carb100 = (data['carbs_per_100g'] as num).toDouble();
    final fat100 = (data['fats_per_100g'] as num).toDouble();
    final factor = grams / 100.0;

    return PlateEstimation(
      foodName: data['food_name'] as String,
      gramsEstimated: grams,
      estimatedCalories: cal100 * factor,
      estimatedProtein: pro100 * factor,
      estimatedCarbs: carb100 * factor,
      estimatedFats: fat100 * factor,
      confidenceScore: (data['confidence'] as num).toDouble(),
      targetMeal: targetMeal,
      originalPrompt: userPrompt,
    );
  }
}