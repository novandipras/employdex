import 'package:employ_dex/core/bloc/base_bloc.dart';
import 'package:employ_dex/core/di/injection.dart';
import 'package:employ_dex/features/employee/domain/entities/employee.dart';
import 'package:employ_dex/features/employee/presentation/bloc/employee_detail_bloc/employee_detail_bloc.dart';
import 'package:employ_dex/features/employee/presentation/widgets/employee_app_bar/employee_app_bar.dart';
import 'package:employ_dex/features/employee/presentation/widgets/favorite_button/favorite_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:skeletonizer/skeletonizer.dart';

part 'widgets/employee_detail_content.dart';
part 'widgets/employee_detail_state.dart';

class EmployeeDetailPage extends StatelessWidget {
  const EmployeeDetailPage({super.key, required this.employeeId});

  static const routeName = '/employee-detail';

  final int employeeId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        getIt<EmployeeDetailBloc>()..add(EmployeeDetailRequested(employeeId)),
    child: EmployeeDetailView(employeeId: employeeId),
  );
}

class EmployeeDetailView extends StatelessWidget {
  const EmployeeDetailView({super.key, required this.employeeId});

  final int employeeId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: EmployeeAppBar(
      title: 'Detail Karyawan',
      actions: [
        BlocBuilder<EmployeeDetailBloc, BlocStatus>(
          builder: (context, state) {
            final bloc = context.read<EmployeeDetailBloc>();
            if (bloc.employee == null) return const SizedBox(width: 48);
            return FavoriteButton(
              isFavorite: bloc.isFavorite,
              onPressed: () => bloc.add(const EmployeeDetailFavoriteToggled()),
            );
          },
        ),
        const SizedBox(width: 8),
      ],
    ),
    body: BlocConsumer<EmployeeDetailBloc, BlocStatus>(
      listenWhen: (previous, current) =>
          (current == BlocStatus.failure || current == BlocStatus.noInternet) &&
          context.read<EmployeeDetailBloc>().employee != null,
      listener: (context, state) {
        final bloc = context.read<EmployeeDetailBloc>();
        final message = bloc.errorMessage;
        if (message != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              action: SnackBarAction(
                label: 'Coba lagi',
                onPressed: () => bloc.add(EmployeeDetailRequested(employeeId)),
              ),
            ),
          );
        }
      },
      builder: (context, state) {
        final bloc = context.read<EmployeeDetailBloc>();
        if (state == BlocStatus.initial || state == BlocStatus.loading) {
          return const Skeletonizer(
            child: EmployeeDetails(employee: _skeletonEmployee),
          );
        }
        if (state == BlocStatus.noInternet && bloc.employee == null) {
          return DetailMessage(
            icon: Icons.wifi_off_rounded,
            title: 'Koneksi terputus',
            message: bloc.errorMessage,
            onRetry: () => bloc.add(EmployeeDetailRequested(employeeId)),
          );
        }
        if (state == BlocStatus.failure && bloc.employee == null) {
          return DetailMessage(
            icon: Icons.error_outline_rounded,
            title: 'Terjadi kesalahan',
            message: bloc.errorMessage,
            onRetry: () => bloc.add(EmployeeDetailRequested(employeeId)),
          );
        }
        return EmployeeDetails(
          employee: bloc.employee!,
          onRefresh: () async {
            bloc.add(EmployeeDetailRequested(employeeId));
            await bloc.stream.firstWhere(
              (next) =>
                  next == BlocStatus.loaded ||
                  next == BlocStatus.noInternet ||
                  next == BlocStatus.failure,
            );
          },
        );
      },
    ),
  );
}
