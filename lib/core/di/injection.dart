import 'package:dio/dio.dart';
import 'package:employ_dex/features/employee/data/repositories/employee_repository_impl.dart';
import 'package:employ_dex/features/employee/domain/repositories/employee_repository.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_detail_bloc/employee_detail_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  final preferences = await SharedPreferences.getInstance();

  getIt
    ..registerSingleton(preferences)
    ..registerLazySingleton(_createDio)
    ..registerLazySingleton<EmployeeRepository>(
      () => EmployeeRepositoryImpl(getIt(), getIt()),
    )
    ..registerFactory(() => EmployeeBloc(getIt()))
    ..registerFactory(() => EmployeeDetailBloc(getIt()));
}

Dio _createDio() {
  final dio = Dio(
    BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );
  if (kDebugMode) {
    dio.interceptors.add(
      LogInterceptor(
        requestHeader: false,
        requestBody: true,
        responseHeader: false,
        responseBody: true,
        logPrint: (message) => debugPrint('[DIO] $message'),
      ),
    );
  }
  return dio;
}
