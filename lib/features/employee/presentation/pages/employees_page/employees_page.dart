import 'package:employ_dex/core/bloc/base_bloc.dart';
import 'package:employ_dex/features/employee/domain/entities/employee.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_bloc/employee_bloc.dart';
import 'package:employ_dex/features/employee/presentation/pages/employee_detail_page/employee_detail_page.dart';
import 'package:employ_dex/features/employee/presentation/widgets/employee_app_bar/employee_app_bar.dart';
import 'package:employ_dex/features/employee/presentation/widgets/favorite_button/favorite_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

part 'widgets/employee_card.dart';

part 'widgets/employee_header.dart';

part 'widgets/employee_list.dart';

part 'widgets/employee_state_message.dart';

class EmployeesPage extends StatefulWidget {
  const EmployeesPage({super.key});

  static const routeName = '/';

  @override
  State<EmployeesPage> createState() => EmployeesPageState();
}

class EmployeesPageState extends State<EmployeesPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.extentAfter < 300) {
      context.read<EmployeeBloc>().add(const MoreEmployeesRequested());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: const EmployeeAppBar(title: 'Daftar Karyawan', showThemeToggle: true),
    body: SafeArea(
      child: BlocConsumer<EmployeeBloc, BlocStatus>(
        listenWhen: (previous, current) =>
            (current == BlocStatus.failure || current == BlocStatus.noInternet) && context.read<EmployeeBloc>().employees.isNotEmpty,
        listener: (context, state) {
          final bloc = context.read<EmployeeBloc>();
          final message = bloc.errorMessage;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                action: SnackBarAction(label: 'Coba lagi', onPressed: () => bloc.add(const EmployeesRequested())),
              ),
            );
          }
        },
        builder: (context, state) {
          final bloc = context.read<EmployeeBloc>();
          return Column(
            children: [
              const EmployeesHeader(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: GestureDetector(
                    onTap: () {
                      context.read<EmployeeBloc>().add(SorterRequested(isAscending: !bloc.sortIsAscending));
                    },
                    child: Text(bloc.sortIsAscending ? 'a-z' : 'z-a', style: Theme.of(context).textTheme.titleMedium),
                  ),
                ),
              ),
              Expanded(child: EmployeeList(state, bloc, _scrollController)),
            ],
          );
        },
      ),
    ),
  );
}
