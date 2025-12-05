import 'package:rent_rest/views/pages/login_page.dart';
<<<<<<< HEAD
=======
import 'package:rent_rest/views/pages/register_page.dart';
>>>>>>> fdac90ac6798c8ea687fea0e4fc2da7236a8de6c
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                SizedBox(height: 20.0,),
                FilledButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) {
<<<<<<< HEAD
                          return LoginPage(title: 'Register');
=======
                          return RegisterPage();
>>>>>>> fdac90ac6798c8ea687fea0e4fc2da7236a8de6c
                        },
                        ),
                      );
                    },
                  style: FilledButton.styleFrom(minimumSize: Size(double.infinity, 40.0)),
                  child: Text('Get Started'),

                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) {
<<<<<<< HEAD
                        return LoginPage(title: 'Login',);
=======
                        return LoginPage();
>>>>>>> fdac90ac6798c8ea687fea0e4fc2da7236a8de6c
                      },
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(minimumSize: Size(double.infinity, 40.0)),
                  child: Text('Login'),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
