import 'dart:async';

import 'package:injectable/injectable.dart';

/// Broadcasts successful request mutations so list and Home refresh.
@lazySingleton
class RequestRefreshSignal {
  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void notify() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }

  Future<void> dispose() => _controller.close();
}
