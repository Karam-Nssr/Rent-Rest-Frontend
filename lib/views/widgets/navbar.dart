import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/data/notifiers.dart';
import 'package:flutter/material.dart';

class Navbar extends StatelessWidget {
  const Navbar({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: selectedPageNotifier,
      builder: (context, selectedPage, child) {
        return NavigationBar(
          destinations: [
            NavigationDestination(icon: Icon(Icons.home_filled), label: 'Home'.tr()),
            NavigationDestination(
              icon: Icon(Icons.favorite_border),
              selectedIcon: Icon(Icons.favorite, color: Colors.red),
              label: 'My Listings'.tr(),
            ),
            NavigationDestination(icon: Icon(Icons.chat_rounded), label: 'Chat'.tr()),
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
