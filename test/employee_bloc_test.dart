import 'package:employ_dex/core/bloc/base_bloc.dart';
import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/features/employee/domain/repositories/employee_repository.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_employee_repository.dart';

void main() {
  group('EmployeeBloc', () {
    test('memuat halaman pertama lalu halaman berikutnya', () async {
      final repository = FakeEmployeeRepository(
        employeesHandler: (skip, limit, query) async => EmployeePage(
          employees: sampleEmployees.skip(skip).take(2).toList(),
          total: sampleEmployees.length,
        ),
      );
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final firstPage = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeesRequested());
      await firstPage;

      expect(bloc.employees.length, 2);
      expect(bloc.hasReachedMax, isFalse);

      final nextPage = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded && bloc.employees.length == 3,
      );
      bloc.add(const MoreEmployeesRequested());
      await nextPage;

      expect(bloc.hasReachedMax, isTrue);
      expect(repository.requests.map((request) => request.skip), [0, 2]);
    });

    test('menghasilkan state empty saat API tidak memiliki data', () async {
      final repository = FakeEmployeeRepository(
        employeesHandler: (skip, limit, query) async =>
            const EmployeePage(employees: [], total: 0),
      );
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.loading, BlocStatus.empty]),
      );
      bloc.add(const EmployeesRequested());
      await states;
    });

    test('membedakan no internet dan server failure', () async {
      final networkRepository = FakeEmployeeRepository()
        ..listError = const NetworkException();
      final networkBloc = EmployeeBloc(networkRepository);
      addTearDown(networkBloc.close);

      var states = expectLater(
        networkBloc.stream,
        emitsInOrder([BlocStatus.loading, BlocStatus.noInternet]),
      );
      networkBloc.add(const EmployeesRequested());
      await states;
      expect(networkBloc.errorMessage, contains('Koneksi terputus'));

      final serverRepository = FakeEmployeeRepository()
        ..listError = const ServerException();
      final serverBloc = EmployeeBloc(serverRepository);
      addTearDown(serverBloc.close);
      states = expectLater(
        serverBloc.stream,
        emitsInOrder([BlocStatus.loading, BlocStatus.failure]),
      );
      serverBloc.add(const EmployeesRequested());
      await states;
      expect(serverBloc.errorMessage, contains('Terjadi kesalahan'));
    });

    test('debounce search hanya mengirim keyword terakhir ke API', () async {
      final repository = FakeEmployeeRepository();
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc
        ..add(const EmployeeSearchChanged('A'))
        ..add(const EmployeeSearchChanged('Ayu'));
      await loaded;

      expect(repository.requests, hasLength(1));
      expect(repository.requests.single.query, 'Ayu');
      expect(repository.requests.single.limit, 20);
      expect(bloc.query, 'Ayu');
    });

    test('pagination gagal mempertahankan data yang telah dimuat', () async {
      final repository = FakeEmployeeRepository(
        employeesHandler: (skip, limit, query) async => EmployeePage(
          employees: sampleEmployees.skip(skip).take(2).toList(),
          total: sampleEmployees.length,
        ),
      );
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeesRequested());
      await loaded;
      repository.listError = const NetworkException();

      final states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.loadingMore, BlocStatus.noInternet]),
      );
      bloc.add(const MoreEmployeesRequested());
      await states;

      expect(bloc.employees, hasLength(2));
    });

    test('tidak mengambil halaman lagi setelah mencapai total', () async {
      final repository = FakeEmployeeRepository(
        employees: sampleEmployees.take(1).toList(),
      );
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeesRequested());
      await loaded;
      bloc.add(const MoreEmployeesRequested());
      await Future<void>.delayed(const Duration(milliseconds: 350));

      expect(bloc.hasReachedMax, isTrue);
      expect(repository.requests, hasLength(1));
    });

    test('menambah dan menghapus favorit', () async {
      final repository = FakeEmployeeRepository();
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeesRequested());
      await loaded;

      var states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.updated, BlocStatus.loaded]),
      );
      bloc.add(const EmployeeFavoriteToggled(1));
      await states;
      expect(repository.favoriteIds, {1});

      states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.updated, BlocStatus.loaded]),
      );
      bloc.add(const EmployeeFavoriteToggled(1));
      await states;
      expect(repository.favoriteIds, isEmpty);
      expect(repository.saveCalls, 2);
    });

    test('menghasilkan failure ketika favorit gagal disimpan', () async {
      final repository = FakeEmployeeRepository();
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeesRequested());
      await loaded;
      repository.saveError = StateError('storage gagal');

      final states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.updated, BlocStatus.failure]),
      );
      bloc.add(const EmployeeFavoriteToggled(1));
      await states;

      expect(bloc.errorMessage, 'Favorit tidak dapat disimpan.');
    });

    test('menyinkronkan favorit dari repository tanpa request API', () async {
      final repository = FakeEmployeeRepository();
      final bloc = EmployeeBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeesRequested());
      await loaded;
      repository.favoriteIds = {2};

      final states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.updated, BlocStatus.loaded]),
      );
      bloc.add(const EmployeeFavoritesRefreshed());
      await states;

      expect(bloc.favoriteIds, {2});
      expect(repository.requests, hasLength(1));
    });
  });
}
