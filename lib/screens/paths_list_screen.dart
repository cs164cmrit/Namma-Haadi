import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import '../models/haadi_path.dart';
import '../services/hive_service.dart';
import 'path_detail_screen.dart';

class PathsListScreen extends StatefulWidget {
  const PathsListScreen({super.key});

  @override
  State<PathsListScreen> createState() => _PathsListScreenState();
}

class _PathsListScreenState extends State<PathsListScreen> {
  List<HaadiPath> _filtered = [];
  bool _loading = true;
  PathStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    _loadPaths();
  }

  Future<void> _loadPaths() async {
    final paths = await HiveService.instance.getAllPaths();
    if (!mounted) return;
    setState(() {
      _filtered = List.from(paths);
      _loading = false;
    });
  }

  void _applyFilter(PathStatus? status) {
    setState(() {
      _filterStatus = status;
      HiveService.instance.getAllPaths().then((paths) {
        _filtered = status == null
            ? List.from(paths)
            : paths.where((p) => p.pathStatus == status).toList();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Haadis'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: _buildFilterChips(),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2D6A4F)))
          : RefreshIndicator(
              onRefresh: _loadPaths,
              child: _filtered.isEmpty
                  ? const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.route, size: 64, color: Colors.grey),
                          SizedBox(height: 12),
                          Text('No haadis found.\nBe the first to map one!',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _filtered.length,
                      itemBuilder: (_, i) => _PathCard(
                        path: _filtered[i],
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    PathDetailScreen(path: _filtered[i])),
                          );
                          _loadPaths();
                        },
                      ),
                    ),
            ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      color: const Color(0xFF1B4332),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _chip('All', null),
          const SizedBox(width: 8),
          _chip('✅ Dry', PathStatus.dry),
          const SizedBox(width: 8),
          _chip('🟡 Muddy', PathStatus.muddy),
          const SizedBox(width: 8),
          _chip('🔴 Flooded', PathStatus.flooded),
        ],
      ),
    );
  }

  Widget _chip(String label, PathStatus? status) {
    final selected = _filterStatus == status;
    return GestureDetector(
      onTap: () => _applyFilter(status),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF52B788) : Colors.white24,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label,
            style: TextStyle(
              color: selected ? const Color(0xFF1B4332) : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            )),
      ),
    );
  }
}

class _PathCard extends StatelessWidget {
  final HaadiPath path;
  final VoidCallback onTap;

  const _PathCard({required this.path, required this.onTap});

  Color get _statusColor {
    switch (path.pathStatus) {
      case PathStatus.dry:
        return const Color(0xFF40916C);
      case PathStatus.muddy:
        return const Color(0xFFE9C46A);
      case PathStatus.flooded:
        return const Color(0xFFE63946);
    }
  }

  String get _statusEmoji {
    switch (path.pathStatus) {
      case PathStatus.dry:
        return '✅';
      case PathStatus.muddy:
        return '🟡';
      case PathStatus.flooded:
        return '🔴';
    }
  }

  String get _statusLabel {
    switch (path.pathStatus) {
      case PathStatus.dry:
        return 'Dry & Clear';
      case PathStatus.muddy:
        return 'Muddy';
      case PathStatus.flooded:
        return 'FLOODED';
    }
  }

  @override
  Widget build(BuildContext context) {
    final timeAgo = _timeAgo(path.updatedAt);
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Column(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: _statusColor,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(path.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            )),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: _statusColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _statusColor, width: 1.5),
                        ),
                        child: Text(
                          '$_statusEmoji $_statusLabel',
                          style: TextStyle(
                              color: _statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  if (path.safetyNote != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.info_outline,
                            size: 14, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            path.safetyNote!,
                            style: TextStyle(
                                color: Colors.grey[700], fontSize: 12),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.person_outline,
                          size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(path.contributorName,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      const Spacer(),
                      const Icon(Icons.schedule, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(timeAgo,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey)),
                      const SizedBox(width: 12),
                      const Icon(Icons.thumb_up_outlined,
                          size: 14, color: Color(0xFF2D6A4F)),
                      const SizedBox(width: 4),
                      Text('${path.upvotes}',
                          style: const TextStyle(
                              fontSize: 12, color: Color(0xFF2D6A4F))),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return DateFormat('dd MMM').format(dt);
  }
}
