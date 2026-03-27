import 'package:flutter/material.dart';
import '../../data/models/food_entry.dart';

class MealSectionCard extends StatelessWidget {
  final MealType meal;
  final List<FoodEntry> entries;

  const MealSectionCard({
    super.key,
    required this.meal,
    required this.entries,
  });

  String get _mealLabel => switch (meal) {
    MealType.breakfast => 'Desayuno',
    MealType.lunch     => 'Almuerzo',
    MealType.dinner    => 'Cena',
    MealType.snack     => 'Snacks',
  };

  IconData get _mealIcon => switch (meal) {
    MealType.breakfast => Icons.wb_sunny_outlined,
    MealType.lunch     => Icons.wb_cloudy_outlined,
    MealType.dinner    => Icons.nights_stay_outlined,
    MealType.snack     => Icons.cookie_outlined,
  };

  double get _totalCalories =>
      entries.fold(0, (s, e) => s + e.totalCalories);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Card(
        child: Theme(
          data: theme.copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            leading: Icon(_mealIcon,
                color: theme.colorScheme.primary),
            title: Text(_mealLabel,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
            trailing: Text(
              '${_totalCalories.toStringAsFixed(0)} kcal',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            children: entries.isEmpty
                ? [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      child: Text('Sin registros aún',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.outline,
                          )),
                    ),
                  ]
                : entries
                    .map((e) => ListTile(
                          dense: true,
                          title: Text(e.foodName,
                              style: theme.textTheme.bodyMedium),
                          subtitle: Text(
                              '${e.gramsConsumed.toStringAsFixed(0)}g  ·  P: ${e.totalProtein.toStringAsFixed(0)}g'),
                          trailing: Text(
                              '${e.totalCalories.toStringAsFixed(0)} kcal',
                              style: theme.textTheme.bodySmall),
                        ))
                    .toList(),
          ),
        ),
      ),
    );
  }
}
