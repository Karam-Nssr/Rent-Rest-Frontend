import 'package:rent_rest/views/widgets/hero_widget.dart';
import 'package:flutter/material.dart';
import 'package:rent_rest/views/pages/login_page.dart';

import '../widget_tree.dart';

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
                            onLoginPressed();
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
  void onLoginPressed(){
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) {
          return LoginPage();
        },
        ),
            (route) => false,
      );
  }
}
