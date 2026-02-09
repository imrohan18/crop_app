import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ResultPage extends StatelessWidget {
  final List<CropRecommendation> results;

  const ResultPage({super.key, required this.results});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.green[50],
      appBar: AppBar(title: const Text("Recommendation Result")),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: results.length,
        itemBuilder: (context, index) {
          final r = results[index];

          return Card(
            elevation: 4,
            margin: const EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Crop name
                  Text(
                    r.crop,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Deficiency
                  const Text(
                    "Nutrient Deficiency (kg/ha)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...r.deficiency.entries.map(
                    (e) => Text("${e.key} : ${e.value}"),
                  ),

                  const SizedBox(height: 10),

                  // Fertilizers
                  const Text(
                    "Organic Fertilizer (kg/acre)",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  ...r.fertilizers.map((f) => Text("• $f")),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
