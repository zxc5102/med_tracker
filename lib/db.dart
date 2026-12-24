import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'models.dart';

class DB {
  static final DB instance = DB._();
  DB._();
  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'meds.db');
    return openDatabase(path, version: 1, onCreate: (d, v) async {
      await d.execute('''
        CREATE TABLE medications(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          dosage TEXT NOT NULL,
          time TEXT NOT NULL
        )
      ''');
      await d.execute('''
        CREATE TABLE intakes(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          medId INTEGER NOT NULL,
          date TEXT NOT NULL,
          status TEXT NOT NULL
        )
      ''');
    });
  }

  Future<int> addMed(Medication m) async {
    final d = await db;
    return d.insert('medications', m.toMap()..remove('id'));
  }

  Future<List<Medication>> getMeds() async {
    final d = await db;
    final rows = await d.query('medications', orderBy: 'time');
    return rows.map(Medication.fromMap).toList();
  }

  Future<void> deleteMed(int id) async {
    final d = await db;
    await d.delete('medications', where: 'id=?', whereArgs: [id]);
    await d.delete('intakes', where: 'medId=?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getToday(String date) async {
    final d = await db;
    final meds = await getMeds();
    for (final m in meds) {
      final exists = await d.query('intakes',
          where: 'medId=? AND date=?', whereArgs: [m.id, date]);
      if (exists.isEmpty) {
        await d.insert('intakes',
            Intake(medId: m.id!, date: date, status: 'pending').toMap()
              ..remove('id'));
      }
    }
    return d.rawQuery('''
      SELECT i.id, i.status, m.name, m.dosage, m.time
      FROM intakes i JOIN medications m ON m.id = i.medId
      WHERE i.date = ? ORDER BY m.time
    ''', [date]);
  }

  Future<void> mark(int intakeId, String status) async {
    final d = await db;
    await d.update('intakes', {'status': status},
        where: 'id=?', whereArgs: [intakeId]);
  }
}