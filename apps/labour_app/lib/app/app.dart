import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class LabourApp extends StatelessWidget {
  const LabourApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Labour App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: '/dashboard',
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}