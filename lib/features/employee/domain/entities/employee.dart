import 'package:equatable/equatable.dart';

class Employee extends Equatable {
  const Employee({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.image,
    required this.department,
    required this.jobTitle,
    this.companyName = '',
    this.address = '',
    this.birthDate = '',
    this.gender = '',
    this.bloodGroup = '',
    this.university = '',
    this.username = '',
    this.role = '',
    this.age = 0,
    this.companyAddress = '',
  });

  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String image;
  final String department;
  final String jobTitle;
  final String companyName;
  final String address;
  final String birthDate;
  final String gender;
  final String bloodGroup;
  final String university;
  final String username;
  final String role;
  final int age;
  final String companyAddress;

  String get fullName => '$firstName $lastName';

  @override
  List<Object?> get props => [
    id,
    firstName,
    lastName,
    email,
    phone,
    image,
    department,
    jobTitle,
    companyName,
    address,
    birthDate,
    gender,
    bloodGroup,
    university,
    username,
    role,
    age,
    companyAddress,
  ];
}
