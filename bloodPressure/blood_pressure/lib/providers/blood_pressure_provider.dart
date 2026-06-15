import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/blood_pressure_entry.dart';

class BloodPressureProvider extends ChangeNotifier {
  Database? _db;
  List<BloodPressureEntry> _entries = [];
  bool _isLoaded = false;

  List<BloodPressureEntry> get entries => _entries;
  bool get isLoaded => _isLoaded;

  List<BloodPressureEntry> get entriesSorted =>
      [..._entries]..sort((a, b) => b.measuredAt.compareTo(a.measuredAt));

  BloodPressureEntry? get latestEntry =>
      _entries.isEmpty ? null : entriesSorted.first;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    _db = await openDatabase(
      join(dbPath, 'blood_pressure.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE entries (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            systolic INTEGER NOT NULL,
            diastolic INTEGER NOT NULL,
            pulse INTEGER NOT NULL,
            measured_at TEXT NOT NULL,
            note TEXT
          )
        ''');
      },
    );
    await _loadEntries();
  }

  Future<void> _loadEntries() async {
    final maps = await _db!.query('entries', orderBy: 'measured_at DESC');
    _entries = maps.map(BloodPressureEntry.fromMap).toList();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addEntry(BloodPressureEntry entry) async {
    final id = await _db!.insert('entries', entry.toMap());
    _entries.insert(0, entry.copyWith(id: id));
    _entries.sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    notifyListeners();
  }

  Future<void> deleteEntry(int id) async {
    await _db!.delete('entries', where: 'id = ?', whereArgs: [id]);
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  Future<void> updateEntry(BloodPressureEntry entry) async {
    await _db!.update(
      'entries',
      entry.toMap(),
      where: 'id = ?',
      whereArgs: [entry.id],
    );
    final idx = _entries.indexWhere((e) => e.id == entry.id);
    if (idx != -1) _entries[idx] = entry;
    _entries.sort((a, b) => b.measuredAt.compareTo(a.measuredAt));
    notifyListeners();
  }

  List<BloodPressureEntry> entriesForPeriod(DateTime from, DateTime to) {
    return _entries
        .where((e) =>
            e.measuredAt.isAfter(from.subtract(const Duration(seconds: 1))) &&
            e.measuredAt.isBefore(to.add(const Duration(seconds: 1))))
        .toList()
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
  }

  Map<String, double> averageForPeriod(DateTime from, DateTime to) {
    final list = entriesForPeriod(from, to);
    if (list.isEmpty) return {'systolic': 0, 'diastolic': 0, 'pulse': 0};
    return {
      'systolic': list.map((e) => e.systolic).reduce((a, b) => a + b) / list.length,
      'diastolic': list.map((e) => e.diastolic).reduce((a, b) => a + b) / list.length,
      'pulse': list.map((e) => e.pulse).reduce((a, b) => a + b) / list.length,
    };
  }

  List<BloodPressureEntry> get last30Days {
    final from = DateTime.now().subtract(const Duration(days: 30));
    return entriesForPeriod(from, DateTime.now());
  }

  List<BloodPressureEntry> get last7Days {
    final from = DateTime.now().subtract(const Duration(days: 7));
    return entriesForPeriod(from, DateTime.now());
  }

  Future<void> clearAll() async {
    await _db!.delete('entries');
    _entries = [];
    notifyListeners();
  }
}
