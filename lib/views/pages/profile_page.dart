import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/data/notifiers.dart';
import 'package:rent_rest/views/pages/welcome_page.dart';
import 'package:flutter/material.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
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
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () {
                context.read<AuthBloc>().add(AuthLogoutRequested());
                selectedPageNotifier.value = 0;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const WelcomePage(),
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
