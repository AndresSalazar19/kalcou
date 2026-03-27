import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/goals_provider.dart';
import '../../data/models/user_goals.dart';

class GoalsSetupScreen extends ConsumerStatefulWidget {
  const GoalsSetupScreen({super.key});

  @override
  ConsumerState<GoalsSetupScreen> createState() => _GoalsSetupScreenState();
}

class _GoalsSetupScreenState extends ConsumerState<GoalsSetupScreen> {
  TrainingPhase _phase = TrainingPhase.maintenance;
  final _weightCtrl = TextEditingController(text: '75');
  final _proteinCtrl = TextEditingController(text: '150');
  final _calsCtrl = TextEditingController(text: '2200');

  @override
  void dispose() {
    _weightCtrl.dispose();
    _proteinCtrl.dispose();
    _calsCtrl.dispose();
    super.dispose();
  }

  void _applyPhaseDefaults() {
    final weight = double.tryParse(_weightCtrl.text) ?? 75;
    final goals = UserGoals.forPhase(_phase, weight);
    setState(() {
      _proteinCtrl.text = goals.targetProteinG.toStringAsFixed(0);
      _calsCtrl.text    = goals.targetCalories.toStringAsFixed(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Objetivos')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Fase de entrenamiento', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          ...TrainingPhase.values.map((phase) => RadioListTile<TrainingPhase>(
                value: phase,
                groupValue: _phase,
                title: Text(switch (phase) {
                  TrainingPhase.deficit     => 'Déficit (mini-cut)',
                  TrainingPhase.maintenance => 'Mantenimiento',
                  TrainingPhase.bulk        => 'Volumen',
                }),
                subtitle: Text(switch (phase) {
                  TrainingPhase.deficit     => 'Reducir grasa conservando músculo',
                  TrainingPhase.maintenance => 'Mantener composición corporal',
                  TrainingPhase.bulk        => 'Ganar masa muscular',
                }),
                onChanged: (v) {
                  setState(() => _phase = v!);
                  _applyPhaseDefaults();
                },
              )),
          const SizedBox(height: 24),
          Text('Datos personales', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _weightCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Peso actual',
              suffixText: 'kg',
            ),
            onChanged: (_) => _applyPhaseDefaults(),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _calsCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Calorías objetivo',
              suffixText: 'kcal',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _proteinCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Proteína objetivo',
              suffixText: 'g',
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () async {
              final goals = UserGoals()
                ..phase = _phase
                ..currentWeightKg = double.tryParse(_weightCtrl.text)
                ..targetCalories = double.tryParse(_calsCtrl.text) ?? 2200
                ..targetProteinG = double.tryParse(_proteinCtrl.text) ?? 150;
              await ref.read(goalsNotifierProvider.notifier).saveGoals(goals);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Objetivos guardados')),
                );
              }
            },
            child: const Text('Guardar objetivos'),
          ),
        ],
      ),
    );
  }
}
