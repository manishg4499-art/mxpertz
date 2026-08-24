// Order model — immutable record of a placed trade
// Last updated: 2025-07-10

class Order {
  const Order({
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
    required this.time,
  });

  final String symbol;
  final String side; // 'BUY' | 'SELL'
  final double quantity;
  final double price;
  final DateTime time;

  Map<String, dynamic> toJson() => {
        'symbol': symbol,
        'side': side,
        'quantity': quantity,
        'price': price,
        'time': time.toIso8601String(),
      };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        symbol: json['symbol'] as String,
        side: json['side'] as String,
        quantity: (json['quantity'] as num).toDouble(),
        price: (json['price'] as num).toDouble(),
        time: DateTime.parse(json['time'] as String),
      );
}
