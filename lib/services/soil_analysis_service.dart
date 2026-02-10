class SoilSample {
  final double n;
  final double p;
  final double k;
  final double ph;
  final double temperatureC;
  final double humidityPct;
  final double moisturePct;

  const SoilSample({
    required this.n,
    required this.p,
    required this.k,
    required this.ph,
    required this.temperatureC,
    required this.humidityPct,
    required this.moisturePct,
  });
}

class Range {
  final double min;
  final double max;

  const Range(this.min, this.max);

  double get width => max - min;

  bool contains(double value) => value >= min && value <= max;

  double distanceOutside(double value) {
    if (value < min) return min - value;
    if (value > max) return value - max;
    return 0;
  }
}

class CropIdealSoil {
  final String crop;
  final Range n;
  final Range p;
  final Range k;
  final Range ph;
  final Range temperatureC;
  final Range humidityPct;
  final Range moisturePct;

  const CropIdealSoil({
    required this.crop,
    required this.n,
    required this.p,
    required this.k,
    required this.ph,
    required this.temperatureC,
    required this.humidityPct,
    required this.moisturePct,
  });
}

class SoilIssue {
  final String parameter;
  final double value;
  final Range ideal;
  final String status;

  const SoilIssue({
    required this.parameter,
    required this.value,
    required this.ideal,
    required this.status,
  });
}

class CropSuitability {
  final CropIdealSoil crop;
  final double score;
  final List<SoilIssue> issues;

  const CropSuitability({
    required this.crop,
    required this.score,
    required this.issues,
  });
}

class SoilAnalysisResult {
  final SoilSample sample;
  final List<CropSuitability> topCrops;
  final List<SoilIssue> overallIssues;

  const SoilAnalysisResult({
    required this.sample,
    required this.topCrops,
    required this.overallIssues,
  });
}

class SoilAnalysisService {
  static const List<CropIdealSoil> crops = [
    CropIdealSoil(
      crop: 'Rice',
      n: Range(70, 140),
      p: Range(35, 70),
      k: Range(30, 80),
      ph: Range(5.5, 7.0),
      temperatureC: Range(20, 35),
      humidityPct: Range(70, 95),
      moisturePct: Range(60, 90),
    ),
    CropIdealSoil(
      crop: 'Wheat',
      n: Range(80, 130),
      p: Range(40, 80),
      k: Range(30, 90),
      ph: Range(6.0, 7.5),
      temperatureC: Range(12, 25),
      humidityPct: Range(40, 70),
      moisturePct: Range(35, 60),
    ),
    CropIdealSoil(
      crop: 'Maize (Corn)',
      n: Range(60, 120),
      p: Range(30, 70),
      k: Range(30, 80),
      ph: Range(5.8, 7.2),
      temperatureC: Range(18, 30),
      humidityPct: Range(50, 80),
      moisturePct: Range(40, 70),
    ),
    CropIdealSoil(
      crop: 'Cotton',
      n: Range(50, 120),
      p: Range(20, 60),
      k: Range(20, 80),
      ph: Range(5.5, 7.8),
      temperatureC: Range(21, 35),
      humidityPct: Range(40, 70),
      moisturePct: Range(35, 60),
    ),
    CropIdealSoil(
      crop: 'Sugarcane',
      n: Range(90, 140),
      p: Range(30, 80),
      k: Range(60, 140),
      ph: Range(6.0, 7.5),
      temperatureC: Range(20, 38),
      humidityPct: Range(60, 90),
      moisturePct: Range(55, 85),
    ),
    CropIdealSoil(
      crop: 'Chickpea',
      n: Range(20, 60),
      p: Range(40, 90),
      k: Range(20, 60),
      ph: Range(6.0, 8.0),
      temperatureC: Range(15, 28),
      humidityPct: Range(30, 60),
      moisturePct: Range(25, 45),
    ),
    CropIdealSoil(
      crop: 'Groundnut (Peanut)',
      n: Range(20, 70),
      p: Range(40, 100),
      k: Range(20, 80),
      ph: Range(5.8, 7.2),
      temperatureC: Range(20, 32),
      humidityPct: Range(40, 70),
      moisturePct: Range(30, 55),
    ),
    CropIdealSoil(
      crop: 'Sorghum (Jowar)',
      n: Range(40, 100),
      p: Range(20, 60),
      k: Range(20, 80),
      ph: Range(5.5, 8.0),
      temperatureC: Range(20, 35),
      humidityPct: Range(30, 60),
      moisturePct: Range(25, 45),
    ),
    CropIdealSoil(
      crop: 'Potato',
      n: Range(60, 120),
      p: Range(40, 90),
      k: Range(90, 160),
      ph: Range(5.0, 6.5),
      temperatureC: Range(10, 25),
      humidityPct: Range(60, 90),
      moisturePct: Range(45, 70),
    ),
    CropIdealSoil(
      crop: 'Tomato',
      n: Range(60, 120),
      p: Range(40, 100),
      k: Range(60, 140),
      ph: Range(5.5, 7.0),
      temperatureC: Range(18, 32),
      humidityPct: Range(50, 80),
      moisturePct: Range(40, 70),
    ),
  ];

