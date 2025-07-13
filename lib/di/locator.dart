import 'package:get_it/get_it.dart';
import 'package:pos/database/db_helper.dart';
import 'package:pos/services/auth_services.dart';
import 'package:pos/services/user_stats_service.dart';

final GetIt locator = GetIt.instance;

void setupLocator() {
  locator.registerLazySingleton<AuthService>(AuthService.new);
  locator.registerLazySingleton<UserStatsService>(UserStatsService.new);
  locator.registerLazySingleton<DatabaseService>(() => DatabaseService(uid: ''));
}
