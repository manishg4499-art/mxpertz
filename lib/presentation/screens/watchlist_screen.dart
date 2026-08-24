// watchlist_screen.dart — Feature 1: Multiple watchlists with drag-reorder
// Driven entirely by BlocBuilder<WatchlistCubit>.
// No setState. No store reference.
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:matchinetest/blocs/portfolio/portfolio_cubit.dart';
import 'package:matchinetest/blocs/watchlist/watchlist_cubit.dart';
import 'package:matchinetest/blocs/watchlist/watchlist_state.dart';
import 'package:matchinetest/core/constants.dart';
import 'package:matchinetest/core/theme.dart';
import 'package:matchinetest/presentation/screens/ticket_screen.dart';
import 'package:matchinetest/presentation/widgets/empty_state.dart';
import 'package:matchinetest/presentation/widgets/price_tile.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  // ── Dialogs ────────────────────────────────────────────────────────────────

  void _showNameDialog(BuildContext context, {String? oldName}) {
    final ctrl = TextEditingController(text: oldName ?? '');
    final cubit = context.read<WatchlistCubit>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(oldName == null ? 'New watchlist' : 'Rename watchlist'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Watchlist name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final name = ctrl.text.trim();
              if (name.isEmpty) return;
              if (oldName == null) {
                cubit.addWatchlist(name);
              } else {
                cubit.renameWatchlist(oldName, name);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String name) {
    final cubit = context.read<WatchlistCubit>();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete watchlist'),
        content: Text('Delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kRed),
            onPressed: () {
              cubit.deleteWatchlist(name);
              Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showAddStock(BuildContext context, WatchlistState state) {
    final cubit = context.read<WatchlistCubit>();
    final current = state.selectedItems;
    final available =
        kStocks.keys.where((s) => !current.contains(s)).toList();

    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          shrinkWrap: true,
          children: [
            const Text(
              'Add instrument',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (available.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'All stocks are already in this watchlist.',
                  style: TextStyle(color: kTextDim),
                ),
              )
            else
              ...available.map(
                (symbol) => ListTile(
                  title: Text(symbol),
                  trailing: const Icon(Icons.add),
                  onTap: () {
                    cubit.updateItems([...current, symbol]);
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WatchlistCubit, WatchlistState>(
      builder: (context, state) {
        final cubit = context.read<WatchlistCubit>();
        final portfolioCubit = context.read<PortfolioCubit>();
        final list = state.selectedItems;

        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Watchlists',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      IconButton(
                        onPressed: () => _showNameDialog(context),
                        icon: const Icon(Icons.add_circle_outline),
                        tooltip: 'Create watchlist',
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),

                  // Horizontal watchlist tab chips
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: state.watchlists.keys.map((name) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(name),
                            selected: name == state.selectedName,
                            onSelected: (_) => cubit.selectWatchlist(name),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Toolbar: count + rename / add / delete
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${list.length} instrument'
                        '${list.length == 1 ? '' : 's'}',
                        style: const TextStyle(color: kTextDim),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => _showNameDialog(
                              context,
                              oldName: state.selectedName,
                            ),
                            icon: const Icon(Icons.edit_outlined),
                            tooltip: 'Rename',
                          ),
                          IconButton(
                            onPressed: () => _showAddStock(context, state),
                            icon: const Icon(Icons.add),
                            tooltip: 'Add stock',
                          ),
                          if (state.watchlists.length > 1)
                            IconButton(
                              onPressed: () => _showDeleteDialog(
                                context,
                                state.selectedName,
                              ),
                              icon: const Icon(Icons.delete_outline),
                              tooltip: 'Delete watchlist',
                              color: kRed,
                            ),
                        ],
                      ),
                    ],
                  ),
                ]),
              ),
            ),

            // Empty state or reorderable stock list
            if (list.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(
                  icon: Icons.visibility_outlined,
                  title: 'This watchlist is empty',
                  subtitle: 'Add instruments to start tracking',
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverReorderableList(
                  itemCount: list.length,
                  onReorder: (oldIndex, newIndex) {
                    final updated = [...list];
                    if (newIndex > oldIndex) newIndex--;
                    final item = updated.removeAt(oldIndex);
                    updated.insert(newIndex, item);
                    cubit.updateItems(updated);
                  },
                  itemBuilder: (_, index) {
                    final symbol = list[index];
                    return ReorderableDelayedDragStartListener(
                      key: ValueKey(
                        '${state.selectedName}_${symbol}_$index',
                      ),
                      index: index,
                      child: Dismissible(
                        key: ValueKey(
                          'dismiss_${state.selectedName}_$symbol',
                        ),
                        background: Container(
                          color: const Color(0xffffe7e7),
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 22),
                          child: const Icon(
                            Icons.delete_outline,
                            color: kRed,
                          ),
                        ),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) {
                          final updated = [...list]..removeAt(index);
                          cubit.updateItems(updated);
                        },
                        child: PriceTile(
                          key: ValueKey('tile_$symbol'),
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
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}
