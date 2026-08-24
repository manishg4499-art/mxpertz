// holdings_screen.dart — Feature 4: Portfolio with live P&L, sortable
// Outer BlocBuilder<PortfolioCubit> reacts to buy/sell order changes.
// Each _HoldingRow uses BlocBuilder<SymbolCubit> so only that row rebuilds
// when its symbol ticks — the aggregate summary is recalculated in the outer
// builder which also subscribes to all held symbol cubits via buildWhen.
// No setState anywhere in this file.
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/market/market_cubit.dart';
import 'package:matchinetest/blocs/market/market_state.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_cubit.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_state.dart';
import 'package:matchinetest/core/theme.dart';
import 'package:matchinetest/data/models/holding.dart';
import 'package:matchinetest/presentation/screens/ticket_screen.dart';
import 'package:matchinetest/presentation/widgets/empty_state.dart';

enum SortBy { pnl, symbol, value }

// ── Sort Cubit ────────────────────────────────────────────────────────────────

class _SortCubit extends Cubit<SortBy> {
  _SortCubit() : super(SortBy.pnl);
  void set(SortBy s) => emit(s);
}

// ── Screen ────────────────────────────────────────────────────────────────────

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});

  List<Holding> _sorted(
    List<Holding> items,
    SortBy sort,
    MarketCubit market,
  ) {
    return [...items]..sort((a, b) {
        switch (sort) {
          case SortBy.symbol:
            return a.symbol.compareTo(b.symbol);
          case SortBy.value:
            return (b.quantity * market.currentPrice(b.symbol))
                .compareTo(a.quantity * market.currentPrice(a.symbol));
          case SortBy.pnl:
            final pnlA =
                a.quantity * (market.currentPrice(a.symbol) - a.averagePrice);
            final pnlB =
                b.quantity * (market.currentPrice(b.symbol) - b.averagePrice);
            return pnlB.compareTo(pnlA);
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => _SortCubit(),
      child: BlocBuilder<_SortCubit, SortBy>(
        builder: (context, sort) {
          return BlocBuilder<PortfolioCubit, PortfolioState>(
            builder: (context, portfolioState) {
              final market = context.read<MarketCubit>();
              final portfolioCubit = context.read<PortfolioCubit>();
              final items = _sorted(
                portfolioState.holdings.values.toList(),
                sort,
                market,
              );

              // Aggregate summary — recalculated whenever portfolio or any
              // held symbol ticks (the _HoldingRow builders handle per-row
              // updates; the summary card is rebuilt by _SummaryCard below)
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  const Text(
                    'Holdings',
                    style: TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Your portfolio at a glance',
                    style: TextStyle(color: kTextDim),
                  ),
                  const SizedBox(height: 20),

                  // Summary card — subscribes to all held symbol cubits
                  _SummaryCard(holdings: portfolioState.holdings.values.toList()),
                  const SizedBox(height: 22),

                  // Sort control
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Positions',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      DropdownButton<SortBy>(
                        value: sort,
                        underline: const SizedBox(),
                        items: const [
                          DropdownMenuItem(
                            value: SortBy.pnl,
                            child: Text('Sort: P&L'),
                          ),
                          DropdownMenuItem(
                            value: SortBy.symbol,
                            child: Text('Sort: Symbol'),
                          ),
                          DropdownMenuItem(
                            value: SortBy.value,
                            child: Text('Sort: Value'),
                          ),
                        ],
                        onChanged: (v) =>
                            context.read<_SortCubit>().set(v!),
                      ),
                    ],
                  ),

                  // Empty state or holding rows
                  if (items.isEmpty)
                    const EmptyState(
                      icon: Icons.account_balance_wallet_outlined,
                      title: 'No holdings yet',
                      subtitle: 'Buy an instrument to see it here',
                    )
                  else
                    ...items.map(
                      (h) => _HoldingRow(
                        key: ValueKey(h.symbol),
                        holding: h,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => TicketScreen(
                              portfolioCubit: portfolioCubit,
                              symbol: h.symbol,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

// ── Summary card — subscribes to every held symbol's SymbolCubit ─────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.holdings});

  final List<Holding> holdings;

  @override
  Widget build(BuildContext context) {
    final market = context.read<MarketCubit>();

    // If there are no holdings, render a static zero card
    if (holdings.isEmpty) {
      return _buildCard(0, 0, 0);
    }

    // Chain BlocBuilders for each held symbol so the card updates on any tick.
    // For up to 10 symbols this is perfectly efficient — each BlocBuilder only
    // rebuilds when its specific symbol's price changes.
    return _ChainedSummary(holdings: holdings, market: market);
  }

  static Widget _buildCard(double invested, double current, double pnl) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: kDark,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'TOTAL P&L',
            style: TextStyle(
              color: Color(0xff9bb7ad),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '${pnl >= 0 ? '+' : ''}₹${pnl.toStringAsFixed(2)}',
            style: TextStyle(
              color: pnl >= 0 ? const Color(0xff4cde9e) : kRed,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Invested  ₹${invested.toStringAsFixed(0)}',
                style: const TextStyle(color: Color(0xffc6d9d2)),
              ),
              Text(
                'Current  ₹${current.toStringAsFixed(0)}',
                style: const TextStyle(color: Color(0xffc6d9d2)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Recursively chains BlocBuilders for each held symbol.
// When any symbol ticks, the whole chain re-evaluates the aggregate totals.
class _ChainedSummary extends StatelessWidget {
  const _ChainedSummary({
    required this.holdings,
    required this.market,
    this.depth = 0,
    this.accumulated = const {},
  });

  final List<Holding> holdings;
  final MarketCubit market;
  final int depth;
  // Accumulated prices from outer builders: symbol → current price
  final Map<String, double> accumulated;

  @override
  Widget build(BuildContext context) {
    if (depth >= holdings.length) {
      // All symbols resolved — compute and render the card
      double invested = 0;
      double current = 0;
      for (final h in holdings) {
        invested += h.quantity * h.averagePrice;
        final ltp = accumulated[h.symbol] ?? market.currentPrice(h.symbol);
        current += h.quantity * ltp;
      }
      final pnl = current - invested;
      return _SummaryCard._buildCard(invested, current, pnl);
    }

    final h = holdings[depth];
    final symbolCubit = market.forSymbol(h.symbol);

    return BlocBuilder<SymbolCubit, SymbolPriceState>(
      bloc: symbolCubit,
      builder: (_, state) {
        final next = Map<String, double>.from(accumulated)
          ..[h.symbol] = state.price;
        return _ChainedSummary(
          holdings: holdings,
          market: market,
          depth: depth + 1,
          accumulated: next,
        );
      },
    );
  }
}

// ── Individual holding row ────────────────────────────────────────────────────

class _HoldingRow extends StatelessWidget {
  const _HoldingRow({
    super.key,
    required this.holding,
    required this.onTap,
  });

  final Holding holding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final symbolCubit =
        context.read<MarketCubit>().forSymbol(holding.symbol);

    return BlocBuilder<SymbolCubit, SymbolPriceState>(
      bloc: symbolCubit,
      builder: (_, state) {
        final invested = holding.quantity * holding.averagePrice;
        final currentValue = holding.quantity * state.price;
        final pnl = currentValue - invested;
        final pnlPct = invested == 0 ? 0.0 : pnl / invested * 100;
        final color = pnl >= 0 ? kGreen : kRed;

        return InkWell(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: kBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        holding.symbol,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${holding.quantity.toStringAsFixed(2)} qty  •  '
                        'Avg ₹${holding.averagePrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${state.price.toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      '${pnl >= 0 ? '+' : ''}₹${pnl.toStringAsFixed(2)}'
                      '  (${pnlPct >= 0 ? '+' : ''}${pnlPct.toStringAsFixed(2)}%)',
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
