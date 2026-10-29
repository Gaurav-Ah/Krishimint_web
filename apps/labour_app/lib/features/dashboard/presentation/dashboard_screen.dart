import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/job_provider.dart';
import '../../dashboard/widgets/bottom_nav_bar.dart';
import '../../dashboard/widgets/dashboard_app_bar.dart';

import 'home_screen.dart';
import 'browse_jobs_screen.dart';
import 'chat_screen.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = const [
    HomeScreen(),
    BrowseJobsScreen(),
    ChatScreen(),
    NotificationsScreen(),
    ProfileScreen(),
];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    if (index == 0 || index == 1) {
      context.read<JobProvider>().fetchJobs();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _currentIndex == 0
          ? const DashboardAppBar(
              name: "Ramesh Kumar",
              unreadNotifications: 3,
            )
          : null,
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}