// trading_store.dart
// COMMENTED OUT: 2025-07-10
// Replaced by BLoC/Cubit architecture:
//   - WatchlistCubit  → lib/blocs/watchlist/watchlist_cubit.dart
//   - PortfolioCubit  → lib/blocs/portfolio/portfolio_cubit.dart
//   - MarketCubit     → lib/blocs/market/market_cubit.dart
//   - NavCubit        → lib/blocs/nav/nav_cubit.dart
//
// Original TradingStore code preserved below for reference.

/*
import 'package:flutter/foundation.dart';
import 'package:matchinetest/core/constants.dart';
import 'package:matchinetest/data/models/holding.dart';
import 'package:matchinetest/data/models/order.dart';
import 'package:matchinetest/data/services/local_storage.dart';
import 'package:matchinetest/data/services/market_feed.dart';

class TradingStore extends ChangeNotifier {
  TradingStore._();
  static final instance = TradingStore._();

  final _feed = MarketFeed.instance;
  final _storage = LocalStorage.instance;

  final watchlists = <String, List<String>>{
    'My Watchlist': ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK'],
    'Banking': ['ICICIBANK', 'SBIN', 'AXISBANK'],
  };

  String selectedWatchlist = 'My Watchlist';

  final holdings = <String, Holding>{};
  final orders = <Order>[];
  double balance = kInitialBalance;

  Future<void> start() async {
    final savedLists = await _storage.loadWatchlists();
    if (savedLists.isNotEmpty) {
      watchlists..clear()..addAll(savedLists);
      selectedWatchlist = watchlists.keys.first;
    }
    final savedHoldings = await _storage.loadHoldings();
    if (savedHoldings.isNotEmpty) {
      holdings..clear()..addAll(savedHoldings);
    }
    balance = await _storage.loadBalance(kInitialBalance);
    final savedOrders = await _storage.loadOrders();
    orders..clear()..addAll(savedOrders);
    _feed.start();
    notifyListeners();
  }

  @override
  void dispose() {
    _feed.stop();
    super.dispose();
  }

  double price(String symbol) => _feed.currentPrice(symbol);

  double changePercent(String symbol) {
    final open = kStocks[symbol]!;
    final current = price(symbol);
    return (current - open) / open * 100;
  }

  double change(String symbol) => price(symbol) - kStocks[symbol]!;

  void addWatchlist(String name) {
    watchlists[name] = [];
    selectedWatchlist = name;
    _persist();
    notifyListeners();
  }

  void renameWatchlist(String oldName, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty || (trimmed != oldName && watchlists.containsKey(trimmed))) return;
    final items = watchlists.remove(oldName)!;
    watchlists[trimmed] = items;
    selectedWatchlist = trimmed;
    _persist();
    notifyListeners();
  }

  void deleteWatchlist(String name) {
    if (watchlists.length <= 1) return;
    watchlists.remove(name);
    selectedWatchlist = watchlists.keys.first;
    _persist();
    notifyListeners();
  }

  void updateWatchlistItems(List<String> items) {
    watchlists[selectedWatchlist] = items;
    _persist();
    notifyListeners();
  }

  String? placeOrder(String symbol, String side, double quantity) {
    if (quantity <= 0 || !quantity.isFinite) return 'Enter a valid quantity';
    final execPrice = price(symbol);
    final value = quantity * execPrice;
    final holding = holdings[symbol];
    if (side == 'BUY') {
      if (value > balance) return 'Insufficient available balance';
      if (holding == null) {
        holdings[symbol] = Holding(symbol: symbol, quantity: quantity, averagePrice: execPrice);
      } else {
        final totalQty = holding.quantity + quantity;
        holding.averagePrice = ((holding.quantity * holding.averagePrice) + value) / totalQty;
        holding.quantity = totalQty;
      }
      balance -= value;
    } else {
      if (holding == null || holding.quantity < quantity) return 'Quantity exceeds your holding';
      holding.quantity -= quantity;
      balance += value;
      if (holding.quantity == 0) holdings.remove(symbol);
    }
    orders.insert(0, Order(symbol: symbol, side: side, quantity: quantity, price: execPrice, time: DateTime.now()));
    _persist();
    notifyListeners();
    return null;
  }

  void _persist() {
    _storage.saveAll(watchlists: watchlists, holdings: holdings, balance: balance, orders: orders);
  }
}
*/
