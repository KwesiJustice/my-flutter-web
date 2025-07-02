import 'package:get_it/get_it.dart';
import 'package:pos/services/auth_services.dart';
import 'package:pos/services/user_stats_service.dart';
import 'package:pos/database/db_helper.dart';

final GetIt locator = GetIt.instance;

void setupLocator() {
  locator.registerLazySingleton<AuthService>(() => AuthService());
  locator.registerLazySingleton<UserStatsService>(() => UserStatsService());
  locator.registerLazySingleton<DatabaseService>(() => DatabaseService(uid: ''));
}
