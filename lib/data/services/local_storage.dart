// LocalStorage — persists watchlists, holdings, balance, orders
// Each concern can be saved independently so cubits don't step on each other.
// Last updated: 2025-07-10

import 'dart:convert';

import 'package:matchinetest/data/models/holding.dart';
import 'package:matchinetest/data/models/order.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  LocalStorage._();
  static final instance = LocalStorage._();

  static const _keyWatchlists = 'watchlists';
  static const _keyHoldings = 'holdings';
  static const _keyBalance = 'balance';
  static const _keyOrders = 'orders';

  // ── Load ──────────────────────────────────────────────────────────────────

  Future<Map<String, List<String>>> loadWatchlists() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyWatchlists);
    if (raw == null) return {};
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return data.map((k, v) => MapEntry(k, (v as List).cast<String>()));
  }

  Future<Map<String, Holding>> loadHoldings() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyHoldings);
    if (raw == null) return {};
    final list = jsonDecode(raw) as List;
    return {
      for (final item in list)
        (item as Map<String, dynamic>)['symbol'] as String:
            Holding.fromJson(item),
    };
  }

  Future<double> loadBalance(double fallback) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyBalance) ?? fallback;
  }

  Future<List<Order>> loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyOrders);
    if (raw == null) return [];
    return (jsonDecode(raw) as List)
        .map((e) => Order.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  // ── Save (granular) ───────────────────────────────────────────────────────

  Future<void> saveWatchlists(Map<String, List<String>> watchlists) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyWatchlists, jsonEncode(watchlists));
  }

  Future<void> saveAll({
    required Map<String, List<String>> watchlists,
    required Map<String, Holding> holdings,
    required double balance,
    required List<Order> orders,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await Future.wait([
      // Only write watchlists if the caller actually provides them
      if (watchlists.isNotEmpty)
        prefs.setString(_keyWatchlists, jsonEncode(watchlists)),
      prefs.setString(
        _keyHoldings,
        jsonEncode(holdings.values.map((h) => h.toJson()).toList()),
      ),
      prefs.setDouble(_keyBalance, balance),
      prefs.setString(
        _keyOrders,
        jsonEncode(orders.map((o) => o.toJson()).toList()),
      ),
    ]);
  }
}
