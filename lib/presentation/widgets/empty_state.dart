// EmptyState — reusable empty placeholder widget
// Last updated: 2025-07-10

import 'package:flutter/material.dart';
import 'package:matchinetest/core/theme.dart';

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 70),
      child: Column(
        children: [
          Icon(icon, size: 42, color: const Color(0xffa6b5af)),
          const SizedBox(height: 15),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: kTextDim)),
        ],
      ),
    );
  }
}
