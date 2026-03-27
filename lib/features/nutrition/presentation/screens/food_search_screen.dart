import 'dart:typed_data'; // Añadir esta importación
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart'; // Asegúrate de correr 'flutter pub add image_picker'
import '../../data/nutrition_repository.dart';
import '../../data/models/food_item.dart';
import '../../data/models/food_entry.dart';

final _searchQueryProvider = StateProvider<String>((ref) => '');

final _searchResultsProvider =
    FutureProvider.family<List<FoodItem>, String>((ref, query) async {
  if (query.isEmpty) return [];
  final repo = ref.read(nutritionRepositoryProvider);
  return repo.searchFoodItems(query);
});

class FoodSearchScreen extends ConsumerStatefulWidget {
  const FoodSearchScreen({super.key});

  @override
  ConsumerState<FoodSearchScreen> createState() => _FoodSearchScreenState();
}

class _FoodSearchScreenState extends ConsumerState<FoodSearchScreen> {
  final _ctrl = TextEditingController();
  MealType _selectedMeal = MealType.lunch;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  // --- NUEVA FUNCIÓN PARA EL FLUJO DE IA ---
  Future<void> _startAiFlow() async {
    final picker = ImagePicker();
    
    // 1. Selección de fuente
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Tomar foto con cámara'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source == null) return;

    // 2. Captura de imagen
    final XFile? image = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      imageQuality: 80,
    );

    if (image == null) return;

    final bytes = await image.readAsBytes();

    // 3. Navegación a la pantalla de validación
    if (mounted) {
      // Pasamos los bytes y el tipo de comida actual
      context.push(
        '/ai-validation', 
        extra: {
          'imageBytes': bytes,
          'mealType': _selectedMeal,
          'initialPrompt': _ctrl.text, // Si escribió algo, lo usamos como contexto
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(_searchQueryProvider);
    final resultsAsync = ref.watch(_searchResultsProvider(query));

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Buscar alimento...',
            border: InputBorder.none,
          ),
          onChanged: (v) =>
              ref.read(_searchQueryProvider.notifier).state = v.trim(),
        ),
      ),
      // --- AÑADIMOS EL BOTÓN FLOTANTE ---
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _startAiFlow,
        label: const Text('Identificar con IA'),
        icon: const Icon(Icons.auto_awesome),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<MealType>(
              value: _selectedMeal,
              decoration: const InputDecoration(
                labelText: 'Añadir a',
                isDense: true,
              ),
              items: MealType.values
                  .map((m) => DropdownMenuItem(
                        value: m,
                        child: Text(m.name.toUpperCase()),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _selectedMeal = v!),
            ),
          ),
          Expanded(
            child: resultsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) =>
                  Center(child: Text('Error: $e')),
              data: (items) => items.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text(
                            query.isEmpty
                                ? 'Escribe para buscar o usa el botón de IA'
                                : 'Sin resultados para "$query"',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: items.length,
                      itemBuilder: (ctx, i) {
                        final item = items[i];
                        return ListTile(
                          title: Text(item.name),
                          subtitle: Text(
                              '${item.caloriesPer100g.toStringAsFixed(0)} kcal · P: ${item.proteinPer100g.toStringAsFixed(0)}g'),
                          trailing: const Icon(Icons.add_circle_outline_rounded),
                          onTap: () {
                            _showGramsDialog(context, item);
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  // ... (Tu función _showGramsDialog se mantiene igual) ...
  void _showGramsDialog(BuildContext context, FoodItem item) {
    final ctrl = TextEditingController(text: '100');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item.name),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Gramos',
            suffixText: 'g',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () async {
              final grams = double.tryParse(ctrl.text) ?? 100.0;
              final macros = item.macrosForGrams(grams);
              final entry = FoodEntry()
                ..foodItemId = item.id
                ..foodName = item.name
                ..meal = _selectedMeal
                ..gramsConsumed = grams
                ..totalCalories = macros['calories']!
                ..totalProtein = macros['protein']!
                ..totalCarbs = macros['carbs']!
                ..totalFats = macros['fats']!;

              final repo = ref.read(nutritionRepositoryProvider);
              await repo.addFoodEntry(date: DateTime.now(), entry: entry);

              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) context.pop();
            },
            child: const Text('Añadir'),
          ),
        ],
      ),
    );
  }
}