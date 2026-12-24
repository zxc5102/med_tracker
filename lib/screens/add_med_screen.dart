import 'package:flutter/material.dart';
import '../db.dart';
import '../models.dart';

class AddMedScreen extends StatefulWidget {
  const AddMedScreen({super.key});
  @override
  State<AddMedScreen> createState() => _AddMedScreenState();
}

class _AddMedScreenState extends State<AddMedScreen> {
  final _name = TextEditingController();
  final _dosage = TextEditingController();
  TimeOfDay _time = const TimeOfDay(hour: 8, minute: 0);

  Future<void> _save() async {
    if (_name.text.trim().isEmpty || _dosage.text.trim().isEmpty) return;
    final t = '${_time.hour.toString().padLeft(2, '0')}:'
        '${_time.minute.toString().padLeft(2, '0')}';
    await DB.instance.addMed(Medication(
        name: _name.text.trim(), dosage: _dosage.text.trim(), time: t));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Новое лекарство')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Название'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _dosage,
            decoration: const InputDecoration(labelText: 'Дозировка'),
          ),
          const SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Время приёма'),
            trailing: Text(_time.format(context)),
            onTap: () async {
              final picked =
                  await showTimePicker(context: context, initialTime: _time);
              if (picked != null) setState(() => _time = picked);
            },
          ),
          const SizedBox(height: 24),
          ElevatedButton(onPressed: _save, child: const Text('Сохранить')),
        ]),
      ),
    );
  }
}