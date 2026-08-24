// watchlist_cubit.dart
// Manages all watchlist CRUD operations and persists via LocalStorage.
// Last updated: 2025-07-10

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/watchlist/watchlist_state.dart';
import 'package:matchinetest/data/services/local_storage.dart';

class WatchlistCubit extends Cubit<WatchlistState> {
  WatchlistCubit()
      : super(const WatchlistState(
          watchlists: {
            'My Watchlist': ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
            'Banking': ['ICICIBANK', 'SBIN', 'AXISBANK'],
          },
          selectedName: 'My Watchlist',
        ));

  final _storage = LocalStorage.instance;

  // Load persisted watchlists on app start
  Future<void> load() async {
    final saved = await _storage.loadWatchlists();
    if (saved.isNotEmpty) {
      emit(WatchlistState(
        watchlists: saved,
        selectedName: saved.keys.first,
      ));
    }
  }

  void selectWatchlist(String name) {
    if (!state.watchlists.containsKey(name)) return;
    emit(state.copyWith(selectedName: name));
  }

  void addWatchlist(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty || state.watchlists.containsKey(trimmed)) return;
    final updated = Map<String, List<String>>.from(state.watchlists)
      ..[trimmed] = [];
    emit(state.copyWith(watchlists: updated, selectedName: trimmed));
    _persist(updated);
  }

  void renameWatchlist(String oldName, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    if (trimmed != oldName && state.watchlists.containsKey(trimmed)) return;

    // Rebuild map preserving insertion order
    final updated = <String, List<String>>{};
    for (final entry in state.watchlists.entries) {
      updated[entry.key == oldName ? trimmed : entry.key] = entry.value;
    }
    emit(state.copyWith(
      watchlists: updated,
      selectedName: state.selectedName == oldName ? trimmed : state.selectedName,
    ));
    _persist(updated);
  }

  void deleteWatchlist(String name) {
    if (state.watchlists.length <= 1) return;
    final updated = Map<String, List<String>>.from(state.watchlists)
      ..remove(name);
    final newSelected = state.selectedName == name
        ? updated.keys.first
        : state.selectedName;
    emit(state.copyWith(watchlists: updated, selectedName: newSelected));
    _persist(updated);
  }

  void updateItems(List<String> items) {
    final updated = Map<String, List<String>>.from(state.watchlists)
      ..[state.selectedName] = List<String>.from(items);
    emit(state.copyWith(watchlists: updated));
    _persist(updated);
  }

  void _persist(Map<String, List<String>> watchlists) {
    // Fire-and-forget — storage errors are non-fatal for UX
    _storage.saveWatchlists(watchlists);
  }
}
