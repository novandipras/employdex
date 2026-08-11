import 'package:employ_dex/features/employee/domain/entities/employee.dart';

class EmployeeModel {
  const EmployeeModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.image,
    required this.birthDate,
    required this.gender,
    required this.bloodGroup,
    required this.university,
    required this.username,
    required this.role,
    required this.age,
    required this.address,
    required this.company,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
    id: _asInt(json['id']),
    firstName: _asString(json['firstName']),
    lastName: _asString(json['lastName']),
    email: _asString(json['email']),
    phone: _asString(json['phone']),
    image: _asString(json['image']),
    birthDate: _asString(json['birthDate']),
    gender: _asString(json['gender']),
    bloodGroup: _asString(json['bloodGroup']),
    university: _asString(json['university']),
    username: _asString(json['username']),
    role: _asString(json['role']),
    age: _asInt(json['age']),
    address: AddressModel.fromJson(_asJsonMap(json['address'])),
    company: CompanyModel.fromJson(_asJsonMap(json['company'])),
  );

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String image;
  final String birthDate;
  final String gender;
  final String bloodGroup;
  final String university;
  final String username;
  final String role;
  final int age;
  final AddressModel address;
  final CompanyModel company;

  Employee toEntity() => Employee(
    id: id,
    firstName: firstName,
    lastName: lastName,
    email: email,
    phone: phone,
    image: image,
    department: company.department.isEmpty ? 'General' : company.department,
    jobTitle: company.title.isEmpty ? 'Employee' : company.title,
    companyName: company.name,
    address: address.formatted,
    companyAddress: company.address.formatted,
    birthDate: birthDate,
    gender: gender,
    bloodGroup: bloodGroup,
    university: university,
    username: username,
    role: role,
    age: age,
  );
}

class AddressModel {
  const AddressModel({
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
  });

  factory AddressModel.fromJson(Map<String, dynamic> json) => AddressModel(
    street: _asString(json['address']),
    city: _asString(json['city']),
    state: _asString(json['state']),
    postalCode: _asString(json['postalCode']),
    country: _asString(json['country']),
  );

  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String country;

  String get formatted => [
    street,
    city,
    state,
    postalCode,
    country,
  ].where((part) => part.isNotEmpty).join(', ');
}

class CompanyModel {
  const CompanyModel({
    required this.department,
    required this.name,
    required this.title,
    required this.address,
  });

  factory CompanyModel.fromJson(Map<String, dynamic> json) => CompanyModel(
    department: _asString(json['department']),
    name: _asString(json['name']),
    title: _asString(json['title']),
    address: AddressModel.fromJson(_asJsonMap(json['address'])),
  );

  final String department;
  final String name;
  final String title;
  final AddressModel address;
}

String _asString(Object? value) => value is String ? value : '';

int _asInt(Object? value) => value is num ? value.toInt() : 0;

Map<String, dynamic> _asJsonMap(Object? value) =>
    value is Map<String, dynamic> ? value : const {};
