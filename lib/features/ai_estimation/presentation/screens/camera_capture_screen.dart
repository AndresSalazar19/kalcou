import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:go_router/go_router.dart';
import '../providers/estimation_provider.dart';
import '../../../nutrition/data/models/food_entry.dart';

class CameraCaptureScreen extends ConsumerStatefulWidget {
  const CameraCaptureScreen({super.key});

  @override
  ConsumerState<CameraCaptureScreen> createState() => _CameraCaptureScreenState();
}

class _CameraCaptureScreenState extends ConsumerState<CameraCaptureScreen> {
  final _promptController = TextEditingController();
  MealType _selectedMeal = MealType.lunch;
  bool _isLoading = false;

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  Future<void> _captureAndEstimate() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 70,        // Reduce payload to AI API
      maxWidth: 1024,
      maxHeight: 1024,
    );
    if (xFile == null) return;

    // Read bytes into RAM — no File reference kept
    final bytes = await xFile.readAsBytes();

    setState(() => _isLoading = true);

    await ref.read(estimationNotifierProvider.notifier).estimate(
      imageBytes: bytes,
      prompt: _promptController.text.trim(), // Cambio de nombre de parámetro
      mealType: _selectedMeal,               // Cambio de nombre de parámetro
    );

    if (mounted) {
      setState(() => _isLoading = false);
      context.push('/estimation/validate');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Fotografía tu plato')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Meal selector
              Text('¿Qué comida es?', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              SegmentedButton<MealType>(
                segments: const [
                  ButtonSegment(value: MealType.breakfast, label: Text('Desayuno')),
                  ButtonSegment(value: MealType.lunch,     label: Text('Almuerzo')),
                  ButtonSegment(value: MealType.dinner,    label: Text('Cena')),
                  ButtonSegment(value: MealType.snack,     label: Text('Snack')),
                ],
                selected: {_selectedMeal},
                onSelectionChanged: (s) =>
                    setState(() => _selectedMeal = s.first),
              ),
              const SizedBox(height: 24),

              // Prompt input
              TextField(
                controller: _promptController,
                decoration: const InputDecoration(
                  labelText: 'Describe el plato (opcional)',
                  hintText: 'Ej: Pechuga a la plancha con arroz y ensalada',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
                maxLines: 2,
                textInputAction: TextInputAction.done,
              ),
              const Spacer(),

              // CTA
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else
                FilledButton.icon(
                  onPressed: _captureAndEstimate,
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Tomar foto y analizar'),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  final picker = ImagePicker();
                  final xFile = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 70,
                  );
                  if (xFile == null) return;
                  final bytes = await xFile.readAsBytes();
                  setState(() => _isLoading = true);
                  await ref.read(estimationNotifierProvider.notifier).estimate(
                    imageBytes: bytes,
                    prompt: _promptController.text.trim(),
                    mealType: _selectedMeal,
                  );
                  if (mounted) {
                    setState(() => _isLoading = false);
                    context.push('/ai-validation', extra: {
                      'imageBytes': bytes,
                      'mealType': _selectedMeal,
                      'initialPrompt': _promptController.text.trim(),
                    });
                  }
                },
                icon: const Icon(Icons.photo_library_rounded),
                label: const Text('Elegir de la galería'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
