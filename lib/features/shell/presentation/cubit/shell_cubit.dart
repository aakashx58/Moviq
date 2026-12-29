import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the selected destination of the bottom navigation bar.
class ShellCubit extends Cubit<int> {
  ShellCubit() : super(home);

  static const int home = 0;
  static const int explore = 1;
  static const int orders = 2;
  static const int chats = 3;

  void select(int index) {
    if (index == state) return;
    emit(index);
  }
}
