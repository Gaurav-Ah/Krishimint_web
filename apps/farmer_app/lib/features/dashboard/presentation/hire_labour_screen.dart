import 'package:flutter/material.dart';
import '../widgets/hire_labour_card.dart';

class HireLabourScreen extends StatelessWidget {
  const HireLabourScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hire Labour"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(
                hintText: "Search labour by name or skill...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ListView(
                children: const [
                  HireLabourCard(
                    name: "Ramesh Patil",
                    skill: "Harvesting",
                    rating: 4.8,
                    location: "Nashik",
                    available: true,
                  ),
                  HireLabourCard(
                    name: "Suresh Jadhav",
                    skill: "Sowing",
                    rating: 4.6,
                    location: "Panchavati",
                    available: true,
                  ),
                  HireLabourCard(
                    name: "Ganesh More",
                    skill: "Irrigation",
                    rating: 4.9,
                    location: "Satpur",
                    available: false,
                  ),
                  HireLabourCard(
                    name: "Vishal Pawar",
                    skill: "Spraying",
                    rating: 4.5,
                    location: "Deolali",
                    available: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}