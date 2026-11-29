//test/core/theme/theme_notifier_test.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tourinvest/core/theme/theme_notifier.dart';

Future<void> _flush() async {
  for (var i = 0; i < 3; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

ProviderContainer _container() {
  final c = ProviderContainer();
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('sin valor guardado queda en system', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _container();

    expect(c.read(themeModeProvider), ThemeMode.system);
    await _flush();

    expect(c.read(themeModeProvider), ThemeMode.system);
  });

  test('carga el modo guardado al construirse', () async {
    SharedPreferences.setMockInitialValues({'ti_tema': 'nocturno'});
    final c = _container();

    c.read(themeModeProvider);
    await _flush();

    expect(c.read(themeModeProvider), ThemeMode.dark);
  });

  test('valor desconocido cae a system', () async {
    SharedPreferences.setMockInitialValues({'ti_tema': 'raro'});
    final c = _container();

    c.read(themeModeProvider);
    await _flush();

    expect(c.read(themeModeProvider), ThemeMode.system);
  });

  test('setMode actualiza estado y persiste', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _container();

    await c.read(themeModeProvider.notifier).setMode(ThemeMode.light);

    expect(c.read(themeModeProvider), ThemeMode.light);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('ti_tema'), 'diurno');
  });

  test('la carga inicial no pisa una selección del usuario', () async {
    SharedPreferences.setMockInitialValues({'ti_tema': 'nocturno'});
    final c = _container();
    final notifier = c.read(themeModeProvider.notifier);

    await notifier.setMode(ThemeMode.light);
    await _flush();

    expect(c.read(themeModeProvider), ThemeMode.light);
  });
}
