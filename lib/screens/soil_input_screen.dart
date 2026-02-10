import 'package:flutter/material.dart';
import '../services/soil_analysis_service.dart';
import '../widgets/big_button.dart';
import '../widgets/plant_loader.dart';
import 'result_screen.dart';

class SoilInputPage extends StatefulWidget {
  const SoilInputPage({super.key});

  @override
  State<SoilInputPage> createState() => _SoilInputPageState();
}

class _SoilInputPageState extends State<SoilInputPage> {
  final nCtrl = TextEditingController();
  final pCtrl = TextEditingController();
  final kCtrl = TextEditingController();
  final tCtrl = TextEditingController();
  final hCtrl = TextEditingController();
  final mCtrl = TextEditingController();
  final phCtrl = TextEditingController();

  bool loading = false;

  Widget soilField(String label, TextEditingController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        style: Theme.of(context).textTheme.bodyLarge,
        decoration: InputDecoration(
          labelText: label,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text("Soil Check")),
      body: loading 
          ? const Center(child: PlantLoader())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Enter Soil Details",
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Fill in the values from your soil test report.",
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[700]),
                  ),
                  const SizedBox(height: 24),
                  
                  soilField("Nitrogen (N)", nCtrl),
                  soilField("Phosphorus (P)", pCtrl),
                  soilField("Potassium (K)", kCtrl),
                  soilField("Temperature (°C)", tCtrl),
                  soilField("Humidity (%)", hCtrl),
                  soilField("Soil Moisture (%)", mCtrl),
                  soilField("pH Level", phCtrl),

                  const SizedBox(height: 32),

                  BigButton(
                    text: "Find Best Crop",
                    icon: Icons.search,
                    onPressed: () async {
                      if (nCtrl.text.isEmpty ||
                          pCtrl.text.isEmpty ||
                          kCtrl.text.isEmpty ||
                          tCtrl.text.isEmpty ||
                          hCtrl.text.isEmpty ||
                          mCtrl.text.isEmpty ||
                          phCtrl.text.isEmpty) {
                         ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Please fill all fields")),
                          );
                          return;
                      }

                      setState(() => loading = true);

                      try {
                        final sample = SoilSample(
                          n: double.parse(nCtrl.text),
                          p: double.parse(pCtrl.text),
                          k: double.parse(kCtrl.text),
                          temperatureC: double.parse(tCtrl.text),
                          humidityPct: double.parse(hCtrl.text),
                          moisturePct: double.parse(mCtrl.text),
                          ph: double.parse(phCtrl.text),
                        );

                        final analysis = SoilAnalysisService().analyze(sample);

                        if (!context.mounted) return;

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResultPage(result: analysis),
                          ),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text("Invalid input: $e")),
                        );
                      }

                      if (mounted) {
                        setState(() => loading = false);
                      }
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
