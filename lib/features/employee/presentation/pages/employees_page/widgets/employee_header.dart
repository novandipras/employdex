part of '../employees_page.dart';

class EmployeesHeader extends StatelessWidget {
  const EmployeesHeader({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: TextField(
      onChanged: (query) =>
          context.read<EmployeeBloc>().add(EmployeeSearchChanged(query)),
      textInputAction: TextInputAction.search,
      decoration: const InputDecoration(
        hintText: 'Cari nama karyawan…',
        prefixIcon: Icon(Icons.search),
      ),
    ),
  );
}
