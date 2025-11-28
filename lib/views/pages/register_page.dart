import 'package:rent_rest/views/widgets/hero_widget.dart';
import 'package:flutter/material.dart';
import 'package:rent_rest/views/pages/login_page.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  TextEditingController controllerEmail= TextEditingController();
  TextEditingController controllerPassword= TextEditingController();
  TextEditingController controllerNumber= TextEditingController();
  @override
  void initState() { //triggers when opening the page
    super.initState();
  }
  @override
  void dispose() { //triggers after closing the page
    controllerEmail.dispose();
    controllerPassword.dispose();
    controllerNumber.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    // we can use double screenWidth= MediaQuery.of(context).size.width;
    //to get the screen's width
    return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: SingleChildScrollView(
            child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: LayoutBuilder(builder: (context, constraints) {
                  return FractionallySizedBox(
                    widthFactor: constraints.maxWidth > 500 ? 0.5 : 1.0,//screenWidth>500
                    child: Column(
                      children: [
                        HeroWidget(
                          title: "Register",
                          //title: widget.title, //cause we are in a stateful widget.
                        ),
                        SizedBox(height: 20.0),
                        TextField(
                          buildCounter: (context, {required currentLength, required isFocused, required maxLength}) {
                            maxLength=56;

                            return Text(
                                '$currentLength/$maxLength characters',
                                style: TextStyle(
                                  color: currentLength > (maxLength ?? 0) ? Colors.red : Colors.grey,
                                )
                            );

                          },
                          controller: controllerEmail,
                          decoration: InputDecoration(
                              hintText: 'Email',
                              //helperText: "email@gmail.com",
                              border: OutlineInputBorder()
                          ),
                          onEditingComplete:() => setState(() {}),
                        ),
                        SizedBox(height: 20.0),
                        TextField(

                          controller: controllerPassword,
                          decoration: InputDecoration(
                              hintText: 'Password',
                              border: OutlineInputBorder()
                          ),
                          onEditingComplete:() => setState(() {}),
                        ),
                        SizedBox(height: 20.0,),
                        TextField(
                          controller: controllerNumber,
                          decoration: InputDecoration(
                              hintText: 'Number',
                              border: OutlineInputBorder()
                          ),
                          onEditingComplete:() => setState(() {}),
                        ),
                        SizedBox(height: 20.0,),
                        FilledButton(
                          onPressed: () {
                            onRegisterPressed();
                          },
                          style: FilledButton.styleFrom(minimumSize: Size(double.infinity, 40.0)),
                          child: Text("Register"),
                        ),
                        SizedBox(height: 20.0,),
                      ],
                    ),
                  );
                },)
            ),
          ),
        )
    );
  }
  void onRegisterPressed() async {
    String email = controllerEmail.text.trim();
    String password = controllerPassword.text.trim();
    String phone = controllerNumber.text.trim();

    var url = Uri.parse("https://beaulah-fabulous-delectably.ngrok-free.dev/api/register");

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
          "phone": phone,
        }),
      );
      //ADD CONFIRMATION PASSWORD AFTER THE REGISTER ASK FOR FIRST NAME,PHOTO
      //ARRAY APARTMENT-> EACH ONE HAS ARRAY OF BOOKS
      //EACH BOOK-> EXPIRED/WORKING
      //
      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              duration: Duration(seconds: 5),
              content: Text("Registration Succeeded"),
              behavior: SnackBarBehavior.floating,
            )
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => LoginPage()),
        );
      } else {
        print("Registration failed: ${response.body}");
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              duration: Duration(seconds: 5),
                content: Text("Registration failed"),
              behavior: SnackBarBehavior.floating,
            )
        );
      }
    } catch (e) {
      print("Error: $e");
    }
  }

}
