// market_cubit.dart
// One MarketCubit instance lives at the app root (provided via MultiBlocProvider).
// It owns one Cubit<SymbolPriceState> per symbol so that only the widget
// subscribed to a specific symbol rebuilds when that symbol ticks.
// The underlying MarketFeed (data layer) is unchanged.
// Last updated: 2025-07-10

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/market/market_state.dart';
import 'package:matchinetest/core/constants.dart';
import 'package:matchinetest/data/models/price_tick.dart';
import 'package:matchinetest/data/services/market_feed.dart';

// One tiny Cubit per symbol — only that symbol's listeners rebuild on a tick.
class SymbolCubit extends Cubit<SymbolPriceState> {
  SymbolCubit(String symbol, MarketFeed feed)
      : super(_initialState(symbol, feed)) {
    _sub = feed.streamFor(symbol).listen(_onTick);
  }

  StreamSubscription<PriceTick>? _sub;

  static SymbolPriceState _initialState(String symbol, MarketFeed feed) {
    final price = feed.currentPrice(symbol);
    final open = kStocks[symbol]!;
    final change = price - open;
    return SymbolPriceState(
      symbol: symbol,
      price: price,
      change: change,
      changePct: open == 0 ? 0 : change / open * 100,
      isUp: change >= 0,
    );
  }

  void _onTick(PriceTick tick) {
    final open = kStocks[tick.symbol]!;
    emit(SymbolPriceState(
      symbol: tick.symbol,
      price: tick.price,
      change: tick.change,
      changePct: open == 0 ? 0 : tick.change / open * 100,
      isUp: tick.isUp,
    ));
  }

  @override
  Future<void> close() async {
    await _sub?.cancel();
    return super.close();
  }
}

// MarketCubit is the registry — it creates and exposes one SymbolCubit per
// symbol. Screens look up the right SymbolCubit via marketCubit.forSymbol().
class MarketCubit extends Cubit<void> {
  MarketCubit() : super(null) {
    _feed = MarketFeed.instance;
    // Create a SymbolCubit for every stock in the universe
    for (final symbol in kStocks.keys) {
      _symbolCubits[symbol] = SymbolCubit(symbol, _feed);
    }
    _feed.start();
  }

  late final MarketFeed _feed;
  final _symbolCubits = <String, SymbolCubit>{};

  // Returns the per-symbol cubit. Widgets use this to subscribe.
  SymbolCubit forSymbol(String symbol) => _symbolCubits[symbol]!;

  // Convenience: current price without subscribing to a stream
  double currentPrice(String symbol) => _feed.currentPrice(symbol);

  @override
  Future<void> close() async {
    for (final c in _symbolCubits.values) {
      await c.close();
    }
    _feed.stop();
    return super.close();
  }
}
