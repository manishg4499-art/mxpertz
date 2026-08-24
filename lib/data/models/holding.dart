// Holding model — represents a stock position in the portfolio
// Last updated: 2025-07-10

class Holding {
  Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePrice,
  });

  final String symbol;
  double quantity;
  double averagePrice;

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'quantity': quantity,
        'averagePrice': averagePrice,
      };

  factory Holding.fromJson(Map<String, dynamic> json) => Holding(
        symbol: json['symbol'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        averagePrice: (json['averagePrice'] as num).toDouble(),
      );
}
