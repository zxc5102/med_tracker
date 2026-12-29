import 'package:flutter/material.dart';
import '../db.dart';
import '../models.dart';
import '../notification_service.dart';

class AddMedScreen extends StatefulWidget {
  final Medication? editMed;
  const AddMedScreen({super.key, this.editMed});

  @override
  State<AddMedScreen> createState() => _AddMedScreenState();
}

class _AddMedScreenState extends State<AddMedScreen> {
  late TextEditingController _name;
  late TextEditingController _dosage;
  late TextEditingController _note;
  String _form = 'Таблетки';
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);
  DateTime? _startDate;
  DateTime? _endDate;

  final _forms = [
    'Таблетки',
    'Капсулы',
    'Сироп',
    'Капли',
    'Инъекции',
    'Витамины',
    'Спрей',
  ];

  @override
  void initState() {
    super.initState();
    final m = widget.editMed;
    _name = TextEditingController(text: m?.name ?? '');
    _dosage = TextEditingController(text: m?.dosage ?? '');
    _note = TextEditingController(text: m?.note ?? '');
    if (m != null) {
      _form = m.form;
      final parts = m.time.split(':');
      _time = TimeOfDay(
        hour: int.parse(parts[0]),
        minute: int.parse(parts[1]),
      );
      if (m.startDate != null) _startDate = DateTime.tryParse(m.startDate!);
      if (m.endDate != null) _endDate = DateTime.tryParse(m.endDate!);
    }
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _dosage.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название и дозировку')),
      );
      return;
    }

    final t = '${_time.hour.toString().padLeft(2, '0')}:'
        '${_time.minute.toString().padLeft(2, '0')}';

    final med = Medication(
      id: widget.editMed?.id,
      name: _name.text.trim(),
      dosage: _dosage.text.trim(),
      form: _form,
      time: t,
      note: _note.text.trim(),
      startDate: _startDate?.toIso8601String().substring(0, 10),
      endDate: _endDate?.toIso8601String().substring(0, 10),
    );

    int id;
    if (widget.editMed == null) {
      id = await DB.instance.addMed(med);
    } else {
      id = widget.editMed!.id!;
      await DB.instance.updateMed(med);
      await NotificationService.instance.cancel(id);
    }

    await NotificationService.instance.scheduleDaily(
      id,
      'Пора принять лекарство',
      '${_name.text.trim()} — ${_dosage.text.trim()}',
      t,
    );

    if (mounted) Navigator.pop(context);
  }

  Future<void> _pickDate(bool start) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        if (start) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editMed == null ? 'Новое лекарство' : 'Редактировать',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Название',
              prefixIcon: Icon(Icons.medication_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _dosage,
            decoration: const InputDecoration(
              labelText: 'Дозировка',
              prefixIcon: Icon(Icons.straighten),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _form,
            decoration: const InputDecoration(
              labelText: 'Форма выпуска',
              prefixIcon: Icon(Icons.category_outlined),
              border: OutlineInputBorder(),
            ),
            items: _forms
                .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                .toList(),
            onChanged: (v) => setState(() => _form = v!),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _note,
            decoration: const InputDecoration(
              labelText: 'Заметка (необязательно)',
              prefixIcon: Icon(Icons.notes),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Время приёма'),
              trailing: Text(
                _time.format(context),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: _time,
                );
                if (picked != null) setState(() => _time = picked);
              },
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(true),
                  icon: const Icon(Icons.event),
                  label: Text(
                    _startDate == null
                        ? 'Начало курса'
                        : '${_startDate!.day}.${_startDate!.month}.${_startDate!.year}',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _pickDate(false),
                  icon: const Icon(Icons.event_busy),
                  label: Text(
                    _endDate == null
                        ? 'Конец курса'
                        : '${_endDate!.day}.${_endDate!.month}.${_endDate!.year}',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Сохранить'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}