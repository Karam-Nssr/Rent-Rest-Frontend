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
  TextEditingController controllerEmail= TextEditingController();
  TextEditingController controllerPassword= TextEditingController();
  String confirmedEmail="123";
  String confirmedPassword="456";
  @override
  void initState() { //triggers when opening the page
    getData();
    super.initState();
  }
  @override
  void dispose() { //triggers after closing the page
    controllerEmail.dispose();
    controllerPassword.dispose();
    super.dispose();
  }
  void getData() async{
    /*var url=Uri.https('');
    var response=await http.get(url);
    if(response.statusCode==200){
      var jsonResponse=
          jsonDecode(response.body) as Map<String,dynamic>;
      var itemCount=jsonResponse;
      print(itemCount);
    }else{
      print('Request failed: ${response.statusCode},');
    }*/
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
                    LogoWidget(title: "Login",),
                    SizedBox(height: 20.0),
                    TextField(
                      controller: controllerEmail,
                      decoration: InputDecoration(
                        labelText: 'Email or Phone',
                        border: UnderlineInputBorder(),
                        prefixIcon: Icon(Icons.contact_mail_rounded),
                      ),
                      onEditingComplete: () => setState(() {}),
                    ),

                    const SizedBox(height: 40),

                    TextField(
                      controller: controllerPassword,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: UnderlineInputBorder(),
                        prefixIcon: Icon(Icons.lock),
                      ),
                      onEditingComplete: () => setState(() {}),
                    ),
                    SizedBox(height: 20.0,),
                    FilledButton(
                      onPressed: () {
                        onLoginPressed();

                      },
                      style: FilledButton.styleFrom(minimumSize: Size(double.infinity, 40.0)),
                      child: Text("Login"),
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
  void onLoginPressed() async {
    String login = controllerEmail.text.trim();
    String password = controllerPassword.text.trim();

    var url = Uri.parse("https://apartment-reservations-application.onrender.com/api/login");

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
      /*Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => WidgetTree()),
            (_) => false,
      );*/
      if (response.statusCode == 200 ) {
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
            SnackBar(
              duration: Duration(seconds: 5),
              content: Text('Invalid Email or Password!'),
              behavior: SnackBarBehavior.floating,
            )
        );
      }

    } catch (e) {
      print("Error: $e");
    }
  }
}
