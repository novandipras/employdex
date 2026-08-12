part of '../employees_page.dart';

class EmployeeList extends StatelessWidget {
  const EmployeeList(this.state, this.bloc, this.controller, {super.key});

  final BlocStatus state;
  final EmployeeBloc bloc;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    if (state == BlocStatus.loading) {
      return const EmployeeListSkeleton();
    }
    if (state == BlocStatus.noInternet && bloc.employees.isEmpty) {
      return EmployeeRetryMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Koneksi terputus',
        message: bloc.errorMessage,
      );
    }
    if (state == BlocStatus.failure && bloc.employees.isEmpty) {
      return EmployeeRetryMessage(
        icon: Icons.error_outline_rounded,
        title: 'Terjadi kesalahan',
        message: bloc.errorMessage,
      );
    }
    if (state == BlocStatus.empty || bloc.employees.isEmpty) {
      return const EmployeeStateMessage(
        icon: Icons.person_search_outlined,
        title: 'Karyawan tidak ditemukan',
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        final bloc = context.read<EmployeeBloc>()
          ..add(const EmployeesRequested());
        await bloc.stream.firstWhere(
          (next) =>
              next == BlocStatus.loaded ||
              next == BlocStatus.empty ||
              next == BlocStatus.noInternet ||
              next == BlocStatus.failure,
        );
      },
      child: ListView.separated(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        itemCount:
            bloc.employees.length + (state == BlocStatus.loadingMore ? 1 : 0),
        separatorBuilder: (context, index) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          if (index == bloc.employees.length) {
            return const Skeletonizer(child: EmployeeCardSkeleton());
          }
          final employee = bloc.employees[index];
          return EmployeeCard(
            employee: employee,
            isFavorite: bloc.favoriteIds.contains(employee.id),
          );
        },
      ),
    );
  }
}

class EmployeeListSkeleton extends StatelessWidget {
  const EmployeeListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Skeletonizer(
    child: ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      itemCount: 6,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) => const EmployeeCardSkeleton(),
    ),
  );
}
