import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/trip.dart';
import '../models/vehicle.dart';

class FuelDatabase {
  FuelDatabase._();
  static final FuelDatabase instance = FuelDatabase._();
  Database? _db;

  Future<Database> get db async => _db ??= await openDatabase(
    p.join(await getDatabasesPath(), 'fueltrack.db'), version: 2,
    onCreate: (db, _) async {
      await db.execute('CREATE TABLE vehicles(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, registration TEXT NOT NULL DEFAULT \'\', type TEXT NOT NULL, fuel TEXT NOT NULL)');
      await db.execute('CREATE TABLE trips(id INTEGER PRIMARY KEY AUTOINCREMENT, vehicle_id INTEGER, fuel TEXT NOT NULL, price REAL NOT NULL, expense REAL NOT NULL, distance REAL NOT NULL, start_odometer REAL, end_odometer REAL, created_at TEXT NOT NULL, note TEXT NOT NULL DEFAULT \'\')');
      await db.execute('CREATE INDEX trips_created_at ON trips(created_at)');
      await db.execute('CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
    }, onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await db.execute('ALTER TABLE trips ADD COLUMN start_odometer REAL');
        await db.execute('ALTER TABLE trips ADD COLUMN end_odometer REAL');
      }
    }, onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'));

  Future<List<Vehicle>> vehicles() async => (await (await db).query('vehicles', orderBy: 'name')).map(Vehicle.fromMap).toList();
  Future<int> saveVehicle(Vehicle v) async {
    final d = await db;
    return v.id == null ? d.insert('vehicles', v.toMap()) : d.update('vehicles', v.toMap(), where: 'id=?', whereArgs: [v.id]);
  }
  Future<void> deleteVehicle(int id) async { final d = await db; await d.transaction((txn) async { await txn.update('trips', {'vehicle_id': null}, where: 'vehicle_id=?', whereArgs: [id]); await txn.delete('vehicles', where: 'id=?', whereArgs: [id]); }); }
  Future<List<Trip>> trips({int? vehicleId, String? fuel, String? query, bool oldestFirst = false}) async {
    final clauses = <String>[]; final args = <Object?>[];
    if (vehicleId != null) { clauses.add('vehicle_id=?'); args.add(vehicleId); }
    if (fuel != null) { clauses.add('fuel=?'); args.add(fuel); }
    if (query != null && query.isNotEmpty) { clauses.add('note LIKE ?'); args.add('%$query%'); }
    return (await (await db).query('trips', where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args, orderBy: 'created_at ${oldestFirst ? 'ASC' : 'DESC'}')).map(Trip.fromMap).toList();
  }
  Future<int> saveTrip(Trip t) async {
    final d = await db;
    return t.id == null ? d.insert('trips', t.toMap()) : d.update('trips', t.toMap(), where: 'id=?', whereArgs: [t.id]);
  }
  Future<void> deleteTrip(int id) async => (await db).delete('trips', where: 'id=?', whereArgs: [id]);
  Future<String> backup() async {
    final d = await db;
    return jsonEncode({'vehicles': await d.query('vehicles'), 'trips': await d.query('trips'), 'settings': await d.query('settings')});
  }
  Future<void> restore(String json) async {
    final data = jsonDecode(json) as Map<String, dynamic>; final d = await db;
    await d.transaction((txn) async {
      await txn.delete('trips'); await txn.delete('vehicles'); await txn.delete('settings');
      for (final table in ['vehicles', 'trips', 'settings']) {
        for (final row in (data[table] as List? ?? [])) {
          await txn.insert(table, Map<String, Object?>.from(row as Map));
        }
      }
    });
  }
  Future<String?> setting(String key) async { final rows = await (await db).query('settings', where: 'key=?', whereArgs: [key], limit: 1); return rows.isEmpty ? null : rows.first['value'] as String?; }
  Future<void> setSetting(String key, String value) async => (await db).insert('settings', {'key': key, 'value': value}, conflictAlgorithm: ConflictAlgorithm.replace);
  Future<void> clear() async => (await db).transaction((txn) async { await txn.delete('trips'); await txn.delete('vehicles'); await txn.delete('settings'); });
  Future<void> shareText(String text, String filename) async => Share.share(text, subject: filename);
}

