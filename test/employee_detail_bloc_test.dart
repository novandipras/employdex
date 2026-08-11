import 'package:employ_dex/core/bloc/base_bloc.dart';
import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_detail_bloc/employee_detail_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/fake_employee_repository.dart';

void main() {
  group('EmployeeDetailBloc', () {
    test('memuat detail dan status favorit', () async {
      final repository = FakeEmployeeRepository(favoriteIds: {1});
      final bloc = EmployeeDetailBloc(repository);
      addTearDown(bloc.close);

      final states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.loading, BlocStatus.loaded]),
      );
      bloc.add(const EmployeeDetailRequested(1));
      await states;

      expect(bloc.employee, sampleEmployees.first);
      expect(bloc.isFavorite, isTrue);
      expect(repository.detailCalls, 1);
    });

    test('membedakan no internet dan server failure', () async {
      final networkRepository = FakeEmployeeRepository()
        ..detailError = const NetworkException();
      final networkBloc = EmployeeDetailBloc(networkRepository);
      addTearDown(networkBloc.close);

      var states = expectLater(
        networkBloc.stream,
        emitsInOrder([BlocStatus.loading, BlocStatus.noInternet]),
      );
      networkBloc.add(const EmployeeDetailRequested(1));
      await states;
      expect(networkBloc.errorMessage, contains('Koneksi terputus'));

      final serverRepository = FakeEmployeeRepository()
        ..detailError = const ServerException();
      final serverBloc = EmployeeDetailBloc(serverRepository);
      addTearDown(serverBloc.close);
      states = expectLater(
        serverBloc.stream,
        emitsInOrder([BlocStatus.loading, BlocStatus.failure]),
      );
      serverBloc.add(const EmployeeDetailRequested(1));
      await states;
      expect(serverBloc.errorMessage, contains('tidak dapat dimuat'));
    });

    test('menambah lalu menghapus favorit', () async {
      final repository = FakeEmployeeRepository();
      final bloc = EmployeeDetailBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeeDetailRequested(1));
      await loaded;

      var states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.updated, BlocStatus.loaded]),
      );
      bloc.add(const EmployeeDetailFavoriteToggled());
      await states;
      expect(bloc.isFavorite, isTrue);
      expect(repository.favoriteIds, {1});

      states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.updated, BlocStatus.loaded]),
      );
      bloc.add(const EmployeeDetailFavoriteToggled());
      await states;
      expect(bloc.isFavorite, isFalse);
      expect(repository.favoriteIds, isEmpty);
    });

    test('rollback ikon favorit saat penyimpanan gagal', () async {
      final repository = FakeEmployeeRepository();
      final bloc = EmployeeDetailBloc(repository);
      addTearDown(bloc.close);

      final loaded = bloc.stream.firstWhere(
        (state) => state == BlocStatus.loaded,
      );
      bloc.add(const EmployeeDetailRequested(1));
      await loaded;
      repository.saveError = StateError('storage gagal');

      final states = expectLater(
        bloc.stream,
        emitsInOrder([BlocStatus.updated, BlocStatus.failure]),
      );
      bloc.add(const EmployeeDetailFavoriteToggled());
      await states;

      expect(bloc.isFavorite, isFalse);
      expect(bloc.errorMessage, 'Favorit tidak dapat disimpan.');
    });
  });
}
