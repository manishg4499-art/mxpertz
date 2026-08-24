// ticket_screen.dart — Feature 3: Buy/Sell order form with live LTP
//
// Architecture:
//   _TicketFormCubit  — scoped cubit for side selection + inline error
//   _LiveLtpCard      — isolated BlocBuilder<SymbolCubit>, only this rebuilds on ticks
//   _OrderValueRow    — isolated BlocBuilder<SymbolCubit> for estimated value
//   _TicketBody       — StatefulWidget only to own TextEditingController lifetime
//
// Zero setState anywhere in this file.
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/market/market_cubit.dart';
import 'package:matchinetest/blocs/market/market_state.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_cubit.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_state.dart';
import 'package:matchinetest/core/theme.dart';
import 'package:matchinetest/presentation/screens/confirmation_screen.dart';

// ── Local form state ──────────────────────────────────────────────────────────

class _TicketFormState {
  const _TicketFormState({this.side = 'BUY', this.error});

  final String side;
  final String? error;

  _TicketFormState copyWith({
    String? side,
    String? error,
    bool clearError = false,
  }) {
    return _TicketFormState(
      side: side ?? this.side,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// Cubit that owns only the form's side toggle and inline validation error.
// Replaces every setState call the old TicketScreen had.
class _TicketFormCubit extends Cubit<_TicketFormState> {
  _TicketFormCubit(String initialSide)
      : super(_TicketFormState(side: initialSide));

  void setSide(String side) => emit(state.copyWith(side: side, clearError: true));
  void setError(String msg) => emit(state.copyWith(error: msg));
  void clearError() => emit(state.copyWith(clearError: true));
}

// ── Public entry point ────────────────────────────────────────────────────────

class TicketScreen extends StatelessWidget {
  const TicketScreen({
    super.key,
    required this.portfolioCubit,
    required this.symbol,
    this.initialSide = 'BUY',
  });

  final PortfolioCubit portfolioCubit;
  final String symbol;
  final String initialSide;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // Re-provide portfolio cubit so descendants can read it
        BlocProvider.value(value: portfolioCubit),
        // Form cubit is scoped to this screen only
        BlocProvider(create: (_) => _TicketFormCubit(initialSide)),
      ],
      child: _TicketBody(symbol: symbol),
    );
  }
}

// ── Body — StatefulWidget only to own the TextEditingController ───────────────

class _TicketBody extends StatefulWidget {
  const _TicketBody({required this.symbol});

  final String symbol;

  @override
  State<_TicketBody> createState() => _TicketBodyState();
}

class _TicketBodyState extends State<_TicketBody> {
  // Controller lives in State so it is never recreated on rebuilds
  final _qtyCtrl = TextEditingController();

  @override
  void dispose() {
    _qtyCtrl.dispose();
    super.dispose();
  }

  // Called when the user taps the submit button.
  // Reads the current live price at the exact moment of submission.
  void _submit(BuildContext context, String side) {
    final formCubit = context.read<_TicketFormCubit>();
    final parsed = double.tryParse(_qtyCtrl.text);

    if (parsed == null || parsed <= 0 || !parsed.isFinite) {
      formCubit.setError('Enter a valid quantity greater than zero');
      return;
    }

    // Capture execution price at submit time — not at render time
    final execPrice =
        context.read<MarketCubit>().currentPrice(widget.symbol);

    final error = context
        .read<PortfolioCubit>()
        .placeOrder(widget.symbol, side, parsed);

    if (error != null) {
      formCubit.setError(error);
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ConfirmationScreen(
          symbol: widget.symbol,
          side: side,
          quantity: parsed,
          price: execPrice,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Place order',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocBuilder<_TicketFormCubit, _TicketFormState>(
        builder: (context, formState) {
          return BlocBuilder<PortfolioCubit, PortfolioState>(
            // Only rebuild when balance or this symbol's holding changes
            buildWhen: (prev, curr) =>
                prev.balance != curr.balance ||
                prev.holdings[widget.symbol] != curr.holdings[widget.symbol],
            builder: (context, portfolioState) {
              final held =
                  portfolioState.holdings[widget.symbol]?.quantity ?? 0.0;

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Symbol header
                  Text(
                    widget.symbol,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'NSE • Equity',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 24),

                  // Live LTP — only this widget rebuilds on price ticks
                  _LiveLtpCard(symbol: widget.symbol),
                  const SizedBox(height: 25),

                  // Buy / Sell toggle
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'BUY',
                        label: Text('Buy'),
                        icon: Icon(Icons.add),
                      ),
                      ButtonSegment(
                        value: 'SELL',
                        label: Text('Sell'),
                        icon: Icon(Icons.remove),
                      ),
                    ],
                    selected: {formState.side},
                    onSelectionChanged: (v) =>
                        context.read<_TicketFormCubit>().setSide(v.first),
                  ),
                  const SizedBox(height: 20),

                  // Quantity input — controller survives rebuilds in State
                  TextField(
                    controller: _qtyCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) =>
                        context.read<_TicketFormCubit>().clearError(),
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      hintText: 'Enter shares',
                      errorText: formState.error,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Available balance
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Available balance'),
                      Text(
                        '₹${portfolioState.balance.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  if (formState.side == 'SELL')
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        'Available to sell: ${held.toStringAsFixed(2)}',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  const SizedBox(height: 18),

                  // Estimated order value — isolated BlocBuilder for live price
                  _OrderValueRow(
                    symbol: widget.symbol,
                    qtyCtrl: _qtyCtrl,
                  ),
                  const SizedBox(height: 28),

                  // Submit button
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: () => _submit(context, formState.side),
                      child: Text('${formState.side} ${widget.symbol}'),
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

// ── Isolated live LTP card ────────────────────────────────────────────────────
// Only this widget rebuilds when the symbol's price ticks.

class _LiveLtpCard extends StatelessWidget {
  const _LiveLtpCard({required this.symbol});

  final String symbol;

  @override
  Widget build(BuildContext context) {
    final symbolCubit = context.read<MarketCubit>().forSymbol(symbol);

    return BlocBuilder<SymbolCubit, SymbolPriceState>(
      bloc: symbolCubit,
      builder: (_, state) {
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: kCard,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Live LTP',
                style: TextStyle(color: Color(0xff537067)),
              ),
              Text(
                '₹${state.price.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Estimated order value row ─────────────────────────────────────────────────
// Subscribes to the symbol's live price so the value updates as price ticks.

class _OrderValueRow extends StatelessWidget {
  const _OrderValueRow({
    required this.symbol,
    required this.qtyCtrl,
  });

  final String symbol;
  final TextEditingController qtyCtrl;

  @override
  Widget build(BuildContext context) {
    final symbolCubit = context.read<MarketCubit>().forSymbol(symbol);

    return BlocBuilder<SymbolCubit, SymbolPriceState>(
      bloc: symbolCubit,
      builder: (_, state) {
        final qty = double.tryParse(qtyCtrl.text) ?? 0;
        final orderValue = qty * state.price;

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: kBorder),
              bottom: BorderSide(color: kBorder),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Estimated order value',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                '₹${orderValue.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
