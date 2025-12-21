import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import 'package:rent_rest/views/widgets/logo_widget.dart';
import '../widget_tree.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  TextEditingController controllerEmail = TextEditingController();
  TextEditingController controllerPassword = TextEditingController();

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    controllerEmail.dispose();
    controllerPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return FractionallySizedBox(
                  widthFactor: constraints.maxWidth > 500 ? 0.5 : 1.0,
                  child: Column(
                    children: [
                      const LogoWidget(title: "Login"),
                      const SizedBox(height: 20),

                      // Email / Phone Input
                      TextField(
                        controller: controllerEmail,
                        decoration: const InputDecoration(
                          labelText: 'Email or Phone',
                          border: UnderlineInputBorder(),
                          prefixIcon: Icon(Icons.contact_mail_rounded),
                        ),
                        onEditingComplete: () => setState(() {}),
                      ),

                      const SizedBox(height: 40),

                      // Password Input
                      TextField(
                        controller: controllerPassword,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: UnderlineInputBorder(),
                          prefixIcon: Icon(Icons.lock),
                        ),
                        onEditingComplete: () => setState(() {}),
                      ),

                      const SizedBox(height: 30),

                      FilledButton(
                        onPressed: () {
                          onLoginPressed();
                        },
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 40),
                        ),
                        child: const Text("Login"),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void onLoginPressed() async {
    String login = controllerEmail.text.trim();
    String password = controllerPassword.text.trim();

    var url = Uri.parse(
      "https://apartment-reservations-application.onrender.com/api/login",
    );

    try {
      var response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "login": login,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        print("Login successful: $data");

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => WidgetTree()),
              (_) => false,
        );
      } else {
        print("Login failed: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            duration: Duration(seconds: 5),
            content: Text('Invalid Email or Password!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      print("Error: $e");
    }
  }
}
