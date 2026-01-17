import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/views/widgets/booking_flow_dialog.dart';
class ApartmentBookPopup extends StatelessWidget {
  final int apartmentId;
  final String price;
  final bool isOwner;

  const ApartmentBookPopup({
    Key? key,
    required this.apartmentId,
    required this.price,
    this.isOwner = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return isOwner
        ? const SizedBox()
        : Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 24),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.yellow[700],
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              onPressed: () => showDialog(
                context: context,
                builder: (_) => BookingFlowDialog(
                  apartmentId: apartmentId,
                  price: price,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Rent Now!!".tr(),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                  Text("\$$price / ${'day'.tr()}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.green)),
                ],
              ),
            ),
          );
  }
}