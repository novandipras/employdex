part of '../employees_page.dart';

class EmployeeCardSkeleton extends StatelessWidget {
  const EmployeeCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    child: const Padding(
      padding: EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(radius: 28),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nama Lengkap Karyawan'),
                SizedBox(height: 6),
                Text('Jabatan Karyawan'),
                SizedBox(height: 8),
                Text('DEPARTMENT'),
              ],
            ),
          ),
          Icon(Icons.favorite_border),
        ],
      ),
    ),
  );
}

class EmployeeCard extends StatelessWidget {
  const EmployeeCard({
    super.key,
    required this.employee,
    required this.isFavorite,
  });

  final Employee employee;
  final bool isFavorite;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () async {
        await Navigator.of(
          context,
        ).pushNamed<void>(EmployeeDetailPage.routeName, arguments: employee.id);
        if (context.mounted) {
          context.read<EmployeeBloc>().add(const EmployeeFavoritesRefreshed());
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Hero(
              tag: 'employee-${employee.id}',
              child: SizedBox.square(
                dimension: 56,
                child: ClipOval(
                  child: ColoredBox(
                    color: const Color(0xFFE7ECFF),
                    child: employee.image.isEmpty
                        ? const Icon(Icons.person, color: Color(0xFF3157D5))
                        : Image.network(
                            employee.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.person,
                              color: Color(0xFF3157D5),
                            ),
                          ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    employee.fullName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    employee.jobTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    employee.department.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFF3157D5),
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: .4,
                    ),
                  ),
                ],
              ),
            ),
            FavoriteButton(
              isFavorite: isFavorite,
              onPressed: () => context.read<EmployeeBloc>().add(
                EmployeeFavoriteToggled(employee.id),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
