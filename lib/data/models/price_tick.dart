// PriceTick — emitted by the market feed for a single symbol
// Last updated: 2025-07-10

class PriceTick {
  const PriceTick({
    required this.symbol,
    required this.price,
    required this.change,
    required this.isUp,
  });

  final String symbol;
  final double price;
  final double change; // absolute change from open
  final bool isUp;

  double changePercent(double openPrice) =>
      openPrice == 0 ? 0 : (change / openPrice) * 100;
}
