part of 'employee_detail_bloc.dart';

sealed class EmployeeDetailEvent extends Equatable {
  const EmployeeDetailEvent();

  @override
  List<Object?> get props => [];
}

final class EmployeeDetailRequested extends EmployeeDetailEvent {
  const EmployeeDetailRequested(this.employeeId);

  final int employeeId;

  @override
  List<Object?> get props => [employeeId];
}

final class EmployeeDetailFavoriteToggled extends EmployeeDetailEvent {
  const EmployeeDetailFavoriteToggled();
}
