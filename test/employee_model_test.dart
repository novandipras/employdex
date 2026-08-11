import 'package:employ_dex/features/employee/data/models/employee_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EmployeeModel', () {
    test('memetakan seluruh field relevan dan nested object', () {
      final employee = EmployeeModel.fromJson({
        'id': 1,
        'firstName': 'Ayu',
        'lastName': 'Putri',
        'email': 'ayu@example.com',
        'phone': '+62 811',
        'image': 'https://example.com/ayu.png',
        'birthDate': '1995-08-17',
        'gender': 'female',
        'bloodGroup': 'O+',
        'university': 'Universitas Indonesia',
        'age': 30,
        'username': 'ayuputri',
        'role': 'admin',
        'address': {
          'address': 'Jalan Merdeka 1',
          'city': 'Jakarta',
          'state': 'DKI Jakarta',
          'postalCode': '10110',
          'country': 'Indonesia',
        },
        'company': {
          'department': 'Engineering',
          'name': 'EmployDex',
          'title': 'Engineer',
          'address': {'city': 'Bandung', 'country': 'Indonesia'},
        },
      }).toEntity();

      expect(employee.fullName, 'Ayu Putri');
      expect(employee.email, 'ayu@example.com');
      expect(employee.phone, '+62 811');
      expect(employee.image, 'https://example.com/ayu.png');
      expect(employee.birthDate, '1995-08-17');
      expect(employee.gender, 'female');
      expect(employee.bloodGroup, 'O+');
      expect(employee.university, 'Universitas Indonesia');
      expect(employee.age, 30);
      expect(employee.username, 'ayuputri');
      expect(employee.role, 'admin');
      expect(employee.department, 'Engineering');
      expect(employee.jobTitle, 'Engineer');
      expect(employee.companyName, 'EmployDex');
      expect(employee.address, contains('DKI Jakarta, 10110'));
      expect(employee.companyAddress, 'Bandung, Indonesia');
    });

    test('memberikan nilai aman untuk response kosong atau tipe salah', () {
      final employee = EmployeeModel.fromJson({
        'id': 'invalid',
        'age': 'invalid',
        'address': 'invalid',
        'company': null,
      }).toEntity();

      expect(employee.id, 0);
      expect(employee.fullName, ' ');
      expect(employee.age, 0);
      expect(employee.address, isEmpty);
      expect(employee.department, 'General');
      expect(employee.jobTitle, 'Employee');
    });
  });
}
