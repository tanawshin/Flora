class PredictionComparison {
  const PredictionComparison({
    required this.predictedDate,
    required this.actualStartDate,
    required this.differenceDays,
    required this.confidenceLevel,
  });

  final DateTime predictedDate;
  final DateTime actualStartDate;
  final int differenceDays; // actual - predicted
  final String confidenceLevel;
}
