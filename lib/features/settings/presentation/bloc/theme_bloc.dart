import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- Events ---
abstract class ThemeEvent {}
class LoadThemeEvent extends ThemeEvent {}
class ToggleThemeEvent extends ThemeEvent {
  final ThemeMode themeMode;
  ToggleThemeEvent(this.themeMode);
}

// --- State ---
class ThemeState {
  final ThemeMode themeMode;
  ThemeState(this.themeMode);
}

// --- BLoC ---
class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  final SharedPreferences prefs;

  ThemeBloc({required this.prefs}) : super(ThemeState(ThemeMode.system)) {
    
    // Load saved theme on startup
    on<LoadThemeEvent>((event, emit) {
      final savedTheme = prefs.getString('theme_mode');
      if (savedTheme == 'light') {
        emit(ThemeState(ThemeMode.light));
      } else if (savedTheme == 'dark') {
        emit(ThemeState(ThemeMode.dark));
      } else {
        emit(ThemeState(ThemeMode.system));
      }
    });

    // Save and switch theme
    on<ToggleThemeEvent>((event, emit) async {
      emit(ThemeState(event.themeMode));
      if (event.themeMode == ThemeMode.light) {
        await prefs.setString('theme_mode', 'light');
      } else if (event.themeMode == ThemeMode.dark) {
        await prefs.setString('theme_mode', 'dark');
      } else {
        await prefs.remove('theme_mode'); // Reverts to system default
      }
    });
  }
}