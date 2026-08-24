// HomeScreen — bottom nav shell
// Uses BlocBuilder<NavCubit> instead of setState for tab switching.
// No setState. No store reference.
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/nav/nav_cubit.dart';
import 'package:matchinetest/presentation/screens/holdings_screen.dart';
import 'package:matchinetest/presentation/screens/overview_screen.dart';
import 'package:matchinetest/presentation/screens/watchlist_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavCubit, int>(
      builder: (context, tab) {
        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.show_chart_rounded, color: Color(0xff11745b)),
                SizedBox(width: 9),
                Text(
                  'TradeDesk',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 18),
                child: Center(
                  child: Text(
                    'MARKET OPEN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ),
              ),
            ],
          ),
          // IndexedStack keeps all screens alive — prices never go stale
          body: IndexedStack(
            index: tab,
            children: const [
              OverviewScreen(),
              WatchlistScreen(),
              HoldingsScreen(),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: tab,
            onDestinationSelected: context.read<NavCubit>().goTo,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.grid_view_rounded),
                label: 'Overview',
              ),
              NavigationDestination(
                icon: Icon(Icons.visibility_outlined),
                label: 'Watchlists',
              ),
              NavigationDestination(
                icon: Icon(Icons.account_balance_wallet_outlined),
                label: 'Holdings',
              ),
            ],
          ),
        );
      },
    );
  }
}
