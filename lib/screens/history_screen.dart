import 'package:flutter/material.dart';
import '../db.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});
  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, dynamic>> _rows = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final r = await DB.instance.getHistory();
    setState(() => _rows = r);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('История приёмов')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _rows.isEmpty
            ? ListView(
                children: const [
                  SizedBox(height: 120),
                  Center(child: Text('История пуста')),
                ],
              )
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _rows.length,
                itemBuilder: (_, i) {
                  final r = _rows[i];
                  final status = r['status'] as String;
                  final color = status == 'taken'
                      ? Colors.green
                      : status == 'missed'
                          ? Colors.red
                          : Colors.orange;
                  final icon = status == 'taken'
                      ? Icons.check_circle
                      : status == 'missed'
                          ? Icons.cancel
                          : Icons.hourglass_bottom;
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 0,
                    color: theme.colorScheme.surfaceContainerHighest,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ListTile(
                      leading: Icon(icon, color: color),
                      title: Text(
                        r['name'] as String,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${r['date']} · ${r['time']} · ${r['dosage']}',
                      ),
                      trailing: Text(
                        status == 'taken'
                            ? 'Принято'
                            : status == 'missed'
                                ? 'Пропущено'
                                : 'Ожидает',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}