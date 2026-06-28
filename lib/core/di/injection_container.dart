import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';
import '../../data/repositories/menu_repository.dart';
import '../network/dio_client.dart';

final sl = GetIt.instance;

Future<void> init() async {
  //! External
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<Dio>(() => Dio());

  //! Core
  sl.registerLazySingleton<DioClient>(() => DioClient(sl(), sl()));

  //! Repositories
  sl.registerLazySingleton<MenuRepository>(() => MenuRepository(sl()));
}
