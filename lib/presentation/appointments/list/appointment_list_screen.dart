import 'package:aksoft_app/presentation/appointments/details/appointment_details_screen.dart';
import 'package:aksoft_app/presentation/appointments/form/appointment_form_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:aksoft_app/di/injection.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:aksoft_app/domain/entities/service.dart';
import 'package:aksoft_app/domain/repositories/i_appointment_repository.dart';
import '../bloc/appointment_list_bloc.dart';

class AppointmentListScreen extends StatelessWidget {
  const AppointmentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AppointmentListBloc(sl<IAppointmentRepository>())
            ..add(const AppointmentListEvent.started()),
      child: const _Body(),
    );
  }
}

class _Body extends StatefulWidget {
  const _Body();

  @override
  State<_Body> createState() => _BodyState();
}

class _BodyState extends State<_Body> {
  final _controller = ScrollController();
  final _search = TextEditingController();
  late final List<Service> _services;

  @override
  void initState() {
    super.initState();
    _services = sl<IAppointmentRepository>().listServices();
    _controller.addListener(() {
      if (_controller.position.pixels >=
          _controller.position.maxScrollExtent - 200) {
        context.read<AppointmentListBloc>().add(
          const AppointmentListEvent.loadMore(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              'Записи',
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            Text(
              'Управление записями клиентов',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final changed = await Navigator.of(context).push<bool>(
            MaterialPageRoute(builder: (_) => const AppointmentFormScreen()),
          );
          if (changed == true && context.mounted) {
            context.read<AppointmentListBloc>().add(
              const AppointmentListEvent.refresh(),
            );
          }
        },
        label: const Text('Добавить'),
        icon: const Icon(Icons.add),
      ),
      body: BlocBuilder<AppointmentListBloc, AppointmentListState>(
        builder: (context, s) {
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Поиск по имени',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => context
                            .read<AppointmentListBloc>()
                            .add(AppointmentListEvent.queryChanged(v)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    SizedBox(
                      width: 200,
                      child: DropdownButtonFormField<AppointmentStatus?>(
                        value: s.status,
                        items: <DropdownMenuItem<AppointmentStatus?>>[
                          const DropdownMenuItem(
                            value: null,
                            child: Text('Все'),
                          ),
                          ...AppointmentStatus.values.map(
                            (st) => DropdownMenuItem(
                              value: st,
                              child: Text(_statusLabel(st)),
                            ),
                          ),
                        ],
                        onChanged: (val) => context
                            .read<AppointmentListBloc>()
                            .add(AppointmentListEvent.statusChanged(val)),
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (s.loading && s.items.isEmpty) const LinearProgressIndicator(),
              if (s.error != null && s.items.isEmpty)
                Expanded(child: Center(child: Text('Ошибка: ${s.error}'))),
              if (!s.loading && s.items.isEmpty && s.error == null)
                const Expanded(child: Center(child: Text('Ничего не найдено'))),
              if (s.items.isNotEmpty)
                Expanded(
                  child: RefreshIndicator.adaptive(
                    onRefresh: () async => context
                        .read<AppointmentListBloc>()
                        .add(const AppointmentListEvent.refresh()),
                    child: ListView.builder(
                      controller: _controller,
                      itemCount: s.items.length + (s.canLoadMore ? 1 : 0),
                      itemBuilder: (ctx, i) {
                        if (i == s.items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final a = s.items[i];
                        return Card(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () async {
                              final changed = await Navigator.of(context)
                                  .push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AppointmentDetailsScreen(id: a.id),
                                    ),
                                  );
                              if (changed == true && context.mounted) {
                                context.read<AppointmentListBloc>().add(
                                  const AppointmentListEvent.refresh(),
                                );
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              a.clientName,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .titleLarge
                                                  ?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.schedule,
                                                  size: 16,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withOpacity(0.6),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _fmtDate(a.dateTime),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSurface
                                                                  .withOpacity(
                                                                    0.7,
                                                                  ),
                                                        ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.spa,
                                                  size: 16,
                                                  color: Theme.of(context)
                                                      .colorScheme
                                                      .onSurface
                                                      .withOpacity(0.6),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    _serviceShort(a.serviceId),
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodyMedium
                                                        ?.copyWith(
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .onSurface
                                                                  .withOpacity(
                                                                    0.7,
                                                                  ),
                                                        ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      _StatusChip(status: a.status),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _fmtDate(DateTime dt) {
    final local = dt.toLocal();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final appointmentDate = DateTime(local.year, local.month, local.day);

    if (appointmentDate == today) {
      return 'Сегодня в ${_formatTime(local)}';
    } else if (appointmentDate == today.add(const Duration(days: 1))) {
      return 'Завтра в ${_formatTime(local)}';
    } else if (appointmentDate == today.add(const Duration(days: -1))) {
      return 'Вчера в ${_formatTime(local)}';
    } else {
      return '${_formatDate(local)} в ${_formatTime(local)}';
    }
  }

  String _formatTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  String _formatDate(DateTime dt) {
    final months = [
      'янв',
      'фев',
      'мар',
      'апр',
      'май',
      'июн',
      'июл',
      'авг',
      'сен',
      'окт',
      'ноя',
      'дек',
    ];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  String _serviceShort(String id) {
    final service = _services.firstWhere(
      (s) => s.id == id,
      orElse: () => const Service(
        id: '',
        name: 'Неизвестная услуга',
        durationMinutes: 0,
        price: 0,
      ),
    );
    return service.name;
  }

  static String _statusLabel(AppointmentStatus st) {
    switch (st) {
      case AppointmentStatus.pending:
        return 'Ожидает';
      case AppointmentStatus.confirmed:
        return 'Подтверждена';
      case AppointmentStatus.completed:
        return 'Завершена';
      case AppointmentStatus.cancelled:
        return 'Отменена';
    }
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: textColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
