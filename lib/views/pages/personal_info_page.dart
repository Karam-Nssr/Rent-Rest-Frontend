import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:rent_rest/views/widgets/logo_widget.dart';
import '../widget_tree.dart';
import '../../data/base_url.dart';
class PersonalInfoPage extends StatefulWidget {
  final String email;
  final String password;
  final String firstName;
  final String lastName;
  final String phone;
  const PersonalInfoPage({
    super.key,
    required this.email,
    required this.password,
    required this.firstName,
    required this.lastName,
    required this.phone,
  });
  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  File? userPhoto;
  File? idPhoto;
  DateTime? birthday;

  final ImagePicker picker = ImagePicker();

  Future<void> pickUserPhoto() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        userPhoto = File(image.path);
      });
    }
  }

  Future<void> pickIdPhoto() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        idPhoto = File(image.path);
      });
    }
  }

  Future<void> pickBirthday() async {
    DateTime? selected = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );

    if (selected != null) {
      setState(() {
        birthday = selected;
      });
    }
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
                      LogoWidget(title: "Personal Information"),
                      const SizedBox(height: 20),

                      Row(
                        children: [
                          Expanded(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: GestureDetector(
                                onTap: pickUserPhoto,
                                child: Container(
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey),
                                  ),
                                  child: userPhoto == null
                                      ? const Center(
                                    child: Text("Profile Photo",
                                        style: TextStyle(fontSize: 15)),
                                  )
                                      : ClipRRect(
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    child: Image.file(
                                      userPhoto!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: GestureDetector(
                                onTap: pickIdPhoto,
                                child: Container(
                                  margin: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.grey),
                                  ),
                                  child: idPhoto == null
                                      ? const Center(
                                    child: Text("ID Card",
                                        style: TextStyle(fontSize: 15)),
                                  )
                                      : ClipRRect(
                                    borderRadius:
                                    BorderRadius.circular(12),
                                    child: Image.file(
                                      idPhoto!,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 5),

                      ListTile(
                        tileColor: Colors.grey.shade200,
                        title: Text(
                          birthday == null
                              ? "Select Birthday"
                              : "Birthday: ${birthday!.toLocal().toIso8601String().substring(0, 10)}",

                        ),
                        trailing: const Icon(Icons.calendar_month),
                        onTap: pickBirthday,
                      ),

                      const SizedBox(height: 20),

                      FilledButton(
                        onPressed: onRegisterPressed,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(double.infinity, 40),
                        ),
                        child: const Text("Register"),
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

  void onRegisterPressed() async {
    if (userPhoto == null || idPhoto == null || birthday == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    var url = Uri.parse("${BaseUrl.base_url}api/register");

    var request = http.MultipartRequest("POST", url)
      ..fields['email'] = widget.email
      ..fields['password'] = widget.password
      ..fields['password_confirmation'] = widget.password
      ..fields['first_name'] = widget.firstName
      ..fields['last_name'] = widget.lastName
      ..fields['phone'] = widget.phone
      ..fields['BirthDate'] =
      birthday!.toIso8601String().substring(0, 10)
      ..files.add(await http.MultipartFile.fromPath(
        "personal_image",
        userPhoto!.path,
      ))
      ..files.add(await http.MultipartFile.fromPath(
        "id_image",
        idPhoto!.path,
      ));

    try {
      var response = await request.send();

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration Succeeded")),
        );
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => WidgetTree()),
              (_) => false,
        );
      } else {
        final respStr = await response.stream.bytesToString();
        print("Registration failed: $respStr");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration Failed")),
        );
      }
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error occurred")),
      );
    }
  }
}