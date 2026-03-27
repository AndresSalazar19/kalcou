import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:isar/isar.dart';
import '../../../../core/local_storage/isar_service.dart';
import 'package:kalcou/features/goals/data/models/user_goals.dart';
part 'goals_provider.g.dart';

@riverpod
class GoalsNotifier extends _$GoalsNotifier {
  @override
  Future<UserGoals?> build() async {
    final isar = IsarService.instance.isar;
    return isar.userGoals.where().findFirst();
  }

  Future<void> saveGoals(UserGoals goals) async {
    final isar = IsarService.instance.isar;
    await isar.writeTxn(() async {
      goals.updatedAt = DateTime.now();
      await isar.userGoals.put(goals);
    });
    state = AsyncValue.data(goals);
  }
}
