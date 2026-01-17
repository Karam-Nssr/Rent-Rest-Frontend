import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/data/notifiers.dart';
import 'package:flutter/material.dart';

class LandlordNavbar extends StatelessWidget {
  const LandlordNavbar({super.key});
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: selectedPageNotifier,
      builder: (context, selectedPage, child) {
        final _ = context.locale;
        return NavigationBar(
          destinations: [
            NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'.tr()),
            NavigationDestination(icon: Icon(Icons.chat_rounded), label: 'Chat'.tr()),
            NavigationDestination(icon: Icon(Icons.book), label: "Bookings".tr()),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profile'.tr()),
          ],
          onDestinationSelected: (int value) {
            selectedPageNotifier.value = value;
          },
          selectedIndex: selectedPage,
        );
      },
    );
  }
}
