import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/haadi_path.dart';
import '../services/hive_service.dart';
import '../services/location_service.dart';
import 'path_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  List<HaadiPath> _paths = [];
  Set<Polyline> _polylines = {};
  Set<Marker> _markers = {};
  Position? _currentPosition;
  bool _loading = true;
  String? _nearbyAlert;

  static const LatLng _defaultCenter = LatLng(12.9716, 77.5946);

  @override
  void initState() {
    super.initState();
    _loadData();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final pos = await LocationService.instance.getCurrentPosition();
    if (pos != null && mounted) {
      setState(() => _currentPosition = pos);
      _mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)),
      );
      _checkNearbyAlerts(pos);
    }
  }

  void _checkNearbyAlerts(Position pos) {
    for (final path in _paths) {
      if (path.pathSafety == PathSafety.danger &&
          LocationService.instance.isNearPath(pos, path)) {
        setState(() => _nearbyAlert = '⚠️ ${path.name}: ${path.safetyNote}');
        return;
      }
    }
  }

  Future<void> _loadData() async {
    final paths = await HiveService.instance.getAllPaths();
    if (!mounted) return;
    setState(() {
      _paths = paths;
      _polylines = _buildPolylines(paths);
      _markers = _buildMarkers(paths);
      _loading = false;
    });
  }

  Set<Polyline> _buildPolylines(List<HaadiPath> paths) {
    final polylines = <Polyline>{};
    for (final path in paths) {
      if (path.points.length < 2) continue;
      final points = path.points.map((p) => LatLng(p.lat, p.lng)).toList();

      Color color;
      List<PatternItem> patterns;
      int width = 5;

      switch (path.pathStatus) {
        case PathStatus.dry:
          color = const Color(0xFF40916C);
          patterns = [];
          width = 5;
          break;
        case PathStatus.muddy:
          color = const Color(0xFFE9C46A);
          patterns = [PatternItem.dash(20), PatternItem.gap(10)];
          width = 5;
          break;
        case PathStatus.flooded:
          color = const Color(0xFFE63946);
          patterns = [PatternItem.dash(10), PatternItem.gap(8)];
          width = 7;
          break;
      }

      polylines.add(Polyline(
        polylineId: PolylineId(path.id),
        points: points,
        color: color,
        width: width,
        patterns: patterns,
        onTap: () => _showPathDetail(path),
      ));
    }
    return polylines;
  }

  Set<Marker> _buildMarkers(List<HaadiPath> paths) {
    final markers = <Marker>{};
    for (final path in paths) {
      if (path.points.isEmpty) continue;
      final startPoint = path.points.first;

      BitmapDescriptor icon;
      switch (path.pathStatus) {
        case PathStatus.dry:
          icon =
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
          break;
        case PathStatus.muddy:
          icon =
              BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);
          break;
        case PathStatus.flooded:
          icon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
          break;
      }

      markers.add(Marker(
        markerId: MarkerId(path.id),
        position: LatLng(startPoint.lat, startPoint.lng),
        icon: icon,
        infoWindow: InfoWindow(
          title: path.name,
          snippet: _statusLabel(path.pathStatus),
          onTap: () => _showPathDetail(path),
        ),
      ));
    }
    return markers;
  }

  String _statusLabel(PathStatus s) {
    switch (s) {
      case PathStatus.dry:
        return '✅ Dry & Clear';
      case PathStatus.muddy:
        return '🟡 Muddy - Caution';
      case PathStatus.flooded:
        return '🔴 FLOODED - Avoid!';
    }
  }

  void _showPathDetail(HaadiPath path) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PathDetailScreen(path: path)),
    );
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    final initialTarget = _currentPosition != null
        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
        : _defaultCenter;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('🌿', style: TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Namma Haadi',
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Text('${_paths.length} haadis mapped',
                    style:
                        const TextStyle(fontSize: 11, color: Colors.white60)),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _initLocation,
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: initialTarget,
              zoom: 15,
            ),
            onMapCreated: (c) {
              _mapController = c;
              if (_currentPosition != null) {
                c.animateCamera(CameraUpdate.newLatLng(initialTarget));
              }
            },
            polylines: _polylines,
            markers: _markers,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            mapType: MapType.normal,
            zoomControlsEnabled: false,
          ),
          if (_loading)
            const Positioned.fill(
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFF2D6A4F)),
              ),
            ),
          Positioned(
            bottom: 90,
            left: 12,
            child: _buildLegend(),
          ),
          if (_nearbyAlert != null)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: _buildAlert(),
            ),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Path Status',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 6),
          _legendItem(const Color(0xFF40916C), '━━', 'Dry & Safe'),
          _legendItem(const Color(0xFFE9C46A), '╌╌', 'Muddy - Caution'),
          _legendItem(const Color(0xFFE63946), '┅┅', 'Flooded - Avoid'),
        ],
      ),
    );
  }

  Widget _legendItem(Color color, String symbol, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(symbol,
              style: TextStyle(
                  color: color, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildAlert() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE63946),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.white),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _nearbyAlert!,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
          GestureDetector(
            onTap: () => setState(() => _nearbyAlert = null),
            child: const Icon(Icons.close, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }
}
