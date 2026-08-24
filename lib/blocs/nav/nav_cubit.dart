// nav_cubit.dart
// Manages the bottom navigation tab index.
// Replaces the only remaining setState in HomeScreen.
// Last updated: 2025-07-10

import 'package:flutter_bloc/flutter_bloc.dart';

class NavCubit extends Cubit<int> {
  NavCubit() : super(0);

  void goTo(int index) => emit(index);
}
