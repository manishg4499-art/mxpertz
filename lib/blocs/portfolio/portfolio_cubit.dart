// portfolio_cubit.dart
// Manages holdings, wallet balance, and order execution.
// placeOrder() returns null on success or an error string on failure —
// the UI uses BlocListener to react to the result without setState.
// Last updated: 2025-07-10

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_state.dart';
import 'package:matchinetest/core/constants.dart';
import 'package:matchinetest/data/models/holding.dart';
import 'package:matchinetest/data/models/order.dart';
import 'package:matchinetest/data/services/local_storage.dart';
import 'package:matchinetest/data/services/market_feed.dart';

class PortfolioCubit extends Cubit<PortfolioState> {
  PortfolioCubit()
      : super(const PortfolioState(
          holdings: {},
          balance: kInitialBalance,
          orders: [],
        ));

  final _storage = LocalStorage.instance;
  final _feed = MarketFeed.instance;

  // Load persisted portfolio on app start
  Future<void> load() async {
    final holdings = await _storage.loadHoldings();
    final balance = await _storage.loadBalance(kInitialBalance);
    final orders = await _storage.loadOrders();
    emit(PortfolioState(
      holdings: holdings,
      balance: balance,
      orders: orders,
    ));
  }

  // Returns null on success, error message on failure.
  // Caller (TicketScreen via BlocListener) navigates on null result.
  String? placeOrder(String symbol, String side, double quantity) {
    if (quantity <= 0 || !quantity.isFinite) {
      return 'Enter a valid quantity greater than zero';
    }

    final execPrice = _feed.currentPrice(symbol);
    final value = quantity * execPrice;

    // Work on mutable copies — emit a new immutable state at the end
    final holdings = Map<String, Holding>.from(state.holdings);
    double balance = state.balance;

    if (side == 'BUY') {
      if (value > balance) return 'Insufficient available balance';

      final existing = holdings[symbol];
      if (existing == null) {
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: quantity,
          averagePrice: execPrice,
        );
      } else {
        // Weighted average cost — no floating-point drift
        final totalQty = existing.quantity + quantity;
        final newAvg =
            ((existing.quantity * existing.averagePrice) + value) / totalQty;
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: totalQty,
          averagePrice: newAvg,
        );
      }
      balance -= value;
    } else {
      final existing = holdings[symbol];
      if (existing == null || existing.quantity < quantity) {
        return 'Quantity exceeds your holding';
      }
      final remaining = existing.quantity - quantity;
      if (remaining == 0) {
        holdings.remove(symbol);
      } else {
        holdings[symbol] = Holding(
          symbol: symbol,
          quantity: remaining,
          averagePrice: existing.averagePrice,
        );
      }
      balance += value;
    }

    final orders = [
      Order(
        symbol: symbol,
        side: side,
        quantity: quantity,
        price: execPrice,
        time: DateTime.now(),
      ),
      ...state.orders,
    ];

    final newState = PortfolioState(
      holdings: holdings,
      balance: balance,
      orders: orders,
    );
    emit(newState);
    _persist(newState);
    return null; // success
  }

  void _persist(PortfolioState s) {
    _storage.saveAll(
      watchlists: const {}, // watchlists are owned by WatchlistCubit
      holdings: s.holdings,
      balance: s.balance,
      orders: s.orders,
    );
  }
}
