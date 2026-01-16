import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/book/booking_bloc.dart';
import 'package:rent_rest/bloc/book/booking_event.dart';
import 'package:rent_rest/bloc/book/booking_state.dart';
import 'package:rent_rest/data/load_user_id.dart';
import 'package:rent_rest/models/profile_model.dart';
import 'package:rent_rest/services/fetch_user_profile.dart';
import 'package:rent_rest/utils/token_loader.dart';
import 'package:rent_rest/views/widgets/booking_result_dialog.dart';
import 'package:rent_rest/views/widgets/booking_step_dates.dart';
import 'package:rent_rest/views/widgets/booking_step_payment.dart';
import 'package:rent_rest/views/widgets/booking_step_personal_info.dart';

class BookingFlowDialog extends StatefulWidget {
  final int apartmentId;
  final String price;

  const BookingFlowDialog({
    Key? key,
    required this.apartmentId,
    required this.price,
  }) : super(key: key);

  @override
  State<BookingFlowDialog> createState() => _BookingFlowDialogState();
}

class _BookingFlowDialogState extends State<BookingFlowDialog> {
  int step = 0;
  bool profileFilled = false;
  bool periodFilled = false;
  String selectedPayment = "Cash";
  DateTimeRange? selectedDates;
  ProfileModel? profile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final token = await loadToken();
    final userId = await loadUserId();
    if (token == null || userId == null) return;
    final fetched = await fetchUserProfile(userId, token);
    setState(() => profile = fetched);
  }

  Widget _buildStepIndicator() {
    final steps = [
      {"label": "Personal", "icon": Icons.person},
      {"label": "Period", "icon": Icons.date_range},
      {"label": "Payment", "icon": Icons.payment},
    ];

    return Row(
      children: List.generate(steps.length, (i) {
        final active = i == step;
        final enabled =
            (i == 0) || (i == 1 && profileFilled) || (i == 2 && periodFilled);

        return Expanded(
          child: Column(
            children: [
              GestureDetector(
                onTap: enabled ? () => setState(() => step = i) : null,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: active
                      ? Colors.blue
                      : enabled
                      ? Colors.grey.shade400
                      : Colors.grey.shade200,
                  child: Icon(
                    steps[i]["icon"] as IconData,
                    color: active ? Colors.white : Colors.black,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                steps[i]["label"] as String,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: enabled ? Colors.black : Colors.grey,
                ),
              ),

              if (i < steps.length - 1)
                Container(
                  height: 1,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  color: Colors.grey.shade300,
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStepContent() {
    final pricePerDay = double.tryParse(widget.price) ?? 0;

    final days = selectedDates == null
        ? 0
        : selectedDates!.end.difference(selectedDates!.start).inDays;

    double originalTotal = pricePerDay * days;

    double discountPercent = 0;
    if (days >= 365) {
      discountPercent = 25;
    } else if (days >= 30) {
      discountPercent = 10;
    }

    double discountAmount = originalTotal * (discountPercent / 100);
    double finalTotal = originalTotal - discountAmount;

    switch (step) {
      case 0:
        return BookingStepPersonalInfo(
          profile: profile!,
          onNext: (isValid) => setState(() => profileFilled = isValid),
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingStepDates(
              onDatesSelected: (start, end, days) {
                setState(() {
                  selectedDates = DateTimeRange(start: start, end: end);
                  periodFilled = true;
                });
              },
            ),
            const SizedBox(height: 12),
            if (selectedDates != null) ...[
              Text(
                "🗓 From: ${DateFormat.yMMMd().format(selectedDates!.start)}",
                style: TextStyle(fontSize: 16),
              ),
              Text(
                "🗓 To: ${DateFormat.yMMMd().format(selectedDates!.end)}",
                style: TextStyle(fontSize: 16),
              ),
              Text(
                "📆 Duration: ${selectedDates!.end.difference(selectedDates!.start).inDays} days",
                style: TextStyle(fontSize: 16),
              ),
            ],
          ],
        );
      case 2:
        return BookingStepPayment(
          selectedPayment: selectedPayment,
          onChanged: (method) => setState(() => selectedPayment = method),

          originalTotal: originalTotal,
          discountPercent: discountPercent,
          discountAmount: discountAmount,
          finalTotal: finalTotal,
          days: days,
        );

      default:
        return const SizedBox();
    }
  }

  Widget _buildBottomBar() {
    final pricePerDay = double.tryParse(widget.price) ?? 0;

    final days = selectedDates == null
        ? 0
        : selectedDates!.end.difference(selectedDates!.start).inDays;

    double originalTotal = pricePerDay * days;

    double discountPercent = 0;
    if (days >= 365) {
      discountPercent = 25;
    } else if (days >= 30) {
      discountPercent = 10;
    }

    double discountAmount = originalTotal * (discountPercent / 100);
    double finalTotal = originalTotal - discountAmount;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // LEFT SIDE: PRICE DISPLAY
          Expanded(
            child: step == 2
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (days > 0) ...[
                        Text(
                          "Original: \$${originalTotal.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (discountPercent > 0)
                          Text(
                            "Discount (${discountPercent.toStringAsFixed(0)}%): -\$${discountAmount.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                      Text(
                        "Final: \$${finalTotal.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  )
                : Text(
                    "💵 Total: \$${originalTotal.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
          ),

          const SizedBox(width: 12),

          // RIGHT SIDE: BUTTONS
          Wrap(
            spacing: 8,
            children: [
              if (step > 0)
                TextButton(
                  onPressed: () => setState(() => step--),
                  child: const Text("Back"),
                ),
              if (step == 0)
                ElevatedButton(
                  onPressed: profileFilled
                      ? () => setState(() => step = 1)
                      : null,
                  child: const Text("Next"),
                ),
              if (step == 1)
                ElevatedButton(
                  onPressed: periodFilled
                      ? () => setState(() => step = 2)
                      : null,
                  child: const Text("Next"),
                ),
              if (step == 2)
                ElevatedButton(
                  onPressed: selectedDates == null
                      ? null
                      : () {
                          final start = selectedDates!.start
                              .toIso8601String()
                              .split("T")[0];
                          final end = selectedDates!.end
                              .toIso8601String()
                              .split("T")[0];

                          context.read<BookingBloc>().add(
                            LoadApartmentBookings(widget.apartmentId),
                          );

                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (loadingDialogContext) {
                              return BlocListener<BookingBloc, BookingState>(
                                listener: (listenerContext, state) {
                                  if (state is BookingFailure) {
                                    Navigator.pop(loadingDialogContext);
                                    showBookingResultDialog(
                                      context,
                                      title: "Booking Failed".tr(),
                                      message: state.error,
                                      success: false,
                                    );
                                  }

                                  if (state is BookingSuccess) {
                                    Navigator.pop(loadingDialogContext);
                                    showBookingResultDialog(
                                      context,
                                      title: "Booking Confirmed".tr(),
                                      message: state.message,
                                      success: true,
                                    );
                                  }

                                  if (state is BookingLoaded) {
                                    listenerContext.read<BookingBloc>().add(
                                      CreateBooking(
                                        apartmentId: widget.apartmentId,
                                        startDate: start,
                                        endDate: end,
                                        paymentMethod: selectedPayment,
                                      ),
                                    );
                                  }
                                },
                                child: const Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            },
                          );
                        },
                  child: const Text("Confirm"),
                ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      titlePadding: const EdgeInsets.all(16),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      title: _buildStepIndicator(),
      content: SizedBox(
        width: 360,
        height: 340,
        child: profile == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(child: _buildStepContent()),
      ),
      actions: [_buildBottomBar()],
    );
  }
}
