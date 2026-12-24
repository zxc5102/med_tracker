import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../db.dart';

class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});
  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  List<Map<String, dynamic>> _rows = [];
  final _date = DateFormat('yyyy-MM-dd').format(DateTime.now());

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rows = await DB.instance.getToday(_date);
    setState(() => _rows = rows);
  }

  Future<void> _mark(int id, String s) async {
    await DB.instance.mark(id, s);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Сегодня')),
      body: _rows.isEmpty
          ? const Center(child: Text('Нет лекарств'))
          : ListView.builder(
              itemCount: _rows.length,
              itemBuilder: (_, i) {
                final r = _rows[i];
                final status = r['status'] as String;
                final icon = status == 'taken'
                    ? Icons.check_circle
                    : status == 'missed'
                        ? Icons.cancel
                        : Icons.medication;
                final color = status == 'taken'
                    ? Colors.green
                    : status == 'missed'
                        ? Colors.red
                        : Colors.orange;
                return ListTile(
                  leading: Icon(icon, color: color),
                  title: Text('${r['name']} — ${r['dosage']}'),
                  subtitle: Text('Время: ${r['time']}'),
                  trailing: status == 'pending'
                      ? Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () => _mark(r['id'] as int, 'taken'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () => _mark(r['id'] as int, 'missed'),
                          ),
                        ])
                      : Text(status == 'taken' ? 'Принято' : 'Пропущено'),
                );
              },
            ),
    );
  }
}