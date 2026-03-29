import 'package:firebase_remote_config/firebase_remote_config.dart';

class FeatureToggleService {
  final FirebaseRemoteConfig _remoteConfig;
  final Map<String, bool> _localOverrides = {};

  FeatureToggleService({required FirebaseRemoteConfig remoteConfig}) : _remoteConfig = remoteConfig;

  bool isEnabled(String feature) {
    if (_localOverrides.containsKey(feature)) return _localOverrides[feature]!;
    try {
      return _remoteConfig.getBool(feature);
    } catch (e) {
      return false;
    }
  }

  void override(String feature, bool enabled) => _localOverrides[feature] = enabled;
  void removeOverride(String feature) => _localOverrides.remove(feature);
  void clearOverrides() => _localOverrides.clear();

  Map<String, bool> getAllFeatures() {
    final features = <String, bool>{};
    try {
      final allFeatures = _remoteConfig.getAll();
      for (var entry in allFeatures.entries) {
        if (entry.value.source == ValueSource.valueRemote) {
          features[entry.key] = entry.value.asBool();
        }
      }
    } catch (e) {}
    for (var entry in _localOverrides.entries) {
      features[entry.key] = entry.value;
    }
    return features;
  }
}
