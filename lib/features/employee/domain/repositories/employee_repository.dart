import 'package:employ_dex/features/employee/domain/entities/employee.dart';

class EmployeePage {
  const EmployeePage({required this.employees, required this.total});

  final List<Employee> employees;
  final int total;
}

abstract interface class EmployeeRepository {
  Future<Employee> getEmployee(int employeeId);

  Future<EmployeePage> getEmployees({
    required int skip,
    required int limit,
    String query = '',
  });

  Set<int> getFavoriteIds();

  Future<void> saveFavoriteIds(Set<int> ids);
}
