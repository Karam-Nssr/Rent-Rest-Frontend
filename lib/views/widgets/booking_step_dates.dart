import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class BookingStepDates extends StatelessWidget {
  final Function(DateTimeRange) onDatesSelected;

  const BookingStepDates({required this.onDatesSelected});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.calendar_today),
      label: Text("Select Rental Period".tr()),
      onPressed: () async {
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime.now(),
          lastDate: DateTime(2100),
        );
        
        if (picked != null) {
          onDatesSelected(picked);
        }
      },
    );
  }
}
