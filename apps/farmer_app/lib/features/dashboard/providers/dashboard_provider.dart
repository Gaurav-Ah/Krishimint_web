import 'package:flutter/material.dart';

import '../services/dashboard_service.dart';

class DashboardProvider extends ChangeNotifier {
  final DashboardService _service = DashboardService();

  bool isLoading = false;

  Map<String, dynamic> dashboardData = {};

  Future<void> loadDashboard() async {
    try {
      isLoading = true;
      notifyListeners();

      final response = await _service.getDashboard();

      debugPrint(response.data.toString());

      if (response.data["success"] == true) {
        dashboardData = response.data["data"];
      }
    } catch (e) {
      debugPrint(e.toString());
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}