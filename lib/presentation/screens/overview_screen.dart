// overview_screen.dart — Feature 2: Live market overview
// Stateless. Each PriceTile subscribes to its own SymbolCubit.
// No setState. No store reference.
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_cubit.dart';
import 'package:matchinetest/core/constants.dart';
import 'package:matchinetest/core/theme.dart';
import 'package:matchinetest/presentation/screens/ticket_screen.dart';
import 'package:matchinetest/presentation/widgets/price_tile.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Read portfolio cubit once — passed down to TicketScreen
    final portfolioCubit = context.read<PortfolioCubit>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        const Text(
          'Market Overview',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            color: Color(0xff16231f),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Live prices · mock exchange feed',
          style: TextStyle(color: kTextDim),
        ),
        const SizedBox(height: 22),

        // Static index summary cards
        const Row(
          children: [
            _IndexCard(
              label: 'NIFTY 50',
              value: '22,488.65',
              change: '+0.72%',
            ),
            SizedBox(width: 10),
            _IndexCard(
              label: 'SENSEX',
              value: '74,221.38',
              change: '+0.61%',
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Section header with configurable tick rate label
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'All instruments',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            Text(
              'LIVE • ${kTickIntervalMs}ms',
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xff178161),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // One PriceTile per stock — each has its own BlocBuilder<SymbolCubit>
        ...kStocks.keys.map(
          (symbol) => PriceTile(
            key: ValueKey(symbol),
            symbol: symbol,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TicketScreen(
                  portfolioCubit: portfolioCubit,
                  symbol: symbol,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IndexCard extends StatelessWidget {
  const _IndexCard({
    required this.label,
    required this.value,
    required this.change,
  });

  final String label;
  final String value;
  final String change;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: kCard,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xff537067),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            Text(
              change,
              style: const TextStyle(
                color: kGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
