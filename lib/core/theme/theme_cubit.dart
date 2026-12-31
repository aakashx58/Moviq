import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// Holds the active [ThemeMode]. Moviq follows the device theme by default;
/// users can override from Profile → Appearance.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  bool get isDark => state == ThemeMode.dark;

  void toggle() => emit(isDark ? ThemeMode.light : ThemeMode.dark);

  void setMode(ThemeMode mode) {
    if (mode == state) return;
    emit(mode);
  }
}
