import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:tourinvest/firebase_options.dart';

import 'app.dart';
import 'core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Firebase antes que nada
  // Usar DefaultFirebaseOptions.currentPlatform para web y móviles
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await InjectionContainer().init();

  runApp(ProviderScope(child: const App()));
}
