import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Base de datos local (SQLite). Nada sale del telefono.
class Db {
  Db._(this._db);
  final Database _db;

  static Future<Db> open() async {
    final path = p.join(await getDatabasesPath(), 'kinemai.db');
    final db = await openDatabase(
      path,
      version: 1,
      onCreate: (d, v) async {
        await d.execute('CREATE TABLE kv(k TEXT PRIMARY KEY, v TEXT)');
        await d.execute(
            'CREATE TABLE checkins(day TEXT PRIMARY KEY, energy INTEGER)');
        await d.execute(
            'CREATE TABLE sessions(id INTEGER PRIMARY KEY AUTOINCREMENT, ts INTEGER, kind INTEGER, readiness INTEGER, band INTEGER, rpe INTEGER, feel INTEGER, steps INTEGER)');
        await d.execute(
            'CREATE TABLE jumps(id INTEGER PRIMARY KEY AUTOINCREMENT, ts INTEGER, cm REAL, contact REAL, rsi REAL, source TEXT, valgus REAL, symmetry REAL, drop_pct REAL)');
        await d.execute(
            'CREATE TABLE loads(id INTEGER PRIMARY KEY AUTOINCREMENT, ts INTEGER, exercise TEXT, kg REAL, reps INTEGER, sets INTEGER, feel INTEGER)');
      },
    );
    return Db._(db);
  }

  Future<String?> kv(String k) async {
    final r = await _db.query('kv', where: 'k = ?', whereArgs: [k]);
    return r.isEmpty ? null : r.first['v'] as String?;
  }

  Future<void> setKv(String k, String v) async {
    await _db.insert('kv', {'k': k, 'v': v},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> delKv(String k) async {
    await _db.delete('kv', where: 'k = ?', whereArgs: [k]);
  }

  Future<int?> energy(String day) async {
    final r = await _db.query('checkins', where: 'day = ?', whereArgs: [day]);
    return r.isEmpty ? null : r.first['energy'] as int?;
  }

  Future<void> setEnergy(String day, int e) async {
    await _db.insert('checkins', {'day': day, 'energy': e},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<SessionRow>> sessions() async =>
      (await _db.query('sessions', orderBy: 'ts ASC'))
          .map(SessionRow.fromMap)
          .toList();

  Future<void> addSession(SessionRow s) async {
    await _db.insert('sessions', s.toMap());
  }

  Future<List<JumpRow>> jumps() async =>
      (await _db.query('jumps', orderBy: 'ts ASC'))
          .map(JumpRow.fromMap)
          .toList();

  Future<void> addJump(JumpRow j) async {
    await _db.insert('jumps', j.toMap());
  }

  Future<List<LoadRow>> loads() async =>
      (await _db.query('loads', orderBy: 'ts ASC'))
          .map(LoadRow.fromMap)
          .toList();

  Future<void> addLoad(LoadRow l) async {
    await _db.insert('loads', l.toMap());
  }
}
