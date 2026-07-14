import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'jobs_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';
import 'post_job_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  static const List<Widget> _screens = [
  HomeScreen(),
  JobsScreen(),
  PostJobScreen(),
  ChatScreen(),
  ProfileScreen(),
];

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _currentIndex == 0
          ? DashboardAppBar(
              userName: 'Anil',
              location: 'Nashik, Maharashtra',
              onNotificationTap: () {},
              onProfileTap: () => _onNavTap(3),
            )
          : null,
      body: SafeArea(
        top: _currentIndex != 0,
        child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: IndexedStack(
                index: _currentIndex,
                children: _screens,
            ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}