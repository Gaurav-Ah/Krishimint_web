import 'package:flutter/material.dart';

import 'package:labour_app/features/splash/splash/splash_screen.dart';
import 'package:labour_app/features/splash/language/language_screen.dart';
import 'package:labour_app/features/splash/onboarding/onboarding_screen.dart';
import 'package:labour_app/features/splash/auth/presentation/presentation/login_screen.dart';
import 'package:labour_app/features/dashboard/presentation/dashboard_screen.dart';
import '../features/dashboard/presentation/job_details_screen.dart';
import '../features/dashboard/presentation/my_jobs_screen.dart';
import '../features/dashboard/presentation/earnings_screen.dart';
import '../features/dashboard/presentation/browse_jobs_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      

      case '/my-jobs':
        return MaterialPageRoute(
          builder: (_) => const MyJobsScreen(),
        );

      case '/job-details':
        return MaterialPageRoute(
          builder: (_) => const JobDetailsScreen(),
          settings: settings,
  );

      case '/':
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );

      case '/language':
        return MaterialPageRoute(
          builder: (_) => const LanguageScreen(),
        );

      case '/onboarding':
        return MaterialPageRoute(
          builder: (_) => const OnboardingScreen(),
        );

      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );

      case '/dashboard':
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        );

      case '/browse-jobs':
        return MaterialPageRoute(
          builder:(_)=>
          const BrowseJobsScreen(),

        );

      case '/earnings':
        return MaterialPageRoute(
          builder: (_) => const EarningsScreen(),
        );  

      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text('Page Not Found'),
            ),
          ),
        );
    }
  }
}