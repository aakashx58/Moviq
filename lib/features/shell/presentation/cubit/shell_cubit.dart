import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the selected destination of the bottom navigation bar.
class ShellCubit extends Cubit<int> {
  ShellCubit() : super(home);

  static const int home = 0;
  static const int explore = 1;
  static const int orders = 2;
  static const int chats = 3;
  static const int profile = 4;

  /// Number of tabs in the bottom navigation.
  static const int tabCount = 5;

  void select(int index) {
    if (index < 0 || index >= tabCount) return;
    if (index == state) return;
    emit(index);
  }
}
