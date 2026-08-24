// portfolio_state.dart
// Immutable state for holdings, wallet balance, and order history.
// Last updated: 2025-07-10

import 'package:equatable/equatable.dart';
import 'package:matchinetest/data/models/holding.dart';
import 'package:matchinetest/data/models/order.dart';

class PortfolioState extends Equatable {
  const PortfolioState({
    required this.holdings,
    required this.balance,
    required this.orders,
  });

  // symbol → Holding (immutable snapshot — Holding itself is a value object here)
  final Map<String, Holding> holdings;
  final double balance;
  final List<Order> orders;

  PortfolioState copyWith({
    Map<String, Holding>? holdings,
    double? balance,
    List<Order>? orders,
  }) {
    return PortfolioState(
      holdings: holdings ?? this.holdings,
      balance: balance ?? this.balance,
      orders: orders ?? this.orders,
    );
  }

  @override
  List<Object?> get props => [holdings, balance, orders];
}
