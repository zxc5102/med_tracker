import 'package:flutter/material.dart';
import '../db.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  Map<String, int> _stats = {'taken': 0, 'missed': 0, 'pending': 0, 'total': 0};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await DB.instance.getStats();
    setState(() => _stats = s);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = _stats['total'] ?? 0;
    final taken = _stats['taken'] ?? 0;
    final missed = _stats['missed'] ?? 0;
    final pending = _stats['pending'] ?? 0;
    final done = taken + missed;
    final percent = done == 0 ? 0 : (taken / done * 100).round();

    return Scaffold(
      appBar: AppBar(title: const Text('Статистика')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Крупная карточка с процентом
            Card(
              elevation: 0,
              color: theme.colorScheme.primaryContainer,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      'Приверженность лечению',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$percent%',
                      style: theme.textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'из $done отмеченных приёмов',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer
                            .withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Карточки со счётчиками
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    context,
                    'Принято',
                    taken.toString(),
                    Colors.green,
                    Icons.check_circle,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    context,
                    'Пропущено',
                    missed.toString(),
                    Colors.red,
                    Icons.cancel,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    context,
                    'Ожидает',
                    pending.toString(),
                    Colors.orange,
                    Icons.hourglass_bottom,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    context,
                    'Всего',
                    total.toString(),
                    theme.colorScheme.primary,
                    Icons.list_alt,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Прогресс-бар по принятым
            if (done > 0)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Распределение',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LinearProgressIndicator(
                      value: taken / done,
                      minHeight: 14,
                      backgroundColor: Colors.red.shade200,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Принято: $taken',
                          style: const TextStyle(color: Colors.green)),
                      Text('Пропущено: $missed',
                          style: const TextStyle(color: Colors.red)),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(BuildContext context, String label, String value,
      Color color, IconData icon) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 2),
            Text(label,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}