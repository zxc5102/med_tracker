import 'package:flutter/material.dart';
import '../db.dart';
import '../models.dart';
import 'add_med_screen.dart';

class MedsScreen extends StatefulWidget {
  const MedsScreen({super.key});
  @override
  State<MedsScreen> createState() => _MedsScreenState();
}

class _MedsScreenState extends State<MedsScreen> {
  List<Medication> _meds = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final meds = await DB.instance.getMeds();
    setState(() => _meds = meds);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Мои лекарства')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => const AddMedScreen()));
          _load();
        },
        child: const Icon(Icons.add),
      ),
      body: _meds.isEmpty
          ? const Center(child: Text('Добавьте лекарство'))
          : ListView.builder(
              itemCount: _meds.length,
              itemBuilder: (_, i) {
                final m = _meds[i];
                return ListTile(
                  title: Text(m.name),
                  subtitle: Text('${m.dosage} · ${m.time}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      await DB.instance.deleteMed(m.id!);
                      _load();
                    },
                  ),
                );
              },
            ),
    );
  }
}