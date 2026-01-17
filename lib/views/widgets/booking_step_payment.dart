import 'package:flutter/material.dart';

class BookingStepPayment extends StatelessWidget {
  final String selectedPayment;
  final ValueChanged<String> onChanged;

  final double originalTotal;
  final double discountPercent;
  final double discountAmount;
  final double finalTotal;
  final int days;

  const BookingStepPayment({
    super.key,
    required this.selectedPayment,
    required this.onChanged,
    required this.originalTotal,
    required this.discountPercent,
    required this.discountAmount,
    required this.finalTotal,
    required this.days,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (discountPercent > 0) ...[
          Row(
            children: [
              const Icon(Icons.price_change, size: 20, color: Colors.grey),
              const SizedBox(width: 6),
              Text(
                "Original: \$${originalTotal.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                  decoration: TextDecoration.lineThrough,
                ),
              ),
            ],
          ),
          Row(
            children: [
              const Icon(Icons.local_offer, size: 20, color: Colors.green),
              const SizedBox(width: 6),
              Text(
                "Discount (${discountPercent.toStringAsFixed(0)}%): -\$${discountAmount.toStringAsFixed(2)}",
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Colors.green,
                ),
              ),
            ],
          ),
        ] else ...[
          Column(
            children: [
              const SizedBox(width: 6),
              const Text(
                "💡 10% off for 30+ days",
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
              const Text(
                "💡 25% off for 1+ year",
                style: TextStyle(fontSize: 16, color: Colors.blueGrey),
              ),
            ],
          ),
        ],

        const SizedBox(height: 8),

        Row(
          children: [
            const Icon(Icons.attach_money, size: 22, color: Colors.black87),
            const SizedBox(width: 6),
            Text(
              "Final: \$${finalTotal.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
