import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import '../../../bloc/navigation/navigation_bloc.dart';
import '../../../bloc/navigation/navigation_event.dart';
import '../../../bloc/navigation/navigation_state.dart';
import '../../bloc/login/login_bloc.dart';
import 'login_page.dart';
import 'register_page.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<NavigationBloc, NavigationState>(
      listener: (context, state) {
        if (state is NavigateToRegister) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RegisterPage()),
          );
        }
        if (state is NavigateToLogin) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (_) => LoginBloc(),
                child: LoginPage(),
              ),
            ),
          );

        }
      },
      child: Scaffold(
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Lottie.asset('assets/lotties/Home 3d illustration.json'),
                  FittedBox(
                    child: Text(
                      'Rent&Rest',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 50.0,
                        letterSpacing: 25.0,
                      ),
                    ),
                  ),
                  SizedBox(height: 20.0),
                  FilledButton(
                    onPressed: () {
                      context.read<NavigationBloc>().add(GoToRegisterEvent());
                    },
                    style: FilledButton.styleFrom(minimumSize: Size(double.infinity, 40.0)),
                    child: Text('Get Started'),
                  ),
                  TextButton(
                    onPressed: () {
                      context.read<NavigationBloc>().add(GoToLoginEvent());
                    },
                    style: FilledButton.styleFrom(minimumSize: Size(double.infinity, 40.0)),
                    child: Text('Login'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
