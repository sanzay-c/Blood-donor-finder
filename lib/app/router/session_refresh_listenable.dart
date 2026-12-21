import 'dart:async';

import 'package:flutter/foundation.dart';

/// Bridges a Cubit stream to the [Listenable] expected by `GoRouter`.
class SessionRefreshListenable extends ChangeNotifier {
  SessionRefreshListenable(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  StreamSubscription<dynamic>? _subscription;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
