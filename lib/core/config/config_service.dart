class ConfigService {
  static final ConfigService _instance = ConfigService._internal();
  factory ConfigService() => _instance;
  ConfigService._internal();

  final Map<String, dynamic> _config = {};
  final List<ConfigListener> _listeners = [];

  void load(Map<String, dynamic> config) {
    _config.addAll(config);
    _notifyListeners();
  }

  T get<T>(String key, {T? defaultValue}) {
    final value = _config[key];
    if (value == null) return defaultValue as T;
    return value as T;
  }

  void set(String key, dynamic value) {
    _config[key] = value;
    _notifyListeners();
  }

  void addListener(ConfigListener listener) => _listeners.add(listener);
  void removeListener(ConfigListener listener) => _listeners.remove(listener);
  void _notifyListeners() {
    for (var listener in _listeners) {
      listener.onConfigChanged(_config);
    }
  }
}

abstract class ConfigListener {
  void onConfigChanged(Map<String, dynamic> config);
}
