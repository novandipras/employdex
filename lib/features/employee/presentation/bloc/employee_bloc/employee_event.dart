part of 'employee_bloc.dart';

sealed class EmployeeEvent extends Equatable {
  const EmployeeEvent();

  @override
  List<Object?> get props => [];
}

final class EmployeesRequested extends EmployeeEvent {
  const EmployeesRequested();
}

final class EmployeeSearchChanged extends EmployeeEvent {
  const EmployeeSearchChanged(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

final class MoreEmployeesRequested extends EmployeeEvent {
  const MoreEmployeesRequested();
}

final class SorterRequested extends EmployeeEvent {
  const SorterRequested ({this.isAscending = true}) ;

  final bool isAscending;
}

final class EmployeeFavoriteToggled extends EmployeeEvent {
  const EmployeeFavoriteToggled(this.employeeId);

  final int employeeId;

  @override
  List<Object?> get props => [employeeId];
}

final class EmployeeFavoritesRefreshed extends EmployeeEvent {
  const EmployeeFavoritesRefreshed();
}
