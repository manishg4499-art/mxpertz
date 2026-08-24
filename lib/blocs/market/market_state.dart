// market_state.dart
// Immutable state for a single stock's live price data.
// MarketCubit emits one SymbolPriceState per symbol per tick.
// Using Equatable so BlocBuilder only rebuilds when values actually change.
// Last updated: 2025-07-10

import 'package:equatable/equatable.dart';

class SymbolPriceState extends Equatable {
  const SymbolPriceState({
    required this.symbol,
    required this.price,
    required this.change,
    required this.changePct,
    required this.isUp,
  });

  final String symbol;
  final double price;
  final double change;    // absolute change from day-open price
  final double changePct; // percentage change from day-open price
  final bool isUp;        // true = price rose on this tick

  @override
  List<Object?> get props => [symbol, price, change, changePct, isUp];
}
