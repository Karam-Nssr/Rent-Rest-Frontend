import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/views/pages/login_page.dart';
import 'package:rent_rest/views/widgets/logo_widget.dart';
import 'package:flutter/material.dart';
import 'package:rent_rest/views/pages/user_info_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../data/base_url.dart';
import '../../../bloc/navigation/navigation_bloc.dart';
import '../../../bloc/navigation/navigation_event.dart';
import '../../../bloc/navigation/navigation_state.dart';
import '../../bloc/login/login_bloc.dart';
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  TextEditingController controllerEmail= TextEditingController();
  TextEditingController controllerPassword= TextEditingController();
  TextEditingController controllerPasswordConfirmation= TextEditingController();

  @override
  void initState() { //triggers when opening the page
    super.initState();
  }
  @override
  void dispose() { //triggers after closing the page
    controllerEmail.dispose();
    controllerPassword.dispose();
    controllerPasswordConfirmation.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    // we can use double screenWidth= MediaQuery.of(context).size.width;
    //to get the screen's width
    return BlocListener<NavigationBloc, NavigationState>(
      listener: (context,state){
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (_) => LoginBloc(),
              child: LoginPage(),
            ),
          ),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text("Create Account"),
          centerTitle: true,
        ),
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return FractionallySizedBox(
                    widthFactor: constraints.maxWidth > 500 ? 0.6 : 1.0,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const LogoWidget(title: "Register",),

                        const SizedBox(height: 40),

                        TextField(
                          controller: controllerEmail,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            border: UnderlineInputBorder(),
                            prefixIcon: Icon(Icons.email),
                          ),
                          onEditingComplete: () => setState(() {}),
                        ),

                        const SizedBox(height: 40),

                        TextField(
                          /*buildCounter: (context, {required currentLength, required isFocused, required maxLength}) {
                            maxLength=10;
                            return Text(
                              '$currentLength/$maxLength characters',
                              style: TextStyle(
                                color: currentLength > maxLength  ? Colors.red : Colors.grey,
                              ),
                            );
                          },*/
                          controller: controllerPassword,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            border: UnderlineInputBorder(),
                            prefixIcon: Icon(Icons.lock),
                          ),
                          onEditingComplete: () => setState(() {}),
                        ),

                        const SizedBox(height: 20),

                        TextField(
                          controller: controllerPasswordConfirmation,
                          obscureText: true,
                          decoration: InputDecoration(
                            labelText: 'Confirm Password',
                            border: UnderlineInputBorder(),
                            prefixIcon: Icon(Icons.lock_open),
                          ),
                          onEditingComplete: () => setState(() {}),
                        ),

                        const SizedBox(height: 30),

                        FilledButton(
                          onPressed: () {
                            onRegisterPressed();
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: Size(double.infinity, 48),
                          ),
                          child: Text(
                            "Next",
                            style: TextStyle(fontSize: 18),
                          ),
                        ),

                        const SizedBox(height: 20),

                        TextButton(
                          onPressed: () {
                            context.read<NavigationBloc>().add(GoToLoginEvent());
                          },
                          child: Text(
                            "Already have an account? Log in",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
  void onRegisterPressed() async {
    String email = controllerEmail.text.trim();
    String password = controllerPassword.text.trim();
    String passwordConfirmation=controllerPasswordConfirmation.text.trim();

    final url = Uri.parse("${BaseUrl.base_url}api/checkIfEmailExist");
    if(password==passwordConfirmation && password.isNotEmpty && email.isNotEmpty){
      try {
        var response = await http.post(
          url,
          headers: {
            "Content-Type": "application/json",
            "Accept": "application/json",
          },
          body: jsonEncode({
            "email": email,
            "password": password,
            "password_confirmation":passwordConfirmation
          }),
        );

        /*Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => UserInfoPage()),
        );*/
        print(response.statusCode);
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                duration: Duration(seconds: 5),
                content: Text("Registration Succeeded"),
                behavior: SnackBarBehavior.floating,
              )
          );
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => UserInfoPage(email: email,password: password,)),
          );
        } else {
          print("Registration failed: ${response.body}");
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                duration: Duration(seconds: 5),
                content: Text("Account is Already Registered"),
                behavior: SnackBarBehavior.floating,
              )
          );
        }
      } catch (e) {
        print("Error: $e");
      }
    }else{
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: Duration(seconds: 5),
            content: Text("Password or Email Incorrect"),
            behavior: SnackBarBehavior.floating,
          )
      );
    }
    }
}
