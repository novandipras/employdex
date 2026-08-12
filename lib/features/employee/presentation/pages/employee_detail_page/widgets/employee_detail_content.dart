part of '../employee_detail_page.dart';

const _skeletonEmployee = Employee(
  id: -1,
  firstName: 'Nama',
  lastName: 'Karyawan',
  email: 'email.karyawan@example.com',
  phone: '+62 812 3456 7890',
  image: '',
  department: 'Engineering Department',
  jobTitle: 'Jabatan Karyawan',
  companyName: 'Nama Perusahaan Karyawan',
  address: 'Alamat lengkap karyawan berada di sini',
  birthDate: '1990-01-01',
  gender: 'Gender',
  bloodGroup: 'O+',
  university: 'Nama Universitas Karyawan',
  username: 'username.karyawan',
  role: 'employee',
  age: 30,
  companyAddress: 'Alamat kantor perusahaan berada di sini',
);

class EmployeeDetails extends StatelessWidget {
  const EmployeeDetails({super.key, required this.employee, this.onRefresh});

  final Employee employee;
  final RefreshCallback? onRefresh;

  String _displayValue(String value) => value.isEmpty ? '-' : value;

  @override
  Widget build(BuildContext context) {
    final content = SelectionArea(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          children: [
            ProfileHeader(employee: employee),
            const SizedBox(height: 18),
            DetailSection(
              title: 'Kontak',
              children: [
                DetailRow(
                  icon: Icons.email_outlined,
                  label: 'Email',
                  value: _displayValue(employee.email),
                ),
                DetailRow(
                  icon: Icons.phone_outlined,
                  label: 'Telepon',
                  value: _displayValue(employee.phone),
                ),
                DetailRow(
                  icon: Icons.alternate_email,
                  label: 'Username',
                  value: _displayValue(employee.username),
                ),
                DetailRow(
                  icon: Icons.location_on_outlined,
                  label: 'Alamat',
                  value: _displayValue(employee.address),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DetailSection(
              title: 'Pekerjaan',
              children: [
                DetailRow(
                  icon: Icons.work_outline,
                  label: 'Jabatan',
                  value: _displayValue(employee.jobTitle),
                ),
                DetailRow(
                  icon: Icons.groups_outlined,
                  label: 'Department',
                  value: _displayValue(employee.department),
                ),
                DetailRow(
                  icon: Icons.business_outlined,
                  label: 'Perusahaan',
                  value: _displayValue(employee.companyName),
                ),
                DetailRow(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Role',
                  value: _displayValue(employee.role),
                ),
                DetailRow(
                  icon: Icons.location_city_outlined,
                  label: 'Alamat kantor',
                  value: _displayValue(employee.companyAddress),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DetailSection(
              title: 'Informasi pribadi',
              children: [
                DetailRow(
                  icon: Icons.numbers,
                  label: 'Usia',
                  value: employee.age == 0 ? '-' : '${employee.age} tahun',
                ),
                DetailRow(
                  icon: Icons.cake_outlined,
                  label: 'Tanggal lahir',
                  value: _displayValue(employee.birthDate),
                ),
                DetailRow(
                  icon: Icons.person_outline,
                  label: 'Gender',
                  value: _displayValue(employee.gender),
                ),
                DetailRow(
                  icon: Icons.bloodtype_outlined,
                  label: 'Golongan darah',
                  value: _displayValue(employee.bloodGroup),
                ),
                DetailRow(
                  icon: Icons.school_outlined,
                  label: 'Universitas',
                  value: _displayValue(employee.university),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return onRefresh == null
        ? content
        : RefreshIndicator(onRefresh: onRefresh!, child: content);
  }
}

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.employee});

  final Employee employee;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Hero(
            tag: 'employee-${employee.id}',
            child: SizedBox.square(
              dimension: 144,
              child: ClipOval(
                child: ColoredBox(
                  color: colorScheme.surface,
                  child: employee.image.isEmpty
                      ? Icon(Icons.person, size: 72, color: colorScheme.primary)
                      : Image.network(
                          employee.image,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.person,
                            size: 72,
                            color: colorScheme.primary,
                          ),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            employee.fullName,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            employee.jobTitle,
            textAlign: TextAlign.center,
            style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 16),
          ),
        ],
      ),
    );
  }
}

class DetailSection extends StatelessWidget {
  const DetailSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    ),
  );
}

class DetailRow extends StatelessWidget {
  const DetailRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 21, color: colorScheme.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 104,
            child: Text(
              label,
              style: TextStyle(color: colorScheme.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
