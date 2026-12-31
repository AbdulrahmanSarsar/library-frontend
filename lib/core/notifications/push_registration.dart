/// Serializes token registration and teardown across session changes.
/// Firebase is deliberately behind callbacks so the lifecycle is testable.
class PushRegistration {
  PushRegistration({
    required this.isSignedIn,
    required this.hasPermission,
    required this.setAutoInit,
    required this.getToken,
    required this.deleteToken,
    required this.sendToken,
  });

  final bool Function() isSignedIn;
  final Future<bool> Function(bool request) hasPermission;
  final Future<void> Function(bool enabled) setAutoInit;
  final Future<String?> Function() getToken;
  final Future<void> Function() deleteToken;
  final Future<void> Function(String? token, String language) sendToken;

  Future<void> _tail = Future.value();
  int _generation = 0;
  bool _active = false;
  bool _requested = false;
  String? _registeredToken;

  Future<void> _enqueue(Future<void> Function() operation) {
    _tail = _tail.then((_) async {
      try {
        await operation();
      } on Exception {
        // Push is optional. Retry at the next resume/token rotation.
      }
    });
    return _tail;
  }

  bool _current(int generation) =>
      _active && _generation == generation && isSignedIn();

  Future<void> start(String language) {
    if (!_active) {
      _active = true;
      _generation++;
      _registeredToken = null;
    }
    return sync(language, requestPermission: true);
  }

  Future<void> sync(String language, {bool requestPermission = false}) {
    if (!_active) return Future.value();
    final generation = _generation;
    return _enqueue(() async {
      if (!_current(generation)) return;
      final request = requestPermission && !_requested;
      if (request) _requested = true;
      final allowed = await hasPermission(request);
      if (!_current(generation)) return;
      if (!allowed) {
        await setAutoInit(false);
        if (_registeredToken != null && _current(generation)) {
          await sendToken(null, language);
          _registeredToken = null;
        }
        await deleteToken();
        return;
      }
      await setAutoInit(true);
      if (!_current(generation)) return;
      final token = await getToken();
      if (!_current(generation) || token == null || token.isEmpty) return;
      // Re-register on resume even if unchanged: the server supports one
      // active token per account, so another device may have replaced it.
      await sendToken(token, language);
      if (_current(generation)) _registeredToken = token;
    });
  }

  Future<void> stop({bool force = false}) {
    if (!_active && !force) return _tail;
    _active = false;
    _generation++;
    _registeredToken = null;
    return _enqueue(() async {
      // Stop token generation and invalidate this installation token even
      // when the network logout request cannot reach the backend.
      try {
        await setAutoInit(false);
      } finally {
        await deleteToken();
      }
    });
  }
}
