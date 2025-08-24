import 'package:aksoft_app/core/validator/appointment_validators.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:aksoft_app/core/format/kyrgyz_phone_formatter.dart';
import 'package:aksoft_app/di/injection.dart';
import 'package:aksoft_app/domain/entities/appointment.dart';
import 'package:aksoft_app/domain/entities/service.dart';
import 'package:aksoft_app/domain/repositories/i_appointment_repository.dart';

class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({super.key, this.editing});
  final Appointment? editing;

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _notes;
  String? _serviceId;
  DateTime? _dateTime;

  late final IAppointmentRepository _repo;
  late final List<Service> _services;

  @override
  void initState() {
    super.initState();
    _repo = sl<IAppointmentRepository>();
    _services = _repo.listServices();

    final e = widget.editing;
    _name = TextEditingController(text: e?.clientName ?? '');
    _phone = TextEditingController(text: e?.clientPhone ?? '');
    _notes = TextEditingController(text: e?.notes ?? '');
    _serviceId = e?.serviceId;
    _dateTime = e?.dateTime.toLocal();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editing != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Редактировать' : 'Новая запись')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(
                  labelText: 'Имя клиента',
                  border: OutlineInputBorder(),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(
                  labelText: 'Телефон (+996 XXX XXX XXX)',
                  border: OutlineInputBorder(),
                ),
                inputFormatters: <TextInputFormatter>[KyrgyzPhoneFormatter()],
                keyboardType: TextInputType.phone,
                validator: validatePhone,
                onChanged: (value) {
              
                  if (value.isEmpty) {
                    _phone.text = '+996 ';
                    _phone.selection = const TextSelection.collapsed(offset: 5);
                  }
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _serviceId,
                items: _services
                    .map(
                      (s) => DropdownMenuItem(
                        value: s.id,
                        child: Text('${s.name} • ${s.durationMinutes} мин'),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => _serviceId = v),
                decoration: const InputDecoration(
                  labelText: 'Услуга',
                  border: OutlineInputBorder(),
                ),
                validator: validateService,
              ),
              const SizedBox(height: 12),
              _DateTimeField(
                initial: _dateTime,
                onPicked: (dt) => setState(() => _dateTime = dt),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _notes,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Примечания (опционально)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _onSave,
                icon: const Icon(Icons.save),
                label: Text(isEdit ? 'Сохранить изменения' : 'Создать'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    final name = _name.text;
    final phone = _phone.text;
    final err1 = validateName(name);
    final err2 = validatePhone(phone);
    final err3 = validateService(_serviceId);
    final err4 = validateDateTime(_dateTime);
    if ([err1, err2, err3, err4].any((e) => e != null)) {
      _formKey.currentState?.validate();
      return;
    }
    try {
      if (widget.editing == null) {
        await _repo.create(
          clientName: name.trim(),
          clientPhone: phone.trim(),
          serviceId: _serviceId!,
          dateTime: _dateTime!,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
      } else {
        await _repo.patch(
          widget.editing!.id,
          clientName: name.trim(),
          clientPhone: phone.trim(),
          serviceId: _serviceId!,
          dateTime: _dateTime!,
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Ошибка: $e')));
    }
  }
}

class _DateTimeField extends StatelessWidget {
  const _DateTimeField({required this.onPicked, this.initial});
  final DateTime? initial;
  final void Function(DateTime) onPicked;

  @override
  Widget build(BuildContext context) {
    final controller = TextEditingController(text: _fmt(initial));
    return TextFormField(
      readOnly: true,
      controller: controller,
      decoration: const InputDecoration(
        labelText: 'Дата и время',
        border: OutlineInputBorder(),
        suffixIcon: Icon(Icons.calendar_month),
      ),
      validator: (s) => validateDateTime(initial),
      onTap: () async {
        final now = DateTime.now();
        final d = await showDatePicker(
          context: context,
          firstDate: now,
          lastDate: now.add(const Duration(days: 365)),
          initialDate: initial ?? now.add(const Duration(hours: 1)),
        );
        if (d == null) return;
        final t = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(
            initial ?? now.add(const Duration(hours: 1)),
          ),
        );
        if (t == null) return;
        final picked = DateTime(d.year, d.month, d.day, t.hour, t.minute);
        onPicked(picked);
      },
    );
  }

  String _fmt(DateTime? dt) {
    if (dt == null) return '';
    return '${dt.toLocal()}';
  }
}
