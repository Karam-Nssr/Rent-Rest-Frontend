import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/data/apartment.dart';
import '../../bloc/login/login_bloc.dart';
import '../../bloc/login/login_event.dart';
import '../../bloc/login/login_state.dart';
import '../widget_tree.dart';
import '../widgets/logo_widget.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controllerEmail = TextEditingController();
  final controllerPassword = TextEditingController();

  @override
  void dispose() {
    controllerEmail.dispose();
    controllerPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LoginBloc, LoginState>(
      listener: (context, state) {
        if (state is LoginSuccess) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => WidgetTree()),
                (_) => false,
          );
        }

        if (state is LoginFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              duration: Duration(seconds: 5),
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(),
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                children: [

                  LogoWidget(title: "Login"),
                  const SizedBox(height: 20),

                  TextField(
                    controller: controllerEmail,
                    decoration: InputDecoration(
                      labelText: 'Email or Phone',
                      prefixIcon: Icon(Icons.contact_mail_rounded),
                    ),
                  ),

                  const SizedBox(height: 40),

                  TextField(
                    controller: controllerPassword,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),

                  const SizedBox(height: 20),

                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      if (state is LoginLoading) {
                        return CircularProgressIndicator();
                      }

                      return FilledButton(
                        onPressed: () {
                          final login = controllerEmail.text.trim();
                          final password = controllerPassword.text.trim();

                          context.read<LoginBloc>().add(
                            LoginButtonPressed(
                              login: login,
                              password: password,
                            ),
                          );
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: Size(double.infinity, 40),
                        ),
                        child: Text("Login"),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
