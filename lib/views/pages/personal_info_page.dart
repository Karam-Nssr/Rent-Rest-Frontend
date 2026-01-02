import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rent_rest/views/pages/waiting_page.dart';
import '../../bloc/register/register_bloc.dart';
import '../../bloc/register/register_event.dart';
import '../../bloc/register/register_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/logo_widget.dart';

class PersonalInfoPage extends StatefulWidget {
  const PersonalInfoPage({super.key});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  File? userPhoto;
  File? idPhoto;
  DateTime? birthday;

  final ImagePicker picker = ImagePicker();

  Future<File> _saveImagePermanently(XFile image) async {
    final directory = await getApplicationDocumentsDirectory();
    final name = image.name;
    final newPath = '${directory.path}/$name';

    return File(image.path).copy(newPath);
  }

  Future<void> pickUserPhoto() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final savedImage = await _saveImagePermanently(image);

    setState(() {
      userPhoto = savedImage;
    });
  }


  Future<void> pickIdPhoto() async {
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final savedImage = await _saveImagePermanently(image);

    setState(() {
      idPhoto = savedImage;
    });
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
    return BlocListener<RegisterBloc, RegisterState>(
      listener: (context, state) {
        if (state.success) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const WaitingPage()),
                (_) => false,
          );
        }

        if (state.error != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.error!)));
        }
      },
      child: Scaffold(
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
                                          style: TextStyle(color: Colors.black,fontSize: 15)),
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
                                          style: TextStyle(fontSize: 15,color: Colors.black)),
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
                            style: TextStyle(color: Colors.black),
                            birthday == null
                                ? "Select Birthday"
                                : "Birthday: ${birthday!.toLocal().toIso8601String().substring(0, 10)}",

                          ),
                          trailing: const Icon(Icons.calendar_month),
                          onTap: pickBirthday,
                        ),

                        const SizedBox(height: 20),

                    BlocBuilder<RegisterBloc, RegisterState>(
                      builder: (context, state) {
                        if (state.loading) return const CircularProgressIndicator();
                        return FilledButton(
                          onPressed: state.loading ? null : () {
                            if (userPhoto == null || idPhoto == null || birthday == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Please complete all fields")),
                              );
                              return;
                            }

                            context.read<RegisterBloc>().add(
                              SubmitRegistration(
                                userPhoto: userPhoto!,
                                idPhoto: idPhoto!,
                                birthday: birthday!,
                              ),
                            );
                          },
                          child: const Text("Register"),
                        );
                        }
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
      ),
    );
  }
}