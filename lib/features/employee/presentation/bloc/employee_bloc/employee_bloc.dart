import 'dart:async';

import 'package:employ_dex/core/bloc/base_bloc.dart';
import 'package:employ_dex/core/errors/app_exception.dart';
import 'package:employ_dex/features/employee/domain/entities/employee.dart';
import 'package:employ_dex/features/employee/domain/repositories/employee_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'employee_event.dart';

class EmployeeBloc extends BaseBloc<EmployeeEvent> {
  EmployeeBloc(this._repository) {
    on<EmployeesRequested>(_onEmployeesRequested);
    on<EmployeeSearchChanged>(_onSearchChanged, transformer: debounceRestartable(const Duration(milliseconds: 400)));
    on<MoreEmployeesRequested>(_onMoreRequested, transformer: throttleDroppable(const Duration(milliseconds: 300)));
    on<SorterRequested>(_sorterRequested);
    on<EmployeeFavoriteToggled>(_onFavoriteToggled);
    on<EmployeeFavoritesRefreshed>(_onFavoritesRefreshed);
  }

  static const _pageSize = 20;
  final EmployeeRepository _repository;
  List<Employee> _employees = const [];
  Set<int> _favoriteIds = const {};
  String _query = '';
  bool _hasReachedMax = false;
  bool _sortIsAscending = false;

  List<Employee> get employees => _employees;

  Set<int> get favoriteIds => _favoriteIds;

  String get query => _query;

  bool get hasReachedMax => _hasReachedMax;

  bool get sortIsAscending => _sortIsAscending;

  Future<void> _onEmployeesRequested(EmployeesRequested event, Emitter<BlocStatus> emit) => _loadFirstPage(_query, emit);

  Future<void> _onSearchChanged(EmployeeSearchChanged event, Emitter<BlocStatus> emit) => _loadFirstPage(event.query, emit);

  Future<void> _loadFirstPage(String query, Emitter<BlocStatus> emit) async {
    _query = query;
    _employees = const [];
    _hasReachedMax = false;
    setLoading(emit);
    try {
      final page = await _repository.getEmployees(skip: 0, limit: _pageSize, query: query);
      _employees = page.employees;
      _favoriteIds = _repository.getFavoriteIds();
      _hasReachedMax = page.employees.length >= page.total;
      setLoadedOrEmpty(emit, isEmpty: _employees.isEmpty);
    } on NetworkException {
      setNoInternet(emit, _networkErrorMessage);
    } on Object {
      setFailure(emit, _errorMessageForFailure);
    }
  }

  Future<void> _onMoreRequested(MoreEmployeesRequested event, Emitter<BlocStatus> emit) async {
    final canRetry = (state == BlocStatus.failure || state == BlocStatus.noInternet) && _employees.isNotEmpty;
    if (_hasReachedMax || (state != BlocStatus.loaded && !canRetry)) {
      return;
    }

    setLoadingMore(emit);
    try {
      final page = await _repository.getEmployees(skip: _employees.length, limit: _pageSize, query: _query);
      _employees = [..._employees, ...page.employees];
      _hasReachedMax = _employees.length >= page.total || page.employees.isEmpty;
      setLoaded(emit);
    } on NetworkException {
      setNoInternet(emit, _networkErrorMessage);
    } on Object {
      setFailure(emit, _errorMessageForFailure);
    }
  }

  Future<void> _onFavoriteToggled(EmployeeFavoriteToggled event, Emitter<BlocStatus> emit) async {
    final favorites = {..._favoriteIds};
    favorites.contains(event.employeeId) ? favorites.remove(event.employeeId) : favorites.add(event.employeeId);
    _favoriteIds = favorites;
    setUpdated(emit);
    try {
      await _repository.saveFavoriteIds(favorites);
      setLoadedOrEmpty(emit, isEmpty: _employees.isEmpty);
    } on Object {
      setFailure(emit, 'Favorit tidak dapat disimpan.');
    }
  }

  void _onFavoritesRefreshed(EmployeeFavoritesRefreshed event, Emitter<BlocStatus> emit) {
    _favoriteIds = _repository.getFavoriteIds();
    setUpdated(emit);
    setLoadedOrEmpty(emit, isEmpty: _employees.isEmpty);
  }

  static const _errorMessageForFailure = 'Terjadi kesalahan saat memuat data. Silakan coba lagi.';
  static const _networkErrorMessage = 'Koneksi terputus. Periksa internet lalu coba lagi.';

  void _sorterRequested(SorterRequested event, Emitter<BlocStatus> emit) {
    _sortIsAscending = event.isAscending;
    List<Employee> tempList = _employees;
    if (_sortIsAscending) {
      tempList.sort((a, b) => a.fullName.compareTo(b.fullName));
      _employees = tempList;
      setUpdated(emit);
      setLoaded(emit);

    } else {
      tempList.sort((a, b) => b.fullName.compareTo(a.fullName));
      _employees = tempList;
      setUpdated(emit);
      setLoaded(emit);
    }
  }
}
