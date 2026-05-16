import 'package:flutter/material.dart';
import '../models/haadi_path.dart';
import '../services/hive_service.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<Contributor> _contributors = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await HiveService.instance.getLeaderboard();
    if (mounted)
      setState(() {
        _contributors = data;
        _loading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🏆 Village Heroes'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Container(
            color: const Color(0xFF1B4332),
            padding: const EdgeInsets.all(12),
            child: const Text(
              'These heroes keep our village roads safe!',
              style: TextStyle(color: Colors.white70, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF2D6A4F)))
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: _contributors.length,
                itemBuilder: (_, i) => _LeaderCard(
                  rank: i + 1,
                  contributor: _contributors[i],
                ),
              ),
            ),
    );
  }
}

class _LeaderCard extends StatelessWidget {
  final int rank;
  final Contributor contributor;

  const _LeaderCard({required this.rank, required this.contributor});

  String get _medal {
    switch (rank) {
      case 1:
        return '🥇';
      case 2:
        return '🥈';
      case 3:
        return '🥉';
      default:
        return '#$rank';
    }
  }

  Color get _rankColor {
    switch (rank) {
      case 1:
        return const Color(0xFFD4A017);
      case 2:
        return const Color(0xFF9E9E9E);
      case 3:
        return const Color(0xFFCD7F32);
      default:
        return const Color(0xFF2D6A4F);
    }
  }

  int get _total => contributor.pathsAdded + contributor.updatesGiven;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: rank <= 3 ? 4 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: rank <= 3 ? Border.all(color: _rankColor, width: 2) : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Text(
                  _medal,
                  style: const TextStyle(fontSize: 28),
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                backgroundColor: _rankColor.withOpacity(0.2),
                radius: 22,
                child: Text(
                  contributor.name[0].toUpperCase(),
                  style: TextStyle(
                    color: _rankColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contributor.name,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _statBadge(
                            Icons.add_road, '${contributor.pathsAdded} paths'),
                        const SizedBox(width: 8),
                        _statBadge(Icons.update,
                            '${contributor.updatesGiven} updates'),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    '$_total',
                    style: TextStyle(
                      color: _rankColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                  const Text('points',
                      style: TextStyle(fontSize: 10, color: Colors.grey)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statBadge(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: Colors.grey),
        const SizedBox(width: 3),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
