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

  IconData _formIcon(String form) {
    switch (form) {
      case 'Капсулы':
        return Icons.medication_outlined;
      case 'Сироп':
        return Icons.local_drink_outlined;
      case 'Капли':
        return Icons.water_drop_outlined;
      case 'Инъекции':
        return Icons.vaccines_outlined;
      case 'Витамины':
        return Icons.bolt_outlined;
      case 'Спрей':
        return Icons.air_outlined;
      default:
        return Icons.medication;
    }
  }

  @override
  Widget build(BuildContext context) {
    final takenCount = _rows.where((r) => r['status'] == 'taken').length;
    final total = _rows.length;
    final progress = total == 0 ? 0.0 : takenCount / total;
    final now = DateTime.now();
    final dateStr = DateFormat('d MMMM, EEEE', 'ru').format(now);
    final theme = Theme.of(context);
    final percent = (progress * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Сегодня')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              dateStr,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              total == 0
                  ? 'Добавьте первое лекарство'
                  : 'Принято $takenCount из $total',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            if (total > 0) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 10,
                  backgroundColor: Colors.grey.shade200,
                  color: progress == 1.0
                      ? Colors.green
                      : theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$percent%',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 24),
            if (_rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Column(
                  children: [
                    Icon(
                      Icons.medication_liquid,
                      size: 90,
                      color: Colors.grey.shade300,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'На сегодня приёмов нет',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Перейдите на вкладку «Лекарства» и нажмите «+»',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey.shade500),
                    ),
                  ],
                ),
              )
            else
              ..._rows.map((r) {
                final status = r['status'] as String;
                final isTaken = status == 'taken';
                final isMissed = status == 'missed';
                final Color color = isTaken
                    ? Colors.green
                    : isMissed
                        ? Colors.red
                        : Colors.orange;
                final IconData icon = isTaken
                    ? Icons.check_circle
                    : isMissed
                        ? Icons.cancel
                        : _formIcon(r['form'] as String);

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  color: theme.colorScheme.surfaceContainerHighest,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: color.withOpacity(0.15),
                          child: Icon(icon, color: color),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                r['name'] as String,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${r['dosage']} · ${r['form']} · ${r['time']}',
                                style: TextStyle(
                                  color: Colors.grey.shade700,
                                  fontSize: 13,
                                ),
                              ),
                              if ((r['note'] as String).isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  r['note'] as String,
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (status == 'pending')
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () =>
                                    _mark(r['id'] as int, 'missed'),
                                tooltip: 'Пропустить',
                              ),
                              IconButton(
                                icon: const Icon(Icons.check,
                                    color: Colors.green),
                                onPressed: () =>
                                    _mark(r['id'] as int, 'taken'),
                                tooltip: 'Принял',
                              ),
                            ],
                          )
                        else
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isTaken ? 'Принято' : 'Пропущено',
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}