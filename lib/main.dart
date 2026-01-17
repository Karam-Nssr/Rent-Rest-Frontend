import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'package:rent_rest/api/firebase_api.dart';
import 'package:rent_rest/services/local_notification_service.dart';

import 'data/constants.dart';
import 'data/notifiers.dart';
import 'data/base_url.dart';
import 'data/dio_helper.dart';
import 'data/app_config_.dart';

import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'bloc/auth/auth_repository.dart';
import 'bloc/auth/profile_repository.dart';
import 'bloc/book/booking_bloc.dart';

import 'views/widget_tree.dart';
import 'views/landlord_widget_tree.dart';
import 'views/pages/welcome_page.dart';
import 'views/pages/waiting_page.dart';
import 'views/pages/listing_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  DioHelper.init();

  if (AppConfig.enableFirebaseNotifications) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    FirebaseMessaging.onBackgroundMessage(handleBackgroundMessage);

    await LocalNotificationService.init();
    await FirebaseApi().initNotifications();
    await FirebaseMessaging.instance.requestPermission();
  }

  final profileRepo = ProfileRepository();
  final authRepo = AuthRepository();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) =>
                AuthBloc(profileRepo: profileRepo, authRepo: authRepo)
                  ..add(AuthCheckStatus()),
          ),

          BlocProvider(
            create: (_) =>
                AuthBloc(profileRepo: profileRepo, authRepo: authRepo)
                  ..add(AuthCheckStatus()),
          ),
          BlocProvider<BookingBloc>(
            create: (context) => BookingBloc(baseUrl: BaseUrl.base_url),
          ),

          BlocProvider(
            create: (context) {
              final authBloc = context.read<AuthBloc>();
              final authState = authBloc.state;
              if (authState is AuthAuthenticated) {
                String token = authState.token;
              }
              return BookingBloc(baseUrl: BaseUrl.base_url);
            },
          ),
        ],
        child: const MyApp(),
      ),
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
    super.initState();
    initThemeMode();

    FirebaseMessaging.onMessage.listen((message) {
      LocalNotificationService.showNotification(message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => BookingsPage()),
      );
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message != null) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => BookingsPage()),
        );
      }
    });

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) {
      sendTokenToBackend(newToken);
    });
  }

  void initThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool(KConstants.themeModeKey) ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isDarkMode,
      builder: (context, isDark, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: context.locale,
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: isDark ? Brightness.dark : Brightness.light,
            ),
          ),
          home: BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthLoading) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (state is AuthPending) {
                return const WaitingPage();
              }

              if (state is AuthTenantAuthenticated) {
                return const WidgetTree();
              }

              if (state is AuthLandlordAuthenticated) {
                return const LandlordWidgetTree();
              }

              return const WelcomePage();
            },
          ),
        );
      },
    );
  }
}
