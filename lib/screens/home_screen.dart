import 'package:flutter/material.dart';
import 'map_screen.dart';
import 'paths_list_screen.dart';
import 'leaderboard_screen.dart';
import 'add_path_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    MapScreen(),
    PathsListScreen(),
    LeaderboardScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        backgroundColor: const Color(0xFF1B4332),
        indicatorColor: const Color(0xFF52B788),
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.map_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.map, color: Color(0xFF1B4332)),
            label: 'Map',
          ),
          NavigationDestination(
            icon: Icon(Icons.route_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.route, color: Color(0xFF1B4332)),
            label: 'Haadis',
          ),
          NavigationDestination(
            icon: Icon(Icons.leaderboard_outlined, color: Colors.white70),
            selectedIcon: Icon(Icons.leaderboard, color: Color(0xFF1B4332)),
            label: 'Heroes',
          ),
        ],
      ),
      floatingActionButton: _currentIndex == 0 || _currentIndex == 1
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddPathScreen()),
                );
                if (result == true) {
                  setState(() {}); // Refresh
                }
              },
              backgroundColor: const Color(0xFFD4A017),
              foregroundColor: const Color(0xFF1B4332),
              icon: const Icon(Icons.add_road),
              label: const Text(
                'Draw Haadi',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            )
          : null,
    );
  }
}