  SoilAnalysisResult analyze(SoilSample sample) {
    final scored = crops
        .map((c) => _scoreCrop(sample: sample, crop: c))
        .toList()
      ..sort((a, b) => a.score.compareTo(b.score));

    final top = scored.take(3).toList();
    final overallIssues = _issuesForCrop(sample: sample, crop: top.first.crop);

    return SoilAnalysisResult(sample: sample, topCrops: top, overallIssues: overallIssues);
  }

  CropSuitability _scoreCrop({required SoilSample sample, required CropIdealSoil crop}) {
    final weights = <String, double>{
      'N': 1.2,
      'P': 1.0,
      'K': 1.0,
      'pH': 0.9,
      'Temperature': 0.8,
      'Humidity': 0.6,
      'Moisture': 0.7,
    };

    double penalty(Range ideal, double value, String key) {
      final dist = ideal.distanceOutside(value);
      if (dist == 0) return 0;
      final normalized = dist / (ideal.width == 0 ? 1 : ideal.width);
      return normalized * (weights[key] ?? 1.0);
    }

    final score = penalty(crop.n, sample.n, 'N') +
        penalty(crop.p, sample.p, 'P') +
        penalty(crop.k, sample.k, 'K') +
        penalty(crop.ph, sample.ph, 'pH') +
        penalty(crop.temperatureC, sample.temperatureC, 'Temperature') +
        penalty(crop.humidityPct, sample.humidityPct, 'Humidity') +
        penalty(crop.moisturePct, sample.moisturePct, 'Moisture');

    final issues = _issuesForCrop(sample: sample, crop: crop);

    return CropSuitability(crop: crop, score: score, issues: issues);
  }

  List<SoilIssue> _issuesForCrop({required SoilSample sample, required CropIdealSoil crop}) {
    SoilIssue issue(String parameter, double value, Range ideal) {
      final status = value < ideal.min
          ? 'Low'
          : value > ideal.max
              ? 'High'
              : 'Ideal';
      return SoilIssue(parameter: parameter, value: value, ideal: ideal, status: status);
    }

    return [
      issue('Nitrogen (N)', sample.n, crop.n),
      issue('Phosphorus (P)', sample.p, crop.p),
      issue('Potassium (K)', sample.k, crop.k),
      issue('pH', sample.ph, crop.ph),
      issue('Temperature (°C)', sample.temperatureC, crop.temperatureC),
      issue('Humidity (%)', sample.humidityPct, crop.humidityPct),
      issue('Soil Moisture (%)', sample.moisturePct, crop.moisturePct),
    ];
  }
}

