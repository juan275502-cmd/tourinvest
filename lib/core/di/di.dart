/// Inyección de dependencias centralizada.
///
/// El contenedor [GetIt] registra los singletons y factories de la
/// aplicación. Se inicia en [main] antes de [runApp].
library;

import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;
