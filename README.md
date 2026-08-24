# matchinetest

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:


For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
# TradeDesk

A Flutter trading dashboard assignment with a local mock market feed.

## Run

```bash
flutter pub get
flutter run
```

No backend or credentials are required. Prices are generated locally every 900ms and shared by the overview, watchlists, order ticket, and holdings views.

## Included

- Live overview for all 10 required NSE instruments
- Multiple persisted watchlists with create, rename, add, reorder-by-list interaction, and swipe-to-remove
- Buy and sell ticket with live LTP, quantity validation, balance and holding checks
- Persisted holdings, wallet balance, and order execution confirmation
- Live portfolio P&L with sorting by P&L, symbol, or current value

State is stored locally with `shared_preferences`, so watchlists, holdings, and wallet balance survive app restarts.
