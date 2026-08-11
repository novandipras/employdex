import 'package:dio/dio.dart';
import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/features/employee/data/models/employee_model.dart';
import 'package:employ_dex/features/employee/domain/entities/employee.dart';
import 'package:employ_dex/features/employee/domain/repositories/employee_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EmployeeRepositoryImpl implements EmployeeRepository {
  EmployeeRepositoryImpl(this._dio, this._preferences);

  static const _favoritesKey = 'favorite_employee_ids';
  final Dio _dio;
  final SharedPreferences _preferences;

  @override
  Future<EmployeePage> getEmployees({
    required int skip,
    required int limit,
    String query = '',
  }) async {
    final normalizedQuery = query.trim();
    final response = await _get(
      normalizedQuery.isEmpty ? '/users' : '/users/search',
      queryParameters: {
        'limit': limit,
        'skip': skip,
        if (normalizedQuery.isNotEmpty) 'q': normalizedQuery,
      },
    );
    final data = response.data;
    if (data == null || data['users'] is! List || data['total'] is! num) {
      throw const ServerException();
    }

    return EmployeePage(
      employees: (data['users'] as List)
          .map(
            (item) =>
                EmployeeModel.fromJson(item as Map<String, dynamic>).toEntity(),
          )
          .toList(growable: false),
      total: (data['total'] as num).toInt(),
    );
  }

  @override
  Future<Employee> getEmployee(int employeeId) async {
    final data = (await _get('/users/$employeeId')).data;
    if (data == null || data['id'] is! num) throw const ServerException();
    return EmployeeModel.fromJson(data).toEntity();
  }

  Future<Response<Map<String, dynamic>>> _get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
    } on DioException catch (error) {
      const networkErrors = {
        DioExceptionType.connectionError,
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      };
      throw networkErrors.contains(error.type)
          ? const NetworkException()
          : const ServerException();
    }
  }

  @override
  Set<int> getFavoriteIds() =>
      _preferences
          .getStringList(_favoritesKey)
          ?.map(int.tryParse)
          .whereType<int>()
          .toSet() ??
      <int>{};

  @override
  Future<void> saveFavoriteIds(Set<int> ids) => _preferences.setStringList(
    _favoritesKey,
    ids.map((id) => id.toString()).toList(growable: false),
  );
}
