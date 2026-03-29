import 'package:flutter/widgets.dart';

class AppLifecycleService extends WidgetsBindingObserver {
  final List<LifecycleListener> _listeners = [];

  AppLifecycleService() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    for (var listener in _listeners) {
      listener.onLifecycleChanged(state);
    }
  }

  void addListener(LifecycleListener listener) => _listeners.add(listener);
  void removeListener(LifecycleListener listener) => _listeners.remove(listener);

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
  }
}

abstract class LifecycleListener {
  void onLifecycleChanged(AppLifecycleState state);
}
