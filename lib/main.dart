import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:rent_rest/api/firebase_api.dart';
import 'package:rent_rest/data/constants.dart';
import 'package:rent_rest/data/notifiers.dart';
import 'package:rent_rest/services/local_notification_service.dart';
import 'package:rent_rest/views/pages/owner_home_page.dart';
import 'package:flutter/material.dart';
import 'package:rent_rest/views/pages/welcome_page.dart';
import 'package:rent_rest/views/widget_tree.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import '../../data/base_url.dart';
import 'bloc/book/booking_bloc.dart';
import 'data/dio_helper.dart';
import 'firebase_options.dart';

void main() async {
  DioHelper.init();
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  LocalNotificationService.init();
  await FirebaseApi().initNotifications();
  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()..add(AuthCheckStatus())),
        BlocProvider<BookingBloc>(
          create: (context) => BookingBloc(
            baseUrl: BaseUrl.base_url,
            authBloc: context.read<AuthBloc>(),
          ),
        ),

        BlocProvider(
          create: (context) {
            final authBloc = context.read<AuthBloc>();
            final authState = authBloc.state;
            if (authState is AuthAuthenticated) {
              String token = authState.token;
            }
            return BookingBloc(
              baseUrl: BaseUrl.base_url,
              authBloc: context.read<AuthBloc>(),
            );
          },
        ),
      ],
      child: MyApp(),
    ),
  );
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

  void initThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool(KConstants.themeModeKey) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: isDarkMode,
      builder: (context, isDark, _) {
        final baseTheme = isDark ? ThemeData.dark() : ThemeData.light();

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: baseTheme.copyWith(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: isDark ? Brightness.dark : Brightness.light,
            ),
            scaffoldBackgroundColor: isDark
                ? const Color(0xFF121212)
                : Colors.white,
            cardColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            appBarTheme: AppBarTheme(
              backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.teal,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            textTheme: Theme.of(context).textTheme.apply(
              bodyColor: isDark ? Colors.white : Colors.black,
              displayColor: isDark ? Colors.white : Colors.black,
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: isDark ? Colors.tealAccent : Colors.teal,
                foregroundColor: isDark ? Colors.black : Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthLoading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }
              if (state is AuthAuthenticated) {
                return const WidgetTree();
              }
              return const WelcomePage();
            },
          ),
        );
      },
    );
  }
}
