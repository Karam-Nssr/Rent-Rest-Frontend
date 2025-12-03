import 'package:rent_rest/views/pages/personal_info_page.dart';
import 'package:rent_rest/views/widgets/logo_widget.dart';
import 'package:flutter/material.dart';
class UserInfoPage extends StatefulWidget {
  final String email;
  final String password;
  const UserInfoPage({super.key ,required this.email,required this.password});

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  TextEditingController controllerFirstName= TextEditingController();
  TextEditingController controllerLastName= TextEditingController();
  TextEditingController controllerNumber= TextEditingController();
  @override
  void initState() { //triggers when opening the page
    super.initState();
  }
  @override
  void dispose() { //triggers after closing the page
    controllerFirstName.dispose();
    controllerLastName.dispose();
    controllerNumber.dispose();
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
                child: LayoutBuilder(builder: (context, constraints) {
                  return FractionallySizedBox(
                    widthFactor: constraints.maxWidth > 500 ? 0.5 : 1.0,//screenWidth>500
                    child: Column(
                      children: [
                        LogoWidget(title: "Information",),
                        SizedBox(height: 20.0),
                        TextField(
                          buildCounter: (context, {required currentLength, required isFocused, required maxLength}) {
                            maxLength=12;
                            return Text(
                              '$currentLength/$maxLength characters',
                              style: TextStyle(
                                color: currentLength > maxLength  ? Colors.red : Colors.grey,
                              ),
                            );
                          },
                          controller: controllerFirstName,
                          decoration: InputDecoration(
                              labelText: "First Name",
                              prefixIcon: Icon(Icons.account_box_outlined),
                              border: UnderlineInputBorder()
                          ),
                          onEditingComplete:() => setState(() {}),
                        ),
                        SizedBox(height: 20.0,),

                        TextField(
                          controller: controllerLastName,
                          decoration: InputDecoration(
                              labelText: 'Last Name',
                              prefixIcon: Icon(Icons.account_box_outlined),
                              border: UnderlineInputBorder()
                          ),
                          onEditingComplete:() => setState(() {}),
                        ),
                        SizedBox(height: 20.0,),

                        TextField(
                          controller: controllerNumber,
                          decoration: InputDecoration(
                            prefixIcon: Icon(Icons.phone),
                              labelText: 'Number',
                              border: UnderlineInputBorder()
                          ),
                          onEditingComplete:() => setState(() {}),
                        ),
                        SizedBox(height: 20.0,),
                        FilledButton(
                          onPressed: () {
                            onRegisterPressed();
                          },
                          style: FilledButton.styleFrom(minimumSize: Size(double.infinity, 40.0)),
                          child: Text("Next"),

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
    String firstName = controllerFirstName.text.trim();
    String lastName = controllerLastName.text.trim();
    String phone = controllerNumber.text.trim();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PersonalInfoPage(email: widget.email,password: widget.password,firstName: firstName,lastName: lastName,phone: phone,)),
    );
    /*var url = Uri.parse("https://beaulah-fabulous-delectably.ngrok-free.dev/api/register");

    try {
      var response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode({
          "email": widget.email,
          "password": widget.password,
          //"password_confirmation":passwordConfirmation,
          "first_name": firstName,
          "last": lastName,
          "phone": phone,
        }),
      );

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
          MaterialPageRoute(builder: (_) => UserInfoPage(email: widget.email,password: widget.password,)),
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
    }*/
  }
}
