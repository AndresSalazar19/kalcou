import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import '../../../features/nutrition/data/models/food_item.dart';
import '../../../features/nutrition/data/models/daily_log.dart';
import '../../../features/workouts/data/models/workout_routine.dart';
import '../../../features/workouts/data/models/workout_log.dart';
import '../../../features/goals/data/models/user_goals.dart';

class IsarService {
  IsarService._();
  static final IsarService instance = IsarService._();

  late Isar _isar;
  Isar get isar => _isar;

  Future<void> init() async {
    final dir = await getApplicationDocumentsDirectory();
    _isar = await Isar.open(
      [
        FoodItemSchema,
        DailyLogSchema,
        WorkoutRoutineSchema,
        WorkoutLogSchema,
        UserGoalsSchema,
      ],
      directory: dir.path,
      name: 'kalcou_db',
    );
  }
}
