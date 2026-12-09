// main.dart — app entry point
// Provides all Cubits at the root via MultiBlocProvider.
// No setState anywhere in this file.
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/market/market_cubit.dart';
import 'package:matchinetest/blocs/nav/nav_cubit.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_cubit.dart';
import 'package:matchinetest/blocs/watchlist/watchlist_cubit.dart';
import 'package:matchinetest/core/theme.dart';
import 'package:matchinetest/presentation/screens/home_screen.dart';

void main() => runApp(const TradeDeskApp());


class TradeDeskApp extends StatelessWidget {
  const TradeDeskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // MarketCubit starts the feed and owns and one SymbolCubit per stock
        BlocProvider(create: (_) => MarketCubit()),

        // WatchlistCubit loads persisted watchlists on creation
        BlocProvider(create: (_) => WatchlistCubit()..load()),

        // PortfolioCubit loads persisted holdings + balance on creation
        BlocProvider(create: (_) => PortfolioCubit()..load()),

        // NavCubit drives the bottom navigation tab
        BlocProvider(create: (_) => NavCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'TradeDesk',
        theme: buildTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
