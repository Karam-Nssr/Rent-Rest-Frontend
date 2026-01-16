import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class BookingStepPayment extends StatelessWidget {
  final String selectedPayment;
  final ValueChanged<String> onChanged;

  const BookingStepPayment({
    required this.selectedPayment,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      value: selectedPayment,
      decoration: InputDecoration(
        labelText: "Payment Method".tr(),
        border: const OutlineInputBorder(),
      ),
      items: ["Cash", "Cham Cash"].map((method) {
        return DropdownMenuItem(value: method, child: Text(method.tr()));
      }).toList(),
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}
