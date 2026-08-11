import 'package:employ_dex/features/employee/domain/entities/employee.dart';
import 'package:employ_dex/features/employee/domain/repositories/employee_repository.dart';

typedef EmployeesHandler =
    Future<EmployeePage> Function(int skip, int limit, String query);

class EmployeeRequest {
  const EmployeeRequest(this.skip, this.limit, this.query);

  final int skip;
  final int limit;
  final String query;
}

class FakeEmployeeRepository implements EmployeeRepository {
  FakeEmployeeRepository({
    this.employees = sampleEmployees,
    this.detailEmployee,
    Set<int>? favoriteIds,
    this.employeesHandler,
  }) : favoriteIds = favoriteIds ?? {};

  final List<Employee> employees;
  Employee? detailEmployee;
  Set<int> favoriteIds;
  EmployeesHandler? employeesHandler;
  Object? listError;
  Object? detailError;
  Object? saveError;
  int detailCalls = 0;
  int saveCalls = 0;
  final requests = <EmployeeRequest>[];

  @override
  Future<Employee> getEmployee(int employeeId) async {
    detailCalls++;
    if (detailError case final error?) throw error;
    return detailEmployee ??
        employees.firstWhere((employee) => employee.id == employeeId);
  }

  @override
  Future<EmployeePage> getEmployees({
    required int skip,
    required int limit,
    String query = '',
  }) async {
    requests.add(EmployeeRequest(skip, limit, query));
    if (listError case final error?) throw error;
    final handler = employeesHandler;
    if (handler != null) return handler(skip, limit, query);
    return EmployeePage(
      employees: employees.skip(skip).take(limit).toList(growable: false),
      total: employees.length,
    );
  }

  @override
  Set<int> getFavoriteIds() => {...favoriteIds};

  @override
  Future<void> saveFavoriteIds(Set<int> ids) async {
    saveCalls++;
    if (saveError case final error?) throw error;
    favoriteIds = {...ids};
  }
}

const sampleEmployees = [
  Employee(
    id: 1,
    firstName: 'Ayu',
    lastName: 'Putri',
    email: 'ayu@example.com',
    phone: '+62 811',
    image: '',
    department: 'Engineering',
    jobTitle: 'Engineer',
    companyName: 'EmployDex',
    address: 'Jakarta, Indonesia',
    birthDate: '1995-08-17',
    gender: 'female',
    bloodGroup: 'O+',
    university: 'Universitas Indonesia',
  ),
  Employee(
    id: 2,
    firstName: 'Budi',
    lastName: 'Santoso',
    email: 'budi@example.com',
    phone: '+62 812',
    image: '',
    department: 'Design',
    jobTitle: 'Designer',
  ),
  Employee(
    id: 3,
    firstName: 'Citra',
    lastName: 'Lestari',
    email: 'citra@example.com',
    phone: '+62 813',
    image: '',
    department: 'People',
    jobTitle: 'Recruiter',
  ),
];
