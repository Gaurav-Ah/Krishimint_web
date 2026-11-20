import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../widgets/dashboard_app_bar.dart';
import '../widgets/bottom_nav_bar.dart';
import 'home_screen.dart';
import 'jobs_screen.dart';
import 'chat_screen.dart';
import 'profile_screen.dart';
import 'post_job_screen.dart';
import '../../voice/voice_form_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  int _jobsRefreshKey = 0;

  void _onNavTap(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 1) {
        _jobsRefreshKey++; // Force fresh fetch of jobs
      }
    });
  }

  List<Widget> _buildScreens() {
    return [
      const HomeScreen(),
      JobsScreen(key: ValueKey('jobs_tab_$_jobsRefreshKey')),
      PostJobScreen(
        onJobSubmitted: () {
          setState(() {
            _jobsRefreshKey++;
            _currentIndex = 1; // Switch to My Jobs tab and refresh
          });
        },
      ),
      const ChatScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: _currentIndex == 0 ? FloatingActionButton.extended(
        heroTag: 'voice_form',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
          builder: (_) => const VoiceFormScreen())),
        icon: const Icon(Icons.mic), label: const Text('Voice Form'),
      ) : null,
      appBar: _currentIndex == 0
          ? DashboardAppBar(
              userName: 'Ganesh',
              location: 'Nashik, Maharashtra',
              onNotificationTap: () {},
              onProfileTap: () => _onNavTap(4),
            )
          : null,
      body: SafeArea(
        top: _currentIndex != 0,
        child: IndexedStack(
          index: _currentIndex,
          children: _buildScreens(),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
