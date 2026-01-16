import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
void showBookingResultDialog(BuildContext context,
    {required String title, required String message, required bool success}) {
  showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => AlertDialog(
      title: Row(
        children: [
          Icon(success ? Icons.check_circle : Icons.error,
              color: success ? Colors.green : Colors.red),
          const SizedBox(width: 8),
          Text(title),
        ],
      ),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text("Close".tr()),
        ),
      ],
    ),
  );
}