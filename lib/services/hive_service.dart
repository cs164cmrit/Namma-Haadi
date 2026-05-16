import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/haadi_path.dart';

class HiveService {
  static const String pathsBoxName = 'paths';
  static const String contributorsBoxName = 'contributors';
  static HiveService? _instance;
  final _uuid = const Uuid();

  HiveService._();
  static HiveService get instance => _instance ??= HiveService._();

  late Box<HaadiPath> _pathsBox;
  late Box<Contributor> _contributorsBox;

  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(LatLngSimpleAdapter());
    Hive.registerAdapter(HaadiPathAdapter());
    Hive.registerAdapter(ContributorAdapter());

    _pathsBox = await Hive.openBox<HaadiPath>(pathsBoxName);
    _contributorsBox = await Hive.openBox<Contributor>(contributorsBoxName);

    // Seed demo data if empty
    if (_pathsBox.isEmpty) {
      await _seedDemoData();
    }
  }

  Future<void> _seedDemoData() async {
    final now = DateTime.now();
    final paths = [
      HaadiPath(
        id: _uuid.v4(),
        name: 'Market Shortcut via Fields',
        points: const [
          LatLngSimple(12.9716, 77.5946),
          LatLngSimple(12.9720, 77.5950),
          LatLngSimple(12.9725, 77.5958),
          LatLngSimple(12.9730, 77.5965),
        ],
        status: PathStatus.dry.index,
        safety: PathSafety.safe.index,
        safetyNote: 'Muddy near the well area. Tread carefully.',
        contributorName: 'Raju Anna',
        updatedAt: now.subtract(const Duration(hours: 2)),
        upvotes: 12,
      ),
      HaadiPath(
        id: _uuid.v4(),
        name: 'Forest Path to School',
        points: const [
          LatLngSimple(12.9710, 77.5940),
          LatLngSimple(12.9705, 77.5945),
          LatLngSimple(12.9700, 77.5952),
          LatLngSimple(12.9695, 77.5960),
        ],
        status: PathStatus.flooded.index,
        safety: PathSafety.danger.index,
        safetyNote: 'FLOODED! Do not use after 6 PM. Snake sightings reported.',
        contributorName: 'Lakshmi Amma',
        updatedAt: now.subtract(const Duration(hours: 1)),
        upvotes: 24,
      ),
      HaadiPath(
        id: _uuid.v4(),
        name: 'Temple Hill Bypass',
        points: const [
          LatLngSimple(12.9735, 77.5930),
          LatLngSimple(12.9740, 77.5935),
          LatLngSimple(12.9745, 77.5942),
        ],
        status: PathStatus.dry.index,
        safety: PathSafety.safe.index,
        safetyNote: null,
        contributorName: 'Venkat Sir',
        updatedAt: now.subtract(const Duration(minutes: 30)),
        upvotes: 8,
      ),
      HaadiPath(
        id: _uuid.v4(),
        name: 'Irrigation Canal Shortcut',
        points: const [
          LatLngSimple(12.9690, 77.5970),
          LatLngSimple(12.9685, 77.5978),
          LatLngSimple(12.9680, 77.5985),
          LatLngSimple(12.9675, 77.5990),
        ],
        status: PathStatus.muddy.index,
        safety: PathSafety.caution.index,
        safetyNote: 'Path is muddy but passable on foot.',
        contributorName: 'Manjula Devi',
        updatedAt: now.subtract(const Duration(hours: 3)),
        upvotes: 15,
      ),
    ];

    for (final p in paths) {
      await _pathsBox.put(p.id, p);
    }

    final contributors = [
      Contributor(name: 'Lakshmi Amma', pathsAdded: 3, updatesGiven: 18),
      Contributor(name: 'Raju Anna', pathsAdded: 5, updatesGiven: 12),
      Contributor(name: 'Manjula Devi', pathsAdded: 2, updatesGiven: 9),
      Contributor(name: 'Venkat Sir', pathsAdded: 4, updatesGiven: 7),
      Contributor(name: 'Srinivas', pathsAdded: 1, updatesGiven: 5),
    ];

    for (final c in contributors) {
      await _contributorsBox.put(c.name, c);
    }
  }

  // Paths operations
  Future<List<HaadiPath>> getAllPaths() async {
    final paths = _pathsBox.values.toList();
    paths.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return paths;
  }

  Future<void> insertPath(HaadiPath path) async {
    await _pathsBox.put(path.id, path);
    await _incrementContributor(path.contributorName, pathsAdded: true);
  }

  Future<void> updatePathStatus(
    String id,
    PathStatus status,
    PathSafety safety,
    String? note,
  ) async {
    final path = _pathsBox.get(id);
    if (path != null) {
      final updated = HaadiPath(
        id: path.id,
        name: path.name,
        points: path.points,
        status: status.index,
        safety: safety.index,
        safetyNote: note,
        contributorName: path.contributorName,
        updatedAt: DateTime.now(),
        upvotes: path.upvotes,
      );
      await _pathsBox.put(id, updated);
      await _incrementContributor(path.contributorName, pathsAdded: false);
    }
  }

  Future<void> upvotePath(String id) async {
    final path = _pathsBox.get(id);
    if (path != null) {
      final updated = HaadiPath(
        id: path.id,
        name: path.name,
        points: path.points,
        status: path.status,
        safety: path.safety,
        safetyNote: path.safetyNote,
        contributorName: path.contributorName,
        updatedAt: path.updatedAt,
        upvotes: path.upvotes + 1,
      );
      await _pathsBox.put(id, updated);
    }
  }

  // Contributors operations
  Future<List<Contributor>> getLeaderboard() async {
    final contributors = _contributorsBox.values.toList();
    contributors.sort((a, b) => (b.pathsAdded + b.updatesGiven)
        .compareTo(a.pathsAdded + a.updatesGiven));
    return contributors;
  }

  Future<void> _incrementContributor(String name,
      {bool pathsAdded = false}) async {
    final existing = _contributorsBox.get(name);
    if (existing == null) {
      final contributor = Contributor(
        name: name,
        pathsAdded: pathsAdded ? 1 : 0,
        updatesGiven: pathsAdded ? 0 : 1,
      );
      await _contributorsBox.put(name, contributor);
    } else {
      final updated = Contributor(
        name: existing.name,
        pathsAdded: existing.pathsAdded + (pathsAdded ? 1 : 0),
        updatesGiven: existing.updatesGiven + (pathsAdded ? 0 : 1),
      );
      await _contributorsBox.put(name, updated);
    }
  }

  String generateId() => _uuid.v4();

  Future<void> clear() async {
    await _pathsBox.clear();
    await _contributorsBox.clear();
  }
}
