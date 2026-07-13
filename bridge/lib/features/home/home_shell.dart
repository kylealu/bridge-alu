import 'package:flutter/material.dart';
import '../../core/enums.dart';
import '../../core/theme.dart';
import '../../models/app_user.dart';
import '../applications/my_applications_screen.dart';
import '../opportunities/discovery_screen.dart';
import '../opportunities/my_postings_screen.dart';
import '../profile/profile_screen.dart';

// Role-aware bottom nav. Students and startups get different tab sets from the
// same shell, driven by user.role.
class HomeShell extends StatefulWidget {
  final AppUser user;
  const HomeShell({super.key, required this.user});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final isStudent = widget.user.role == UserRole.student;
    final tabs = isStudent
        ? [
            DiscoveryScreen(user: widget.user),
            MyApplicationsScreen(user: widget.user),
            ProfileScreen(user: widget.user),
          ]
        : [
            MyPostingsScreen(user: widget.user),
            ProfileScreen(user: widget.user),
          ];
    final destinations = isStudent
        ? const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Applications'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ]
        : const [
            NavigationDestination(icon: Icon(Icons.work_outline), selectedIcon: Icon(Icons.work), label: 'Postings'),
            NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
          ];

    return Scaffold(
      body: IndexedStack(index: _index, children: tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index.clamp(0, destinations.length - 1),
        onDestinationSelected: (i) => setState(() => _index = i),
        indicatorColor: AppColors.accent,
        destinations: destinations,
      ),
    );
  }
}
