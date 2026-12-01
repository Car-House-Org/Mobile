import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit({SharedPreferences? prefs})
      : _prefs = prefs,
        super(_readThemeMode(prefs));

  static const String _themeModeKey = 'theme_mode';

  SharedPreferences? _prefs;

  bool get isDarkMode => state == ThemeMode.dark;

  static ThemeMode _readThemeMode(SharedPreferences? prefs) {
    final storedValue = prefs?.getString(_themeModeKey);
    if (storedValue == ThemeMode.light.name) {
      return ThemeMode.light;
    }
    if (storedValue == ThemeMode.dark.name) {
      return ThemeMode.dark;
    }
    return ThemeMode.dark;
  }

  Future<void> loadTheme() async {
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    final loadedMode = _readThemeMode(prefs);
    if (loadedMode != state) {
      emit(loadedMode);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    final prefs = _prefs ??= await SharedPreferences.getInstance();
    await prefs.setString(_themeModeKey, mode.name);
  }

  Future<void> toggleTheme() async {
    final nextMode =
        state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(nextMode);
  }
}
