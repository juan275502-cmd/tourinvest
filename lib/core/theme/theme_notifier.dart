import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends Notifier<ThemeMode> {
  static const String _key = 'ti_tema';
  bool _userSelectedMode = false;

  @override
  ThemeMode build() {
    Future.microtask(_load);
    return ThemeMode.system;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!_userSelectedMode) {
      state = _fromString(prefs.getString(_key));
    }
  }

  Future<void> setMode(ThemeMode mode) async {
    _userSelectedMode = true;
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, _toString(mode));
  }

  static ThemeMode _fromString(String? value) => switch (value) {
    'diurno' => ThemeMode.light,
    'nocturno' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  static String _toString(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'diurno',
    ThemeMode.dark => 'nocturno',
    ThemeMode.system => 'sistema',
  };
}

final themeModeProvider = NotifierProvider<ThemeNotifier, ThemeMode>(
  ThemeNotifier.new,
);
