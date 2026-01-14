import 'package:rent_rest/data/constants.dart';
import 'package:rent_rest/data/notifiers.dart';
import 'package:rent_rest/views/landlord_widget_tree.dart';
import 'package:rent_rest/views/pages/waiting_page.dart';
import 'package:rent_rest/views/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/auth/auth_bloc.dart';
import 'bloc/auth/auth_event.dart';
import 'bloc/auth/auth_state.dart';
import 'package:rent_rest/views/widget_tree.dart';
import '../../data/base_url.dart';
import 'bloc/book/booking_bloc.dart';
import 'data/dio_helper.dart';
import 'bloc/auth/profile_repository.dart';
import 'bloc/auth/auth_repository.dart';

import 'package:easy_localization/easy_localization.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  DioHelper.init();

  final profileRepo = ProfileRepository();
  final authRepo = AuthRepository();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('ar')],
      path: 'assets/translations', // <-- translation folder
      fallbackLocale: const Locale('en'),
      child: MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(
            create: (_) => AuthBloc(
              profileRepo: profileRepo,
              authRepo: authRepo,
            )..add(AuthCheckStatus()),
          ),
          BlocProvider<BookingBloc>(
            create: (context) => BookingBloc(
              baseUrl: BaseUrl.base_url,
              authBloc: context.read<AuthBloc>(),
            ),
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

          //home: const OwnerHomePage(),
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
