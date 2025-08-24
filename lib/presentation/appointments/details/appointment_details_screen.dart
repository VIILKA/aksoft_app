import 'package:flutter/material.dart';
import 'package:aksoft_app/di/injection.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:aksoft_app/domain/entities/service.dart';
import 'package:aksoft_app/domain/repositories/i_appointment_repository.dart';
import 'package:aksoft_app/presentation/appointments/form/appointment_form_screen.dart';

class AppointmentDetailsScreen extends StatefulWidget {
  const AppointmentDetailsScreen({super.key, required this.id});
  final String id;

  @override
  State<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState extends State<AppointmentDetailsScreen> {
  final repo = sl<IAppointmentRepository>();
  Appointment? a;
  String? error;
  bool loading = true;
  late final List<Service> _services;

  @override
  void initState() {
    super.initState();
    _services = repo.listServices();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      loading = true;
      error = null;
    });
    try {
      a = await repo.fetchAppointment(widget.id);
    } catch (e) {
      error = e.toString();
    } finally {
      if (mounted)
        setState(() {
          loading = false;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Детали записи'),
        actions: [
          if (a != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final changed = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => AppointmentFormScreen(editing: a),
                  ),
                );
                if (changed == true) {
                  await _load();
                  if (mounted) Navigator.of(context).pop(true);
                }
              },
            ),
          if (a != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Удалить запись?'),
                    content: const Text('Действие необратимо.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Отмена'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Удалить'),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  try {
                    await repo.delete(widget.id);
                    if (!mounted) return;
                    Navigator.of(context).pop(true);
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
                  }
                }
              },
            ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : (error != null)
          ? Center(child: Text('Ошибка: $error'))
          : _Details(a: a!, services: _services),
      bottomNavigationBar: (a != null)
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: _StatusButton(
                      a: a!,
                      target: AppointmentStatus.pending,
                      label: 'Ожидает',
                      onChanged: _changeStatus,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusButton(
                      a: a!,
                      target: AppointmentStatus.confirmed,
                      label: 'Подтверждена',
                      onChanged: _changeStatus,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusButton(
                      a: a!,
                      target: AppointmentStatus.completed,
                      label: 'Завершена',
                      onChanged: _changeStatus,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _StatusButton(
                      a: a!,
                      target: AppointmentStatus.cancelled,
                      label: 'Отменена',
                      onChanged: _changeStatus,
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Future<void> _changeStatus(AppointmentStatus st) async {
    try {
      final updated = await repo.patch(widget.id, status: st);
      setState(() => a = updated);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Статус обновлён')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    }
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.a, required this.services});
  final Appointment a;
  final List<Service> services;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primary.withOpacity(0.1),
                      child: Icon(
                        Icons.person,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            a.clientName,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          _StatusChip(status: a.status),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Информация о записи',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 20),

                _InfoRow(
                  icon: Icons.phone,
                  label: 'Телефон',
                  value: a.clientPhone,
                ),
                const SizedBox(height: 16),

                _InfoRow(
                  icon: Icons.spa,
                  label: 'Услуга',
                  value: _getServiceName(a.serviceId),
                ),
                const SizedBox(height: 16),

                _InfoRow(
                  icon: Icons.schedule,
                  label: 'Дата и время',
                  value: _formatDateTime(a.dateTime),
                ),
                const SizedBox(height: 16),

                _InfoRow(
                  icon: Icons.calendar_today,
                  label: 'Создана',
                  value: _formatDate(a.createdAt),
                ),
              ],
            ),
          ),
        ),

        if (a.notes != null && a.notes!.isNotEmpty) ...[
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Примечания',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    a.notes!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  String _getServiceName(String serviceId) {
    final service = services.firstWhere(
      (s) => s.id == serviceId,
      orElse: () => const Service(
        id: '',
        name: 'Неизвестная услуга',
        durationMinutes: 0,
        price: 0,
      ),
    );
    return service.name;
  }

  String _formatDateTime(DateTime dt) {
    final local = dt.toLocal();
    final months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];

    return '${local.day} ${months[local.month - 1]} ${local.year} в ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final months = [
      'января',
      'февраля',
      'марта',
      'апреля',
      'мая',
      'июня',
      'июля',
      'августа',
      'сентября',
      'октября',
      'ноября',
      'декабря',
    ];

    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withOpacity(0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final AppointmentStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    String label;
    IconData icon;

    switch (status) {
      case AppointmentStatus.pending:
        backgroundColor = const Color(0xFFFFF8E1);
        textColor = const Color(0xFFF57C00);
        label = 'Ожидает';
        icon = Icons.schedule;
        break;
      case AppointmentStatus.confirmed:
        backgroundColor = const Color(0xFFE3F2FD);
        textColor = const Color(0xFF1976D2);
        label = 'Подтверждена';
        icon = Icons.check_circle_outline;
        break;
      case AppointmentStatus.completed:
        backgroundColor = const Color(0xFFE8F5E8);
        textColor = const Color(0xFF388E3C);
        label = 'Завершена';
        icon = Icons.done_all;
        break;
      case AppointmentStatus.cancelled:
        backgroundColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFD32F2F);
        label = 'Отменена';
        icon = Icons.cancel_outlined;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: textColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusButton extends StatelessWidget {
  const _StatusButton({
    required this.a,
    required this.target,
    required this.label,
    required this.onChanged,
  });
  final Appointment a;
  final AppointmentStatus target;
  final String label;
  final void Function(AppointmentStatus) onChanged;

  @override
  Widget build(BuildContext context) {
    final selected = a.status == target;

    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (target) {
      case AppointmentStatus.pending:
        backgroundColor = selected
            ? const Color(0xFFFFF8E1)
            : Colors.grey.shade100;
        textColor = selected ? const Color(0xFFF57C00) : Colors.grey.shade600;
        icon = Icons.schedule;
        break;
      case AppointmentStatus.confirmed:
        backgroundColor = selected
            ? const Color(0xFFE3F2FD)
            : Colors.grey.shade100;
        textColor = selected ? const Color(0xFF1976D2) : Colors.grey.shade600;
        icon = Icons.check_circle_outline;
        break;
      case AppointmentStatus.completed:
        backgroundColor = selected
            ? const Color(0xFFE8F5E8)
            : Colors.grey.shade100;
        textColor = selected ? const Color(0xFF388E3C) : Colors.grey.shade600;
        icon = Icons.done_all;
        break;
      case AppointmentStatus.cancelled:
        backgroundColor = selected
            ? const Color(0xFFFFEBEE)
            : Colors.grey.shade100;
        textColor = selected ? const Color(0xFFD32F2F) : Colors.grey.shade600;
        icon = Icons.cancel_outlined;
        break;
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? textColor.withOpacity(0.3) : Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: selected ? null : () => onChanged(target),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: textColor),
                const SizedBox(height: 3),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
