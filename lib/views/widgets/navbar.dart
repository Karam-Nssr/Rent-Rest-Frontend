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
        final _ = context.locale;
        return NavigationBar(
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_filled),
              label: 'Home'.tr(),
            ),
            NavigationDestination(
              icon: const Icon(Icons.favorite_border),
              selectedIcon: const Icon(Icons.favorite, color: Colors.red),
              label: 'My Listings'.tr(),
            ),
            NavigationDestination(
              icon: const Icon(Icons.chat_rounded),
              label: 'Chat'.tr(),
            ),
            NavigationDestination(
              icon: const Icon(Icons.person),
              label: 'Profile'.tr(),
            ),
          ],
          selectedIndex: selectedPage,
          onDestinationSelected: (value) {
            selectedPageNotifier.value = value;
          },
        );
      },
    );

  }
}
