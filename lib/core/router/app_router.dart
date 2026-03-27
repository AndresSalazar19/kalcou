import 'dart:typed_data'; // Necesario para Uint8List
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../features/nutrition/presentation/screens/nutrition_home_screen.dart';
import '../../features/nutrition/presentation/screens/food_search_screen.dart';
import '../../features/ai_estimation/presentation/screens/camera_capture_screen.dart';
import '../../features/ai_estimation/presentation/screens/estimation_validation_screen.dart';
import '../../features/goals/presentation/screens/goals_setup_screen.dart';
import '../../features/workouts/presentation/screens/routine_list_screen.dart';
import '../../features/workouts/presentation/screens/routine_builder_screen.dart';
import '../../features/workouts/presentation/screens/active_workout_screen.dart';
import '../../features/nutrition/data/models/food_entry.dart'; // Para el MealType
import '../../shared/widgets/kalcou_bottom_nav.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  return GoRouter(
    initialLocation: '/nutrition',
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            KalcouScaffold(child: child),
        routes: [
          GoRoute(
            path: '/nutrition',
            pageBuilder: (c, s) => const NoTransitionPage(
              child: NutritionHomeScreen(),
            ),
            routes: [
              GoRoute(
                path: 'search',
                builder: (c, s) => const FoodSearchScreen(),
              ),
            ],
          ),
          GoRoute(
            path: '/workouts',
            pageBuilder: (c, s) => const NoTransitionPage(
              child: RoutineListScreen(),
            ),
            routes: [
              GoRoute(
                path: 'builder',
                builder: (c, s) => const RoutineBuilderScreen(),
              ),
              GoRoute(
                path: 'active/:routineId',
                builder: (c, s) => ActiveWorkoutScreen(
                  routineId: int.parse(s.pathParameters['routineId']!),
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/goals',
            pageBuilder: (c, s) => const NoTransitionPage(
              child: GoalsSetupScreen(),
            ),
          ),
        ],
      ),
      
      // --- FLUJO DE ESTIMACIÓN CON IA ---
      GoRoute(
        path: '/camera',
        builder: (c, s) => const CameraCaptureScreen(),
      ),

      // Cambiamos esta ruta para recibir los datos de la imagen
      GoRoute(
        path: '/ai-validation', // Alineado con lo que pusimos en FoodSearchScreen
        builder: (context, state) {
          // Extraemos el mapa de datos que enviamos en el 'extra'
          final data = state.extra as Map<String, dynamic>?;
          
          return EstimationValidationScreen(
            imageBytes: data?['imageBytes'] as Uint8List?,
            mealType: data?['mealType'] as MealType? ?? MealType.lunch,
            initialPrompt: data?['initialPrompt'] as String? ?? '',
          );
        },
      ),
    ],
  );
}