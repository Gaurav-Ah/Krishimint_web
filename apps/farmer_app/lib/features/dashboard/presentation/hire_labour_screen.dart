import 'package:flutter/material.dart';
import '../widgets/hire_labour_card.dart';
import '../services/labour_service.dart';
import '../../worker_map/worker_map_screen.dart';

class HireLabourScreen extends StatefulWidget {
  const HireLabourScreen({super.key});

  @override
  State<HireLabourScreen> createState() => _HireLabourScreenState();
}

class _HireLabourScreenState extends State<HireLabourScreen> {
  final LabourService _labourService = LabourService();
  final TextEditingController _searchController = TextEditingController();

  List<dynamic> labourList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLabour();
  }

  Future<void> _loadLabour([String query = ""]) async {
    try {
      setState(() {
        isLoading = true;
      });

      final response =
          await _labourService.searchLabour(query: query);

      if (response.data["success"] == true) {
        setState(() {
          labourList = response.data["data"] ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          labourList = [];
          isLoading = false;
        });
      }
    } catch (e) {
      debugPrint(e.toString());

      setState(() {
        labourList = [];
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hire Labour"),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.map_rounded),
            tooltip: 'View on Map',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const WorkerMapScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _searchController,
              onChanged: (value) {
                _loadLabour(value);
              },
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
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : labourList.isEmpty
                      ? const Center(
                          child: Text(
                            "No labour found",
                            style: TextStyle(fontSize: 16),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: () => _loadLabour(
                            _searchController.text,
                          ),
                          child: ListView.builder(
                            itemCount: labourList.length,
                            itemBuilder: (context, index) {
                              final labour = labourList[index];

                              return Padding(
                                padding:
                                    const EdgeInsets.only(bottom: 12),
                                child: HireLabourCard(
                                  name: labour["name"] ?? "",
                                  skill: labour["skill"] ?? "",
                                  rating: ((labour["rating"] ?? 0) as num)
                                      .toDouble(),
                                  location:
                                      labour["location"] ?? "",
                                  available:
                                      labour["available"] ?? false,
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}