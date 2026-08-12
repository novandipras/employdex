import 'package:employ_dex/core/bloc/base_bloc.dart';
import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/features/employee/domain/entities/employee.dart';
import 'package:employ_dex/features/employee/domain/repositories/employee_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_detail_event.dart';

class EmployeeDetailBloc extends BaseBloc<EmployeeDetailEvent> {
  EmployeeDetailBloc(this._repository) {
    on<EmployeeDetailRequested>(_onEmployeeDetailRequested);
    on<EmployeeDetailFavoriteToggled>(_onFavoriteToggled);
  }

  final EmployeeRepository _repository;
  Employee? _employee;
  bool _isFavorite = false;

  Employee? get employee => _employee;
  bool get isFavorite => _isFavorite;

  Future<void> _onEmployeeDetailRequested(
    EmployeeDetailRequested event,
    Emitter<BlocStatus> emit,
  ) async {
    setLoading(emit);
    try {
      _employee = await _repository.getEmployee(event.employeeId);
      _isFavorite = _repository.getFavoriteIds().contains(event.employeeId);
      setLoaded(emit);
    } on NetworkException {
      setNoInternet(emit, 'Koneksi terputus. Periksa internet lalu coba lagi.');
    } on Object {
      setFailure(emit, 'Detail karyawan tidak dapat dimuat.');
    }
  }

  Future<void> _onFavoriteToggled(
    EmployeeDetailFavoriteToggled event,
    Emitter<BlocStatus> emit,
  ) async {
    final employee = _employee;
    if (employee == null) return;

    final favorites = {..._repository.getFavoriteIds()};
    _isFavorite = !_isFavorite;
    _isFavorite ? favorites.add(employee.id) : favorites.remove(employee.id);
    setUpdated(emit);
    try {
      await _repository.saveFavoriteIds(favorites);
      setLoaded(emit);
    } on Object {
      _isFavorite = !_isFavorite;
      setFailure(emit, 'Favorit tidak dapat disimpan.');
    }
  }
}
