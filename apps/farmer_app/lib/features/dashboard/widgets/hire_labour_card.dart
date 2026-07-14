import 'package:flutter/material.dart';

class HireLabourCard extends StatelessWidget {
  final String name;
  final String skill;
  final double rating;
  final String location;
  final bool available;

  const HireLabourCard({
    super.key,
    required this.name,
    required this.skill,
    required this.rating,
    required this.location,
    required this.available,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          child: const Icon(Icons.person),
        ),
        title: Text(name),
        subtitle: Text("$skill\n$location"),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("⭐ $rating"),
            const SizedBox(height: 4),
            Text(
              available ? "Available" : "Busy",
              style: TextStyle(
                color: available ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}