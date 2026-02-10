import 'package:flutter/material.dart';
import '../services/soil_analysis_service.dart';
import '../widgets/big_button.dart';
import '../widgets/agri_card.dart';
import '../widgets/agri_scaffold.dart';
import '../widgets/agri_slider.dart';
import '../widgets/growing_plant_loader.dart';
import 'result_screen.dart';

class SoilInputPage extends StatefulWidget {
  const SoilInputPage({super.key});

  @override
  State<SoilInputPage> createState() => _SoilInputPageState();
}

class _SoilInputPageState extends State<SoilInputPage> {
  bool loading = false;
  final ValueNotifier<double> _progress = ValueNotifier(0);

  double _n = 90;
  double _p = 50;
  double _k = 60;
  double _temperature = 26;
  double _humidity = 70;
  double _moisture = 55;
  double _ph = 6.5;

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => loading = true);
    _progress.value = 0;

    final startedAt = DateTime.now();
    while (true) {
      final elapsed = DateTime.now().difference(startedAt).inMilliseconds;
      final t = (elapsed / 2600).clamp(0, 1);
      _progress.value = t.toDouble();
      if (t >= 1) break;
      await Future.delayed(const Duration(milliseconds: 60));
    }

    final sample = SoilSample(
      n: _n,
      p: _p,
      k: _k,
      temperatureC: _temperature,
      humidityPct: _humidity,
      moisturePct: _moisture,
      ph: _ph,
    );

    final analysis = SoilAnalysisService().analyze(sample);
    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ResultPage(result: analysis)),
    );

    if (!mounted) return;
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AgriScaffold(
      title: "Soil Analysis",
      body: loading
          ? GrowingPlantLoader(progress: _progress)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AgriCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Slide your soil values",
                        style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Real-time displays update as you drag. Tap “Predict Top 3 Crops” when ready.",
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text("Nutrients", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                AgriSlider(
                  label: "Nitrogen (N)",
                  unit: "kg/ha",
                  value: _n,
                  min: 0,
                  max: 200,
                  divisions: 200,
                  icon: Icons.bubble_chart_rounded,
                  onChanged: (v) => setState(() => _n = v),
                ),
                const SizedBox(height: 12),
                AgriSlider(
                  label: "Phosphorus (P)",
                  unit: "kg/ha",
                  value: _p,
                  min: 0,
                  max: 150,
                  divisions: 150,
                  icon: Icons.scatter_plot_rounded,
                  onChanged: (v) => setState(() => _p = v),
                ),
                const SizedBox(height: 12),
                AgriSlider(
                  label: "Potassium (K)",
                  unit: "kg/ha",
                  value: _k,
                  min: 0,
                  max: 200,
                  divisions: 200,
                  icon: Icons.grain_rounded,
                  onChanged: (v) => setState(() => _k = v),
                ),
                const SizedBox(height: 18),
                Text("Environment", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                AgriSlider(
                  label: "Temperature",
                  unit: "°C",
                  value: _temperature,
                  min: 0,
                  max: 50,
                  divisions: 100,
                  icon: Icons.thermostat_rounded,
                  onChanged: (v) => setState(() => _temperature = v),
                ),
                const SizedBox(height: 12),
                AgriSlider(
                  label: "Humidity",
                  unit: "%",
                  value: _humidity,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  icon: Icons.water_drop_rounded,
                  onChanged: (v) => setState(() => _humidity = v),
                ),
                const SizedBox(height: 12),
                AgriSlider(
                  label: "Soil Moisture",
                  unit: "%",
                  value: _moisture,
                  min: 0,
                  max: 100,
                  divisions: 100,
                  icon: Icons.opacity_rounded,
                  onChanged: (v) => setState(() => _moisture = v),
                ),
                const SizedBox(height: 12),
                AgriSlider(
                  label: "Soil pH",
                  unit: "",
                  value: _ph,
                  min: 3,
                  max: 10,
                  divisions: 70,
                  icon: Icons.science_rounded,
                  onChanged: (v) => setState(() => _ph = v),
                ),
                const SizedBox(height: 18),
                BigButton(
                  text: "Predict Top 3 Crops",
                  icon: Icons.auto_awesome_rounded,
                  onPressed: _submit,
                ),
              ],
            ),
    );
  }
}
