import 'package:kalcou/features/nutrition/data/models/daily_log.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../data/nutrition_repository.dart';

part 'daily_log_provider.g.dart';

@riverpod
Stream<DailyLog?> dailyLog(DailyLogRef ref, DateTime date) {
  final repo = ref.watch(nutritionRepositoryProvider);
  return repo.watchLog(date);
}

@riverpod
Stream<DailyLog?> todayLog(TodayLogRef ref) {
  return ref.watch(dailyLogProvider(DateTime.now()).stream);
}
