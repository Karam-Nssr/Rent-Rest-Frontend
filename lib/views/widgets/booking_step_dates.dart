import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class BookingStepDates extends StatefulWidget {
  final void Function(DateTime start, DateTime end, int days) onDatesSelected;

  const BookingStepDates({super.key, required this.onDatesSelected});

  @override
  State<BookingStepDates> createState() => _BookingStepDatesState();
}

class _BookingStepDatesState extends State<BookingStepDates> {
  DateTime? startDate;
  DateTime? endDate;

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 15000)),
    );

    if (picked != null) {
      setState(() {
        startDate = picked;

        // Reset end date if invalid
        if (endDate != null && endDate!.isBefore(startDate!)) {
          endDate = null;
        }
      });

      _notifyIfComplete();
    }
  }

  Future<void> _pickEndDate() async {
    if (startDate == null) {
      await _pickStartDate();
      if (startDate == null) return;
    }

    final minEndDate = startDate!.add(const Duration(days: 1));

    final picked = await showDatePicker(
      context: context,
      initialDate: endDate ?? minEndDate,
      firstDate: minEndDate,
      lastDate: DateTime.now().add(const Duration(days: 15000)),
    );

    if (picked != null) {
      setState(() => endDate = picked);
      _notifyIfComplete();
    }
  }

  void _notifyIfComplete() {
    if (startDate != null && endDate != null) {
      final days = endDate!.difference(startDate!).inDays;
      widget.onDatesSelected(startDate!, endDate!, days);
    }
  }

  Widget _dateBox({
    required String label,
    required String value,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade400, width: 1.2),
        ),
        child: Row(
          children: [
            Icon(icon, size: 22, color: Colors.blueGrey),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 17)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final startText = startDate == null
        ? "Tap to select"
        : DateFormat.yMMMd().format(startDate!);

    final endText = endDate == null
        ? "Tap to select"
        : DateFormat.yMMMd().format(endDate!);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _dateBox(
          label: "Start Date",
          value: startText,
          onTap: _pickStartDate,
          icon: Icons.calendar_today,
        ),
        const SizedBox(height: 16),
        _dateBox(
          label: "End Date",
          value: endText,
          onTap: _pickEndDate,
          icon: Icons.event,
        ),
      ],
    );
  }
}
