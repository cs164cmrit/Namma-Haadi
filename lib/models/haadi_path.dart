import 'package:hive/hive.dart';
import 'dart:convert';

part 'haadi_path.g.dart';

enum PathStatus { dry, muddy, flooded }

enum PathSafety { safe, caution, danger }

@HiveType(typeId: 0)
class LatLngSimple {
  @HiveField(0)
  final double lat;

  @HiveField(1)
  final double lng;

  const LatLngSimple(this.lat, this.lng);

  Map<String, dynamic> toMap() => {'lat': lat, 'lng': lng};
  factory LatLngSimple.fromMap(Map<String, dynamic> m) =>
      LatLngSimple(m['lat'], m['lng']);
}

@HiveType(typeId: 1)
class HaadiPath {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final List<LatLngSimple> points;

  @HiveField(3)
  final int status; // PathStatus.index

  @HiveField(4)
  final int safety; // PathSafety.index

  @HiveField(5)
  final String? safetyNote;

  @HiveField(6)
  final String contributorName;

  @HiveField(7)
  final DateTime updatedAt;

  @HiveField(8)
  final int upvotes;

  HaadiPath({
    required this.id,
    required this.name,
    required this.points,
    required this.status,
    required this.safety,
    this.safetyNote,
    required this.contributorName,
    required this.updatedAt,
    this.upvotes = 0,
  });

  PathStatus get pathStatus => PathStatus.values[status];
  PathSafety get pathSafety => PathSafety.values[safety];

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'points': jsonEncode(points.map((p) => p.toMap()).toList()),
        'status': status,
        'safety': safety,
        'safetyNote': safetyNote,
        'contributorName': contributorName,
        'updatedAt': updatedAt.toIso8601String(),
        'upvotes': upvotes,
      };

  factory HaadiPath.fromMap(Map<String, dynamic> m) => HaadiPath(
        id: m['id'],
        name: m['name'],
        points: (jsonDecode(m['points']) as List)
            .map((e) => LatLngSimple.fromMap(e))
            .toList(),
        status: m['status'],
        safety: m['safety'],
        safetyNote: m['safetyNote'],
        contributorName: m['contributorName'],
        updatedAt: DateTime.parse(m['updatedAt']),
        upvotes: m['upvotes'] ?? 0,
      );

  HaadiPath copyWith({
    PathStatus? status,
    PathSafety? safety,
    String? safetyNote,
    int? upvotes,
  }) =>
      HaadiPath(
        id: id,
        name: name,
        points: points,
        status: status?.index ?? this.status,
        safety: safety?.index ?? this.safety,
        safetyNote: safetyNote ?? this.safetyNote,
        contributorName: contributorName,
        updatedAt: DateTime.now(),
        upvotes: upvotes ?? this.upvotes,
      );
}

@HiveType(typeId: 2)
class Contributor {
  @HiveField(0)
  final String name;

  @HiveField(1)
  final int pathsAdded;

  @HiveField(2)
  final int updatesGiven;

  Contributor({
    required this.name,
    required this.pathsAdded,
    required this.updatesGiven,
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'pathsAdded': pathsAdded,
        'updatesGiven': updatesGiven,
      };
}
