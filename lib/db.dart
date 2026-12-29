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
    return openDatabase(
      path,
      version: 3,
      onCreate: (d, v) async {
        await d.execute('''
          CREATE TABLE medications(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            dosage TEXT NOT NULL,
            form TEXT NOT NULL,
            time TEXT NOT NULL,
            note TEXT NOT NULL DEFAULT '',
            startDate TEXT,
            endDate TEXT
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
      },
      onUpgrade: (d, oldV, newV) async {
        if (oldV < 2) {
          await d.execute(
              "ALTER TABLE medications ADD COLUMN form TEXT NOT NULL DEFAULT 'Таблетки'");
          await d.execute(
              "ALTER TABLE medications ADD COLUMN note TEXT NOT NULL DEFAULT ''");
        }
        if (oldV < 3) {
          await d.execute('ALTER TABLE medications ADD COLUMN startDate TEXT');
          await d.execute('ALTER TABLE medications ADD COLUMN endDate TEXT');
        }
      },
    );
  }

  Future<int> addMed(Medication m) async {
    final d = await db;
    return d.insert('medications', m.toMap()..remove('id'));
  }

  Future<int> updateMed(Medication m) async {
    final d = await db;
    return d.update('medications', m.toMap(),
        where: 'id=?', whereArgs: [m.id]);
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
        await d.insert(
            'intakes',
            Intake(medId: m.id!, date: date, status: 'pending').toMap()
              ..remove('id'));
      }
    }

    final now = DateTime.now();
    final rows = await d.rawQuery('''
      SELECT i.id, i.status, m.name, m.dosage, m.form, m.time, m.note
      FROM intakes i JOIN medications m ON m.id = i.medId
      WHERE i.date = ? ORDER BY m.time
    ''', [date]);

    for (final r in rows) {
      if (r['status'] == 'pending') {
        final timeStr = r['time'] as String;
        final parts = timeStr.split(':');
        final intakeTime = DateTime(
          now.year,
          now.month,
          now.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
        if (now.difference(intakeTime).inMinutes > 30) {
          await d.update('intakes', {'status': 'missed'},
              where: 'id=?', whereArgs: [r['id']]);
          r['status'] = 'missed';
        }
      }
    }
    return rows;
  }

  Future<void> mark(int intakeId, String status) async {
    final d = await db;
    await d.update('intakes', {'status': status},
        where: 'id=?', whereArgs: [intakeId]);
  }

  Future<Map<String, int>> getStats() async {
    final d = await db;
    final rows = await d.rawQuery('''
      SELECT status, COUNT(*) as cnt FROM intakes GROUP BY status
    ''');
    int taken = 0, missed = 0, pending = 0;
    for (final r in rows) {
      final s = r['status'] as String;
      final c = r['cnt'] as int;
      if (s == 'taken') taken += c;
      if (s == 'missed') missed += c;
      if (s == 'pending') pending += c;
    }
    return {
      'taken': taken,
      'missed': missed,
      'pending': pending,
      'total': taken + missed + pending,
    };
  }

  Future<List<Map<String, dynamic>>> getHistory() async {
    final d = await db;
    return d.rawQuery('''
      SELECT i.id, i.status, i.date, m.name, m.dosage, m.form, m.time
      FROM intakes i JOIN medications m ON m.id = i.medId
      ORDER BY i.date DESC, m.time DESC
      LIMIT 100
    ''');
  }
}