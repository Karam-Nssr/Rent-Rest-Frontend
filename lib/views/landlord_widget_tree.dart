import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/views/pages/landlord_booking_page.dart';
import 'package:rent_rest/views/pages/landlord_chats_page.dart';
import 'package:rent_rest/views/pages/owner_home_page.dart';
import 'package:rent_rest/views/pages/profile_page.dart';
import 'package:rent_rest/views/widgets/drawer.dart';
import 'package:rent_rest/views/widgets/landlord_navbar.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/constants.dart';
import '../data/dio_helper.dart';
import '../data/notifiers.dart';

List<Widget>landlord_pages=[
  OwnerHomePage(),
  LandlordChatsPage(),
  LandlordBookingsPage(),
  ProfilePage(),
];

class LandlordWidgetTree extends StatelessWidget {
  const LandlordWidgetTree({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rent & Rest'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              isDarkMode.value = !isDarkMode.value;
              final SharedPreferences prefs = await SharedPreferences.getInstance();
              await prefs.setBool(KConstants.themeModeKey, isDarkMode.value);
            },
            icon: ValueListenableBuilder(
              valueListenable: isDarkMode,
              builder: (context, isDark, child) {
                return Icon(isDark ? Icons.light_mode_sharp : Icons.dark_mode_sharp);
              },
            ),
          ),
          IconButton(
            onPressed: () {
              if (context.locale.languageCode == 'en') {
                context.setLocale(const Locale('ar'));
                DioHelper.setLanguage('ar');
              } else {
                context.setLocale(const Locale('en'));
                DioHelper.setLanguage('en');
              }
            },
            icon: const Icon(Icons.language),
          )

        ],
        backgroundColor: Colors.teal,
      ),
      body: ValueListenableBuilder<int>(
        valueListenable: selectedPageNotifier,
        builder: (context, selectedPage, child) {
          return landlord_pages[selectedPage];
        },
      ),
      drawer: const AppDrawer(),
      bottomNavigationBar: const LandlordNavbar(),
    );
  }
}
