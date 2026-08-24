// MarketFeed — single source of truth for all price ticks
// Emits one random stock tick every kTickIntervalMs milliseconds
// Last updated: 2025-07-10

import 'dart:async';
import 'dart:math';

import 'package:matchinetest/core/constants.dart';
import 'package:matchinetest/data/models/price_tick.dart';

class MarketFeed {
  MarketFeed._();
  static final instance = MarketFeed._();

  // Per-symbol stream controllers so only affected widgets rebuild
  final _controllers = <String, StreamController<PriceTick>>{};
  final _prices = <String, double>{...kStocks};
  final _random = Random();
  Timer? _timer;

  Stream<PriceTick> streamFor(String symbol) {
    _controllers.putIfAbsent(
      symbol,
      () => StreamController<PriceTick>.broadcast(),
    );
    return _controllers[symbol]!.stream;
  }

  double currentPrice(String symbol) => _prices[symbol] ?? kStocks[symbol]!;

  void start() {
    _timer ??= Timer.periodic(
      const Duration(milliseconds: kTickIntervalMs),
      (_) => _tick(),
    );
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    final symbol = kStocks.keys.elementAt(_random.nextInt(kStocks.length));
    final oldPrice = _prices[symbol]!;
    // Small random walk: ±0.18% per tick
    final newPrice = oldPrice * (1 + (_random.nextDouble() - 0.49) * 0.0018);
    _prices[symbol] = newPrice;

    final tick = PriceTick(
      symbol: symbol,
      price: newPrice,
      change: newPrice - kStocks[symbol]!,
      isUp: newPrice >= oldPrice,
    );

    _controllers[symbol]?.add(tick);
  }
}
