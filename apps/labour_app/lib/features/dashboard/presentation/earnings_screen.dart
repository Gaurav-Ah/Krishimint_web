import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class EarningsScreen extends StatelessWidget {
  const EarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      appBar: AppBar(
        title: const Text("My Earnings"),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),

              child: Padding(
                padding: const EdgeInsets.all(20),

                child: Column(

                  children: [

                    const Text(
                      "Total Earnings",
                      style: TextStyle(
                        fontSize: 18,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "₹ 12,500",
                      style: TextStyle(
                        fontSize: 34,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      "This Month",
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            _earningTile(
              "Today's Earnings",
              "₹850",
              Icons.today,
            ),

            _earningTile(
              "This Week",
              "₹4,200",
              Icons.calendar_view_week,
            ),

            _earningTile(
              "Completed Jobs",
              "18",
              Icons.work,
            ),

            _earningTile(
              "Pending Payment",
              "₹2,300",
              Icons.pending_actions,
            ),

          ],
        ),
      ),
    );
  }

  Widget _earningTile(
      String title,
      String value,
      IconData icon,
      ) {

    return Card(

      margin: const EdgeInsets.only(bottom: 15),

      child: ListTile(

        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.15),
          child: Icon(
            icon,
            color: AppColors.primary,
          ),
        ),

        title: Text(title),

        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}