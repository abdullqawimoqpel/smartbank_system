import '../utils/logger.dart';

enum CircuitBreakerState { closed, open, halfOpen }

class CircuitBreakerService {
  final String name;
  final int failureThreshold;
  final Duration timeout;

  CircuitBreakerState _state = CircuitBreakerState.closed;
  int _failureCount = 0;
  DateTime? _lastFailureTime;
  final List<Duration> _responseTimes = [];

  CircuitBreakerService({
    required this.name,
    this.failureThreshold = 5,
    this.timeout = const Duration(seconds: 30),
  });

  Future<T> execute<T>(Future<T> Function() operation) async {
    if (_state == CircuitBreakerState.open) {
      if (_shouldAttemptReset()) {
        _state = CircuitBreakerState.halfOpen;
        AppLogger.i('Circuit breaker $name entered half-open state');
      } else {
        throw CircuitBreakerOpenException('Circuit breaker $name is open');
      }
    }

    try {
      final stopwatch = Stopwatch()..start();
      final result = await operation();
      stopwatch.stop();
      _recordSuccess(stopwatch.elapsed);
      return result;
    } catch (e) {
      _recordFailure();
      throw e;
    }
  }

  void _recordSuccess(Duration responseTime) {
    _responseTimes.add(responseTime);
    if (_responseTimes.length > 100) _responseTimes.removeAt(0);
    if (_state == CircuitBreakerState.halfOpen) {
      _state = CircuitBreakerState.closed;
      _failureCount = 0;
      AppLogger.i('Circuit breaker $name closed after successful operation');
    }
  }

  void _recordFailure() {
    _failureCount++;
    _lastFailureTime = DateTime.now();
    if (_state == CircuitBreakerState.halfOpen) {
      _state = CircuitBreakerState.open;
      AppLogger.w('Circuit breaker $name opened after failure in half-open state');
    } else if (_state == CircuitBreakerState.closed && _failureCount >= failureThreshold) {
      _state = CircuitBreakerState.open;
      AppLogger.w('Circuit breaker $name opened after $failureThreshold failures');
    }
  }

  bool _shouldAttemptReset() {
    if (_lastFailureTime == null) return true;
    return DateTime.now().isAfter(_lastFailureTime!.add(timeout));
  }

  CircuitBreakerStats getStats() {
    final avgResponseTime = _responseTimes.isEmpty
        ? Duration.zero
        : _responseTimes.reduce((a, b) => a + b) ~/ _responseTimes.length;
    return CircuitBreakerStats(
      name: name,
      state: _state,
      failureCount: _failureCount,
      lastFailureTime: _lastFailureTime,
      avgResponseTime: avgResponseTime,
      totalRequests: _responseTimes.length,
    );
  }

  void reset() {
    _state = CircuitBreakerState.closed;
    _failureCount = 0;
    _lastFailureTime = null;
    _responseTimes.clear();
    AppLogger.i('Circuit breaker $name manually reset');
  }
}

class CircuitBreakerOpenException implements Exception {
  final String message;
  CircuitBreakerOpenException(this.message);
}

class CircuitBreakerStats {
  final String name;
  final CircuitBreakerState state;
  final int failureCount;
  final DateTime? lastFailureTime;
  final Duration avgResponseTime;
  final int totalRequests;
  CircuitBreakerStats({
    required this.name,
    required this.state,
    required this.failureCount,
    required this.lastFailureTime,
    required this.avgResponseTime,
    required this.totalRequests,
  });
}
