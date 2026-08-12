import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/features/employee/data/repositories/employee_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('EmployeeRepositoryImpl', () {
    late SharedPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
    });

    test('memanggil endpoint list dengan limit dan skip', () async {
      final adapter = FakeHttpClientAdapter(
        (options) => _jsonResponse(_usersResponse),
      );
      final repository = EmployeeRepositoryImpl(_dio(adapter), preferences);

      final page = await repository.getEmployees(skip: 10, limit: 10);

      expect(adapter.requests.single.path, '/users');
      expect(adapter.requests.single.queryParameters, {
        'limit': 10,
        'skip': 10,
      });
      expect(page.total, 1);
      expect(page.employees.single.fullName, 'Ayu Putri');
    });

    test('memanggil endpoint search API dengan keyword', () async {
      final adapter = FakeHttpClientAdapter(
        (options) => _jsonResponse(_usersResponse),
      );
      final repository = EmployeeRepositoryImpl(_dio(adapter), preferences);

      await repository.getEmployees(skip: 0, limit: 20, query: '  Ayu  ');

      expect(adapter.requests.single.path, '/users/search');
      expect(adapter.requests.single.queryParameters, {
        'limit': 20,
        'skip': 0,
        'q': 'Ayu',
      });
    });

    test('memanggil endpoint detail dan memetakan nested model', () async {
      final adapter = FakeHttpClientAdapter(
        (options) => _jsonResponse(_userResponse),
      );
      final repository = EmployeeRepositoryImpl(_dio(adapter), preferences);

      final employee = await repository.getEmployee(1);

      expect(adapter.requests.single.path, '/users/1');
      expect(employee.department, 'Engineering');
      expect(employee.companyAddress, 'Bandung, Indonesia');
    });

    test('menolak format response list dan detail yang tidak valid', () async {
      var adapter = FakeHttpClientAdapter(
        (options) => _jsonResponse({'users': 'invalid'}),
      );
      var repository = EmployeeRepositoryImpl(_dio(adapter), preferences);
      await expectLater(
        repository.getEmployees(skip: 0, limit: 10),
        throwsA(isA<ServerException>()),
      );

      adapter = FakeHttpClientAdapter(
        (options) => _jsonResponse({'name': 'invalid'}),
      );
      repository = EmployeeRepositoryImpl(_dio(adapter), preferences);
      await expectLater(
        repository.getEmployee(1),
        throwsA(isA<ServerException>()),
      );
    });

    test('memetakan Dio connection error menjadi NetworkException', () async {
      final adapter = FakeHttpClientAdapter((options) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        );
      });
      final repository = EmployeeRepositoryImpl(_dio(adapter), preferences);

      await expectLater(
        repository.getEmployees(skip: 0, limit: 10),
        throwsA(isA<NetworkException>()),
      );
    });

    test('memetakan HTTP error menjadi ServerException', () async {
      final adapter = FakeHttpClientAdapter(
        (options) => _jsonResponse({'message': 'error'}, statusCode: 500),
      );
      final repository = EmployeeRepositoryImpl(_dio(adapter), preferences);

      await expectLater(
        repository.getEmployee(1),
        throwsA(isA<ServerException>()),
      );
    });

    test('membaca dan menyimpan favorite IDs', () async {
      SharedPreferences.setMockInitialValues({
        'favorite_employee_ids': ['1', 'invalid', '2'],
      });
      preferences = await SharedPreferences.getInstance();
      final repository = EmployeeRepositoryImpl(
        _dio(FakeHttpClientAdapter((options) => _jsonResponse({}))),
        preferences,
      );

      expect(repository.getFavoriteIds(), {1, 2});
      await repository.saveFavoriteIds({3, 4});
      expect(preferences.getStringList('favorite_employee_ids'), ['3', '4']);
    });
  });
}

Dio _dio(HttpClientAdapter adapter) =>
    Dio(BaseOptions(baseUrl: 'https://dummyjson.com'))
      ..httpClientAdapter = adapter;

ResponseBody _jsonResponse(Object body, {int statusCode = 200}) =>
    ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final FutureOr<ResponseBody> Function(RequestOptions options) handler;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

const _usersResponse = {
  'users': [_userResponse],
  'total': 1,
  'skip': 0,
  'limit': 10,
};

const _userResponse = {
  'id': 1,
  'firstName': 'Ayu',
  'lastName': 'Putri',
  'company': {
    'department': 'Engineering',
    'title': 'Engineer',
    'name': 'EmployDex',
    'address': {'city': 'Bandung', 'country': 'Indonesia'},
  },
};
