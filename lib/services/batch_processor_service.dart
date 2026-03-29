import 'dart:async';
import '../core/utils/logger.dart';

/// خدمة معالجة الدفعات (جمع العناصر ومعالجتها دفعة واحدة)
class BatchProcessorService<T> {
  final int _batchSize;
  final Duration _interval;
  final Future<void> Function(List<T>) _processor;

  List<T> _queue = [];
  Timer? _timer;

  BatchProcessorService({
    required int batchSize,
    required Duration interval,
    required Future<void> Function(List<T>) processor,
  })  : _batchSize = batchSize,
        _interval = interval,
        _processor = processor;

  void add(T item) {
    _queue.add(item);
    if (_queue.length >= _batchSize) {
      _flush();
    } else if (_timer == null) {
      _timer = Timer(_interval, _flush);
    }
  }

  Future<void> _flush() async {
    if (_queue.isEmpty) return;
    final items = List<T>.from(_queue);
    _queue.clear();
    _timer?.cancel();
    _timer = null;
    try {
      await _processor(items);
    } catch (e) {
      // إعادة إضافة العناصر في حالة الفشل
      _queue.insertAll(0, items);
      AppLogger.e('Batch processing failed', error: e);
    }
  }

  Future<void> flush() async {
    if (_timer != null) {
      _timer?.cancel();
      _timer = null;
    }
    await _flush();
  }

  void dispose() {
    _timer?.cancel();
    flush();
  }
}
