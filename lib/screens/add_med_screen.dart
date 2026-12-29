import 'package:flutter/material.dart';
import '../db.dart';
import '../models.dart';
import '../notification_service.dart';

class AddMedScreen extends StatefulWidget {
  const AddMedScreen({super.key});
  @override
  State<AddMedScreen> createState() => _AddMedScreenState();
}

class _AddMedScreenState extends State<AddMedScreen> {
  final _name = TextEditingController();
  final _dosage = TextEditingController();
  final _note = TextEditingController();
  String _form = 'Таблетки';
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);

  final _forms = [
    'Таблетки',
    'Капсулы',
    'Сироп',
    'Капли',
    'Инъекции',
    'Витамины',
    'Спрей'
  ];

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _dosage.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название и дозировку')),
      );
      return;
    }
    final t = '${_time.hour.toString().padLeft(2, '0')}:'
        '${_time.minute.toString().padLeft(2, '0')}';
    final id = await DB.instance.addMed(Medication(
      name: _name.text.trim(),
      dosage: _dosage.text.trim(),
      form: _form,
      time: t,
      note: _note.text.trim(),
    ));
    await NotificationService.instance.scheduleDaily(
      id,
      'Пора принять лекарство',
      '${_name.text.trim()} — ${_dosage.text.trim()}',
      t,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новое лекарство')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Название',
              hintText: 'Например, Витамин D3',
              prefixIcon: Icon(Icons.medication_outlined),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _dosage,
            decoration: const InputDecoration(
              labelText: 'Дозировка',
              hintText: 'Например, 500 мг / 1 таблетка',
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
              hintText: 'Например, после еды',
              prefixIcon: Icon(Icons.notes),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.access_time),
              title: const Text('Время приёма'),
              trailing: Text(
                _time.format(context),
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              onTap: () async {
                final picked = await showTimePicker(
                    context: context, initialTime: _time);
                if (picked != null) setState(() => _time = picked);
              },
            ),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Сохранить'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }
}