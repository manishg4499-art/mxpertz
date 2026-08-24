// price_tile.dart
// Live-updating price row driven by BlocBuilder<SymbolCubit>.
// Only this symbol's tile rebuilds when its price ticks.
// AnimationController drives the green/red flash — that is animation,
// not state management, so it stays in the widget layer.
// No setState anywhere in this file.
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/market/market_cubit.dart';
import 'package:matchinetest/blocs/market/market_state.dart';
import 'package:matchinetest/core/theme.dart';

class PriceTile extends StatefulWidget {
  const PriceTile({
    super.key,
    required this.symbol,
    this.onTap,
  });

  final String symbol;
  final VoidCallback? onTap;

  @override
  State<PriceTile> createState() => _PriceTileState();
}

// StatefulWidget only because AnimationController requires a TickerProvider.
// There is no setState call — all data comes from BlocBuilder.
class _PriceTileState extends State<PriceTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flashCtrl;
  late Animation<Color?> _flashAnim;

  @override
  void initState() {
    super.initState();
    _flashCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _flashAnim = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_flashCtrl);
  }

  @override
  void dispose() {
    _flashCtrl.dispose();
    super.dispose();
  }

  void _triggerFlash(bool isUp) {
    final flashColor =
        isUp ? kGreen.withAlpha(38) : kRed.withAlpha(38); // ~15% opacity
    _flashAnim = ColorTween(
      begin: flashColor,
      end: Colors.transparent,
    ).animate(_flashCtrl);
    _flashCtrl.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    // Look up the per-symbol cubit from the root MarketCubit
    final symbolCubit =
        context.read<MarketCubit>().forSymbol(widget.symbol);

    return BlocConsumer<SymbolCubit, SymbolPriceState>(
      bloc: symbolCubit,
      // Only trigger flash side-effect when price actually changes
      listenWhen: (prev, curr) => prev.price != curr.price,
      listener: (_, state) => _triggerFlash(state.isUp),
      // Only rebuild the visual row when price data changes
      buildWhen: (prev, curr) => prev != curr,
      builder: (_, state) {
        final color = state.isUp ? kGreen : kRed;

        return AnimatedBuilder(
          animation: _flashCtrl,
          builder: (_, child) => ColoredBox(
            color: _flashAnim.value ?? Colors.transparent,
            child: child,
          ),
          child: GestureDetector(
            onTap: widget.onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 13),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: kBorder)),
              ),
              child: Row(
                children: [
                  // Symbol avatar
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: const Color(0xffe8f0ed),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      widget.symbol.substring(0, 2),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: kPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Symbol name + exchange
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.symbol,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'NSE • Equity',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // LTP + change
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${state.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${state.change >= 0 ? '+' : ''}'
                        '${state.change.toStringAsFixed(2)}'
                        '  ${state.changePct >= 0 ? '+' : ''}'
                        '${state.changePct.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: color,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
