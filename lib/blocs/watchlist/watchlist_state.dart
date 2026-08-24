// watchlist_state.dart
// Immutable state for all watchlists.
// Last updated: 2025-07-10

import 'package:equatable/equatable.dart';

class WatchlistState extends Equatable {
  const WatchlistState({
    required this.watchlists,
    required this.selectedName,
  });

  // Ordered map: watchlist name → ordered list of symbols
  final Map<String, List<String>> watchlists;
  final String selectedName;

  List<String> get selectedItems => watchlists[selectedName] ?? const [];

  WatchlistState copyWith({
    Map<String, List<String>>? watchlists,
    String? selectedName,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      selectedName: selectedName ?? this.selectedName,
    );
  }

  @override
  List<Object?> get props => [watchlists, selectedName];
}
