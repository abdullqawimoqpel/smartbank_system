import 'dart:async';
import 'package:firebase_analytics/firebase_analytics.dart';

class MetricsCollectorService {
  final Map<String, List<Metric>> _metrics = {};
  final Duration _flushInterval = const Duration(minutes: 5);
  Timer? _flushTimer;

  MetricsCollectorService() {
    _startFlushTimer();
  }

  void recordMetric(String name, double value, {Map<String, String>? tags}) {
    _metrics.putIfAbsent(name, () => []).add(Metric(
      name: name,
      value: value,
      tags: tags ?? {},
      timestamp: DateTime.now(),
    ));
  }

  void recordLatency(String operation, Duration duration) {
    recordMetric('${operation}_latency', duration.inMilliseconds.toDouble());
  }

  void recordError(String errorType, String message) {
    recordMetric('error_count', 1, tags: {'error_type': errorType, 'error_message': message});
  }

  void recordUserAction(String action, String userId) {
    recordMetric('user_action', 1, tags: {'action': action, 'user_id': userId});
  }

  void recordTransaction(String type, double amount) {
    recordMetric('transaction_count', 1, tags: {'type': type});
    recordMetric('transaction_volume', amount, tags: {'type': type});
  }

  Future<Map<String, MetricSummary>> getMetricsSummary() async {
    final summary = <String, MetricSummary>{};
    for (var entry in _metrics.entries) {
      final values = entry.value.map((m) => m.value).toList();
      if (values.isEmpty) continue;
      summary[entry.key] = MetricSummary(
        name: entry.key,
        count: values.length,
        sum: values.reduce((a, b) => a + b),
        min: values.reduce((a, b) => a < b ? a : b),
        max: values.reduce((a, b) => a > b ? a : b),
        avg: values.reduce((a, b) => a + b) / values.length,
      );
    }
    return summary;
  }

  Future<void> flushMetrics() async {
    if (_metrics.isEmpty) return;
    final summary = await getMetricsSummary();
    for (var entry in summary.entries) {
      await FirebaseAnalytics.instance.logEvent(
        name: 'metric_${entry.key}',
        parameters: {
          'count': entry.value.count,
          'sum': entry.value.sum,
          'avg': entry.value.avg,
          'min': entry.value.min,
          'max': entry.value.max,
        },
      );
    }
    _metrics.clear();
  }

  void _startFlushTimer() {
    _flushTimer = Timer.periodic(_flushInterval, (_) => flushMetrics());
  }

  void dispose() {
    _flushTimer?.cancel();
    flushMetrics();
  }
}

class Metric {
  final String name;
  final double value;
  final Map<String, String> tags;
  final DateTime timestamp;
  Metric({required this.name, required this.value, required this.tags, required this.timestamp});
}

class MetricSummary {
  final String name;
  final int count;
  final double sum;
  final double min;
  final double max;
  final double avg;
  MetricSummary({required this.name, required this.count, required this.sum, required this.min, required this.max, required this.avg});
}
