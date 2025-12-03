import 'package:rent_rest/data/constants.dart';
import 'package:rent_rest/data/notifiers.dart';
import 'package:rent_rest/views/pages/home_page.dart';
import 'package:rent_rest/views/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:rent_rest/views/widget_tree.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/dio_helper.dart';
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  DioHelper.init();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}




class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    initThemeMode();
    super.initState();
  }
  void initThemeMode()async{
    final SharedPreferences prefs=await SharedPreferences.getInstance();
    final bool? repeat=prefs.getBool(KConstants.themeModeKey);
    isDarkMode.value=repeat ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: isDarkMode,
        builder: (context, isDark, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: isDark ? Brightness.dark : Brightness.light,
            ),
            ),
            home: WelcomePage (),
          );
        }
    );
  }
}
