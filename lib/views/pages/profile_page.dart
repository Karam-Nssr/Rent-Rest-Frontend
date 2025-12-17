import 'package:rent_rest/data/notifiers.dart';
import 'package:rent_rest/views/pages/welcome_page.dart';
import 'package:flutter/material.dart';
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  TextEditingController controller= TextEditingController();
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50.0,
              backgroundImage: AssetImage('assets/images/yuta_pfp.jpg'),
            ),
            ListTile(
              title: Text('Logout'),
              onTap: () {
                selectedPageNotifier.value=0;
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) {
                  return WelcomePage();
                },
                ),
                );
              },
            ),
            TextField(
              controller: controller,
              decoration: InputDecoration(
                  border: OutlineInputBorder()
              ),
              onEditingComplete:() => setState(() {}),
            ),

            Text(controller.text),



      ],
        ),
      ),
    );
  }
}
