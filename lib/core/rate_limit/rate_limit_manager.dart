class RateLimitManager {
  final Map<String, RateLimitBucket> _buckets = {};
  final Duration _window;
  final int _maxRequests;

  RateLimitManager({required Duration window, required int maxRequests})
      : _window = window,
        _maxRequests = maxRequests;

  bool isAllowed(String key) {
    final now = DateTime.now();
    final bucket = _buckets.putIfAbsent(key, () => RateLimitBucket());
    bucket.clean(now, _window);
    if (bucket.count >= _maxRequests) return false;
    bucket.add(now);
    return true;
  }

  Duration getWaitTime(String key) {
    final bucket = _buckets[key];
    if (bucket == null || bucket.count < _maxRequests) return Duration.zero;
    final oldestRequest = bucket.requests.first;
    return oldestRequest.add(_window).difference(DateTime.now());
  }

  void reset(String key) => _buckets.remove(key);
  void resetAll() => _buckets.clear();
}

class RateLimitBucket {
  final List<DateTime> requests = [];
  void add(DateTime time) => requests.add(time);
  void clean(DateTime now, Duration window) =>
      requests.removeWhere((time) => time.isBefore(now.subtract(window)));
  int get count => requests.length;
}
