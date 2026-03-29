class RetryPolicyService {
  final int maxAttempts;
  final Duration initialDelay;
  final Duration maxDelay;
  final double backoffMultiplier;

  RetryPolicyService({
    this.maxAttempts = 3,
    this.initialDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 10),
    this.backoffMultiplier = 2.0,
  });

  Future<T> execute<T>(Future<T> Function() operation) async {
    Duration delay = initialDelay;
    int attempt = 0;

    while (true) {
      try {
        return await operation();
      } catch (e) {
        attempt++;
        if (attempt >= maxAttempts) rethrow;
        await Future.delayed(delay);
        delay = Duration(milliseconds: (delay.inMilliseconds * backoffMultiplier).toInt());
        if (delay > maxDelay) delay = maxDelay;
      }
    }
  }

  Future<T> executeWithCondition<T>(
    Future<T> Function() operation,
    bool Function(dynamic error) shouldRetry,
  ) async {
    Duration delay = initialDelay;
    int attempt = 0;
    while (true) {
      try {
        return await operation();
      } catch (e) {
        if (!shouldRetry(e) || attempt >= maxAttempts) rethrow;
        attempt++;
        await Future.delayed(delay);
        delay = Duration(milliseconds: (delay.inMilliseconds * backoffMultiplier).toInt());
        if (delay > maxDelay) delay = maxDelay;
      }
    }
  }
}
