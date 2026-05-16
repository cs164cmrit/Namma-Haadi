import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../models/haadi_path.dart';

class DatabaseService {
  static DatabaseService? _instance;
  static Database? _db;
  final _uuid = const Uuid();

  DatabaseService._();
  static DatabaseService get instance => _instance ??= DatabaseService._();

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'namma_haadi.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE paths (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            points TEXT NOT NULL,
            status INTEGER NOT NULL DEFAULT 0,
            safety INTEGER NOT NULL DEFAULT 0,
            safetyNote TEXT,
            contributorName TEXT NOT NULL,
            updatedAt TEXT NOT NULL,
            upvotes INTEGER NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE contributors (
            name TEXT PRIMARY KEY,
            pathsAdded INTEGER NOT NULL DEFAULT 0,
            updatesGiven INTEGER NOT NULL DEFAULT 0
          )
        ''');
        // Seed demo data
        await _seedDemoData(db);
      },
    );
  }

  Future<void> _seedDemoData(Database db) async {
    final now = DateTime.now();
    final paths = [
      {
        'id': _uuid.v4(),
        'name': 'Market Shortcut via Fields',
        'points':
            '[{"lat":12.9716,"lng":77.5946},{"lat":12.9720,"lng":77.5950},{"lat":12.9725,"lng":77.5958},{"lat":12.9730,"lng":77.5965}]',
        'status': 1,
        'safety': 1,
        'safetyNote': 'Muddy near the well area. Tread carefully.',
        'contributorName': 'Raju Anna',
        'updatedAt': now.subtract(const Duration(hours: 2)).toIso8601String(),
        'upvotes': 12,
      },
      {
        'id': _uuid.v4(),
        'name': 'Forest Path to School',
        'points':
            '[{"lat":12.9710,"lng":77.5940},{"lat":12.9705,"lng":77.5945},{"lat":12.9700,"lng":77.5952},{"lat":12.9695,"lng":77.5960}]',
        'status': 2,
        'safety': 2,
        'safetyNote': 'FLOODED! Do not use after 6 PM. Snake sightings reported.',
        'contributorName': 'Lakshmi Amma',
        'updatedAt': now.subtract(const Duration(hours: 1)).toIso8601String(),
        'upvotes': 24,
      },
      {
        'id': _uuid.v4(),
        'name': 'Temple Hill Bypass',
        'points':
            '[{"lat":12.9735,"lng":77.5930},{"lat":12.9740,"lng":77.5935},{"lat":12.9745,"lng":77.5942}]',
        'status': 0,
        'safety': 0,
        'safetyNote': null,
        'contributorName': 'Venkat Sir',
        'updatedAt': now.subtract(const Duration(minutes: 30)).toIso8601String(),
        'upvotes': 8,
      },
      {
        'id': _uuid.v4(),
        'name': 'Irrigation Canal Shortcut',
        'points':
            '[{"lat":12.9690,"lng":77.5970},{"lat":12.9685,"lng":77.5978},{"lat":12.9680,"lng":77.5985},{"lat":12.9675,"lng":77.5990}]',
        'status': 1,
        'safety': 1,
        'safetyNote': 'Path is muddy but passable on foot.',
        'contributorName': 'Manjula Devi',
        'updatedAt': now.subtract(const Duration(hours: 3)).toIso8601String(),
        'upvotes': 15,
      },
    ];

    for (final p in paths) {
      await db.insert('paths', p);
    }

    // Seed contributors
    final contributors = [
      {'name': 'Lakshmi Amma', 'pathsAdded': 3, 'updatesGiven': 18},
      {'name': 'Raju Anna', 'pathsAdded': 5, 'updatesGiven': 12},
      {'name': 'Manjula Devi', 'pathsAdded': 2, 'updatesGiven': 9},
      {'name': 'Venkat Sir', 'pathsAdded': 4, 'updatesGiven': 7},
      {'name': 'Srinivas', 'pathsAdded': 1, 'updatesGiven': 5},
    ];
    for (final c in contributors) {
      await db.insert('contributors', c);
    }
  }

  Future<List<HaadiPath>> getAllPaths() async {
    final database = await db;
    final maps = await database.query('paths', orderBy: 'updatedAt DESC');
    return maps.map((m) => HaadiPath.fromMap(m)).toList();
  }

  Future<String> insertPath(HaadiPath path) async {
    final database = await db;
    await database.insert('paths', path.toMap());
    await _incrementContributor(path.contributorName, pathsAdded: true);
    return path.id;
  }

  Future<void> updatePathStatus(String id, PathStatus status, PathSafety safety,
      String? note) async {
    final database = await db;
    await database.update(
      'paths',
      {
        'status': status.index,
        'safety': safety.index,
        'safetyNote': note,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> upvotePath(String id) async {
    final database = await db;
    await database.rawUpdate(
        'UPDATE paths SET upvotes = upvotes + 1 WHERE id = ?', [id]);
  }

  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final database = await db;
    return database.query('contributors',
        orderBy: 'updatesGiven + pathsAdded DESC', limit: 10);
  }

  Future<void> _incrementContributor(String name,
      {bool pathsAdded = false}) async {
    final database = await db;
    final existing = await database
        .query('contributors', where: 'name = ?', whereArgs: [name]);
    if (existing.isEmpty) {
      await database.insert('contributors', {
        'name': name,
        'pathsAdded': pathsAdded ? 1 : 0,
        'updatesGiven': pathsAdded ? 0 : 1,
      });
    } else {
      if (pathsAdded) {
        await database.rawUpdate(
            'UPDATE contributors SET pathsAdded = pathsAdded + 1 WHERE name = ?',
            [name]);
      } else {
        await database.rawUpdate(
            'UPDATE contributors SET updatesGiven = updatesGiven + 1 WHERE name = ?',
            [name]);
      }
    }
  }

  String generateId() => _uuid.v4();
}
