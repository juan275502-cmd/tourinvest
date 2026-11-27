import 'dart:async';

import 'package:flutter/widgets.dart';

/// Puente entre un [Stream] y el ciclo de vida de [Listenable] que exige
/// `go_router` para refrescar las redirecciones.
///
/// `GoRouter` solo reevalúa sus redirecciones cuando su `refreshListenable`
/// notifica. Este adaptador convierte cualquier [Stream] (por ejemplo el
/// `stream` de un `StateNotifier` de Riverpod) en un [Listenable] que
/// notifica en cada evento.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();

    _subscription = stream.asBroadcastStream().listen(
      (_) => notifyListeners(),
      onError: (_) => notifyListeners(),
    );
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
