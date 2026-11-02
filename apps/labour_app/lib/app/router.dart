import 'package:flutter/material.dart';

import 'package:labour_app/features/splash/splash/splash_screen.dart';
import 'package:labour_app/features/splash/intro/intro_screen.dart';
import 'package:labour_app/features/splash/language/language_screen.dart';
import 'package:labour_app/features/splash/onboarding/onboarding_screen.dart';
import 'package:labour_app/features/splash/auth/presentation/presentation/login_screen.dart';
import 'package:labour_app/features/splash/auth/presentation/presentation/otp_screen.dart';
import 'package:labour_app/features/worker_requests/presentation/incoming_requests_screen.dart';
import 'package:labour_app/features/dashboard/presentation/dashboard_screen.dart';
import '../features/dashboard/presentation/job_details_screen.dart';
import '../features/dashboard/presentation/my_jobs_screen.dart';
import '../features/dashboard/presentation/earnings_screen.dart';
import '../features/dashboard/presentation/browse_jobs_screen.dart';
import '../features/dashboard/presentation/schemes_screen.dart';
import '../features/dashboard/presentation/profile_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
        );

      case '/intro':
        return MaterialPageRoute(
          builder: (_) => const IntroScreen(),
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

      case '/otp':
        // LoginScreen passes phone as a plain String via arguments.
        final phone = settings.arguments as String? ?? '';
        return MaterialPageRoute(
          builder: (_) => OtpScreen(phone: phone),
        );

      case '/dashboard':
        return MaterialPageRoute(
          builder: (_) => const DashboardScreen(),
        );

      case '/my-jobs':
        return MaterialPageRoute(
          builder: (_) => const MyJobsScreen(),
        );

      case '/job-details':
        return MaterialPageRoute(
          builder: (_) => const JobDetailsScreen(),
          settings: settings,
        );

      case '/browse-jobs':
        return MaterialPageRoute(
          builder: (_) => const BrowseJobsScreen(),
        );

      case '/earnings':
        return MaterialPageRoute(
          builder: (_) => const EarningsScreen(),
        );

      case '/schemes':
        return MaterialPageRoute(
          builder: (_) => const SchemesScreen(),
        );

      case '/profile':
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );

      case '/incoming-requests':
        return MaterialPageRoute(
          builder: (_) => const IncomingRequestsScreen(),
        );
    }
    // Fallback for undefined routes
    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        body: Center(child: Text('Page Not Found')),
      ),
    );
  }
}