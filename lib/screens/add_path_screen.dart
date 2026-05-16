import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/haadi_path.dart';
import '../services/hive_service.dart';
import '../services/location_service.dart';

class AddPathScreen extends StatefulWidget {
  const AddPathScreen({super.key});

  @override
  State<AddPathScreen> createState() => _AddPathScreenState();
}

class _AddPathScreenState extends State<AddPathScreen> {
  GoogleMapController? _mapController;
  List<LatLng> _tracedPoints = [];
  List<LatLng> _manualPoints = [];
  Position? _currentPosition;
  bool _isTracing = false;
  bool _isSaving = false;
  final _nameController = TextEditingController();
  PathStatus _selectedStatus = PathStatus.dry;
  PathSafety _selectedSafety = PathSafety.safe;
  final _noteController = TextEditingController();

  static const LatLng _defaultCenter = LatLng(12.9716, 77.5946);

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    final pos = await LocationService.instance.getCurrentPosition();
    if (pos != null && mounted) {
      setState(() => _currentPosition = pos);
      _mapController?.animateCamera(
        CameraUpdate.newLatLng(LatLng(pos.latitude, pos.longitude)),
      );
    }
  }

  void _toggleTracing() {
    setState(() {
      _isTracing = !_isTracing;
      if (_isTracing) {
        _tracedPoints.clear();
        _startGPSTrace();
      }
    });
  }

  Stream<Position>? _positionStream;

  void _startGPSTrace() {
    _positionStream = LocationService.instance.positionStream();
    _positionStream!.listen((pos) {
      if (_isTracing && mounted) {
        final newPoint = LatLng(pos.latitude, pos.longitude);
        setState(() => _tracedPoints.add(newPoint));
        _mapController?.animateCamera(CameraUpdate.newLatLng(newPoint));
      }
    });
  }

  void _addManualPoint(LatLng point) {
    if (!_isTracing) {
      setState(() => _manualPoints.add(point));
    }
  }

  List<LatLng> get _allPoints => [..._tracedPoints, ..._manualPoints];

  void _undoLastPoint() {
    if (_manualPoints.isNotEmpty) {
      setState(() => _manualPoints.removeLast());
    } else if (_tracedPoints.isNotEmpty) {
      setState(() => _tracedPoints.removeLast());
    }
  }

  Future<void> _savePath() async {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a name for this haadi')),
      );
      return;
    }
    if (_allPoints.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mark at least 2 points on the map!')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final path = HaadiPath(
      id: HiveService.instance.generateId(),
      name: _nameController.text.trim(),
      points:
          _allPoints.map((p) => LatLngSimple(p.latitude, p.longitude)).toList(),
      status: _selectedStatus.index,
      safety: _selectedSafety.index,
      safetyNote: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      contributorName: 'You',
      updatedAt: DateTime.now(),
    );

    await HiveService.instance.insertPath(path);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🎉 Haadi mapped! You are now a village cartographer!'),
          backgroundColor: Color(0xFF2D6A4F),
          duration: Duration(seconds: 3),
        ),
      );
      Navigator.pop(context, true);
    }
  }

  Color get _statusColor {
    switch (_selectedStatus) {
      case PathStatus.dry:
        return const Color(0xFF40916C);
      case PathStatus.muddy:
        return const Color(0xFFE9C46A);
      case PathStatus.flooded:
        return const Color(0xFFE63946);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Draw New Haadi'),
        actions: [
          if (_allPoints.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.undo),
              onPressed: _undoLastPoint,
              tooltip: 'Undo last point',
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color:
                _isTracing ? const Color(0xFFE63946) : const Color(0xFF2D6A4F),
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isTracing)
                  const Icon(Icons.fiber_manual_record,
                      color: Colors.white, size: 14),
                const SizedBox(width: 6),
                Text(
                  _isTracing
                      ? 'RECORDING GPS PATH... Walk the route!'
                      : _allPoints.isEmpty
                          ? 'Tap map to add points OR use GPS trace'
                          : '${_allPoints.length} points marked',
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 280,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _currentPosition != null
                    ? LatLng(
                        _currentPosition!.latitude, _currentPosition!.longitude)
                    : _defaultCenter,
                zoom: 16,
              ),
              onMapCreated: (c) => _mapController = c,
              onTap: _addManualPoint,
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              zoomControlsEnabled: false,
              polylines: _allPoints.length >= 2
                  ? {
                      Polyline(
                        polylineId: const PolylineId('new_path'),
                        points: _allPoints,
                        color: _statusColor,
                        width: 5,
                      ),
                    }
                  : {},
              markers: {
                for (int i = 0; i < _allPoints.length; i++)
                  Marker(
                    markerId: MarkerId('point_$i'),
                    position: _allPoints[i],
                    icon: BitmapDescriptor.defaultMarkerWithHue(
                      i == 0
                          ? BitmapDescriptor.hueGreen
                          : i == _allPoints.length - 1
                              ? BitmapDescriptor.hueRed
                              : BitmapDescriptor.hueAzure,
                    ),
                  ),
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleTracing,
                    icon: Icon(_isTracing ? Icons.stop : Icons.gps_fixed),
                    label:
                        Text(_isTracing ? 'Stop GPS Trace' : 'Start GPS Trace'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isTracing
                          ? const Color(0xFFE63946)
                          : const Color(0xFF2D6A4F),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: InputDecoration(
                      labelText: 'Haadi Name *',
                      hintText: 'e.g. "Market Shortcut via Fields"',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      prefixIcon: const Icon(Icons.route),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text('Current Condition:',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _statusChip('✅ Dry', PathStatus.dry, PathSafety.safe),
                      const SizedBox(width: 8),
                      _statusChip(
                          '🟡 Muddy', PathStatus.muddy, PathSafety.caution),
                      const SizedBox(width: 8),
                      _statusChip(
                          '🔴 Flooded', PathStatus.flooded, PathSafety.danger),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _noteController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: 'Safety Note (optional)',
                      hintText: 'e.g. "Don\'t use after 6 PM"',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10)),
                      prefixIcon: const Icon(Icons.warning_amber_outlined),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _savePath,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : const Icon(Icons.save),
                      label: Text(_isSaving ? 'Saving...' : 'Save Haadi'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        textStyle: const TextStyle(fontSize: 16),
                        backgroundColor: const Color(0xFFD4A017),
                        foregroundColor: const Color(0xFF1B4332),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, PathStatus status, PathSafety safety) {
    final selected = _selectedStatus == status;
    Color color;
    switch (status) {
      case PathStatus.dry:
        color = const Color(0xFF40916C);
        break;
      case PathStatus.muddy:
        color = const Color(0xFFE9C46A);
        break;
      case PathStatus.flooded:
        color = const Color(0xFFE63946);
        break;
    }

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedStatus = status;
          _selectedSafety = safety;
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color : color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color, width: 2),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : color,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}
