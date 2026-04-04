/// Parsed body from `POST /api/chat` (and compatible echo endpoints).
class CoachChartDataPoint {
  const CoachChartDataPoint({required this.category, required this.value});

  final String category;
  final double value;

  factory CoachChartDataPoint.fromJson(Map<String, dynamic> json) {
    final v = json['value'];
    return CoachChartDataPoint(
      category: json['category']?.toString() ?? '',
      value: v is num ? v.toDouble() : double.tryParse('$v') ?? 0,
    );
  }
}

class CoachAiResponse {
  const CoachAiResponse({
    required this.reply,
    this.report,
    this.chartData = const [],
  });

  final String reply;
  final String? report;
  final List<CoachChartDataPoint> chartData;
}
