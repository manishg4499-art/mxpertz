// ConfirmationScreen — shown after a successful order execution
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:matchinetest/core/theme.dart';

class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({
    super.key,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.price,
  });

  final String symbol;
  final String side;
  final double quantity;
  final double price;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: kCard,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: kGreen, size: 42),
              ),
              const SizedBox(height: 24),
              const Text(
                'Order executed',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                '$side ${quantity.toStringAsFixed(2)} $symbol at ₹${price.toStringAsFixed(2)}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: kTextDim),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  child: const Text('Back to portfolio'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
