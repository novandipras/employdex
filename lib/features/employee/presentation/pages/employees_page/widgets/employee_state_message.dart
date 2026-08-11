part of '../employees_page.dart';

class EmployeeRetryMessage extends StatelessWidget {
  const EmployeeRetryMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String? message;

  @override
  Widget build(BuildContext context) => EmployeeStateMessage(
    icon: icon,
    title: title,
    message: message,
    action: FilledButton.icon(
      onPressed: () =>
          context.read<EmployeeBloc>().add(const EmployeesRequested()),
      icon: const Icon(Icons.refresh),
      label: const Text('Coba lagi'),
    ),
  );
}

class EmployeeStateMessage extends StatelessWidget {
  const EmployeeStateMessage({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!, textAlign: TextAlign.center),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    ),
  );
}
