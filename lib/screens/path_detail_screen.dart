import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/haadi_path.dart';
import '../services/hive_service.dart';

class PathDetailScreen extends StatefulWidget {
  final HaadiPath path;
  const PathDetailScreen({super.key, required this.path});

  @override
  State<PathDetailScreen> createState() => _PathDetailScreenState();
}

class _PathDetailScreenState extends State<PathDetailScreen> {
  late HaadiPath _path;
  bool _updating = false;

  @override
  void initState() {
    super.initState();
    _path = widget.path;
  }

  Future<void> _updateStatus(
      PathStatus status, PathSafety safety, String? note) async {
    setState(() => _updating = true);
    await HiveService.instance.updatePathStatus(
      _path.id,
      status,
      safety,
      note,
    );
    final paths = await HiveService.instance.getAllPaths();
    final updated =
        paths.firstWhere((p) => p.id == _path.id, orElse: () => _path);
    if (mounted) {
      setState(() {
        _path = updated;
        _updating = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Path status updated! Community thanks you.'),
          backgroundColor: Color(0xFF2D6A4F),
        ),
      );
    }
  }

  Future<void> _upvote() async {
    await HiveService.instance.upvotePath(_path.id);
    setState(() => _path = HaadiPath(
          id: _path.id,
          name: _path.name,
          points: _path.points,
          status: _path.status,
          safety: _path.safety,
          safetyNote: _path.safetyNote,
          contributorName: _path.contributorName,
          updatedAt: _path.updatedAt,
          upvotes: _path.upvotes + 1,
        ));
  }

  void _showUpdateDialog() {
    PathStatus selectedStatus = _path.pathStatus;
    PathSafety selectedSafety = _path.pathSafety;
    final noteController = TextEditingController(text: _path.safetyNote ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Update Path Status',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text('Current Condition:',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _statusBtn(
                      'Dry',
                      PathStatus.dry,
                      PathSafety.safe,
                      const Color(0xFF40916C),
                      selectedStatus == PathStatus.dry,
                      (s, sf) => setModalState(() {
                        selectedStatus = s;
                        selectedSafety = sf;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _statusBtn(
                      'Muddy',
                      PathStatus.muddy,
                      PathSafety.caution,
                      const Color(0xFFE9C46A),
                      selectedStatus == PathStatus.muddy,
                      (s, sf) => setModalState(() {
                        selectedStatus = s;
                        selectedSafety = sf;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _statusBtn(
                      'Flooded',
                      PathStatus.flooded,
                      PathSafety.danger,
                      const Color(0xFFE63946),
                      selectedStatus == PathStatus.flooded,
                      (s, sf) => setModalState(() {
                        selectedStatus = s;
                        selectedSafety = sf;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Safety Note (optional):',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: noteController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: 'e.g. "Snake spotted near the big tree"',
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10)),
                    focusedBorder: const OutlineInputBorder(
                      borderSide:
                          BorderSide(color: Color(0xFF2D6A4F), width: 2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _updateStatus(
                          selectedStatus,
                          selectedSafety,
                          noteController.text.trim().isEmpty
                              ? null
                              : noteController.text.trim());
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFF2D6A4F),
                    ),
                    child: const Text('Update Status',
                        style: TextStyle(fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusBtn(
    String label,
    PathStatus status,
    PathSafety safety,
    Color color,
    bool selected,
    Function(PathStatus, PathSafety) onTap,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(status, safety),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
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
            ),
          ),
        ),
      ),
    );
  }

  Color get _statusColor {
    switch (_path.pathStatus) {
      case PathStatus.dry:
        return const Color(0xFF40916C);
      case PathStatus.muddy:
        return const Color(0xFFE9C46A);
      case PathStatus.flooded:
        return const Color(0xFFE63946);
    }
  }

  String get _statusLabel {
    switch (_path.pathStatus) {
      case PathStatus.dry:
        return '✅ Dry & Clear';
      case PathStatus.muddy:
        return '🟡 Muddy - Caution';
      case PathStatus.flooded:
        return '🔴 FLOODED - Avoid!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final points = _path.points.map((p) => LatLng(p.lat, p.lng)).toList();
    final midIndex = points.length ~/ 2;
    final center =
        points.isNotEmpty ? points[midIndex] : const LatLng(12.9716, 77.5946);

    return Scaffold(
      appBar: AppBar(
        title: Text(_path.name, style: const TextStyle(fontSize: 15)),
        actions: [
          IconButton(
            icon: const Icon(Icons.thumb_up_outlined),
            onPressed: _upvote,
            tooltip: 'Helpful!',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: _statusColor,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              _statusLabel,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16),
            ),
          ),
          SizedBox(
            height: 200,
            child: GoogleMap(
              initialCameraPosition: CameraPosition(target: center, zoom: 15),
              polylines: {
                if (points.length >= 2)
                  Polyline(
                    polylineId: const PolylineId('detail'),
                    points: points,
                    color: _statusColor,
                    width: 6,
                    patterns: _path.pathStatus == PathStatus.flooded
                        ? [PatternItem.dash(10), PatternItem.gap(8)]
                        : _path.pathStatus == PathStatus.muddy
                            ? [PatternItem.dash(20), PatternItem.gap(10)]
                            : [],
                  ),
              },
              markers: {
                if (points.isNotEmpty)
                  Marker(
                    markerId: const MarkerId('start'),
                    position: points.first,
                    infoWindow: const InfoWindow(title: 'Start'),
                  ),
                if (points.length > 1)
                  Marker(
                    markerId: const MarkerId('end'),
                    position: points.last,
                    infoWindow: const InfoWindow(title: 'End'),
                  ),
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_path.safetyNote != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: _statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: _statusColor),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('⚠️ ', style: TextStyle(fontSize: 18)),
                          Expanded(
                            child: Text(
                              _path.safetyNote!,
                              style: TextStyle(
                                  color: Colors.grey[800], fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _infoRow(Icons.person_outline, 'Reported by',
                      _path.contributorName),
                  _infoRow(Icons.thumb_up_outlined, 'Helpful votes',
                      '${_path.upvotes} villagers found this useful'),
                  _infoRow(Icons.route, 'Waypoints',
                      '${_path.points.length} GPS points recorded'),
                  const SizedBox(height: 20),
                  if (_updating)
                    const Center(child: CircularProgressIndicator())
                  else
                    Column(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _showUpdateDialog,
                            icon: const Icon(Icons.update),
                            label: const Text('Update Path Status'),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _upvote,
                            icon: const Icon(Icons.thumb_up_outlined),
                            label: const Text('Mark as Helpful'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFF2D6A4F),
                              side: const BorderSide(
                                  color: Color(0xFF2D6A4F), width: 2),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: const Color(0xFF2D6A4F)),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }
}
