import 'package:flutter/material.dart';
import 'package:rent_rest/models/profile_model.dart';

class BookingStepPersonalInfo extends StatefulWidget {
  final ProfileModel profile;
  final Function(bool isValid) onNext;

  const BookingStepPersonalInfo({
    Key? key,
    required this.profile,
    required this.onNext,
  }) : super(key: key);

  @override
  State<BookingStepPersonalInfo> createState() =>
      _BookingStepPersonalInfoState();
}

class _BookingStepPersonalInfoState extends State<BookingStepPersonalInfo> {
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;

  late TextEditingController phoneController;

  @override
  void initState() {
    super.initState();

    firstNameController = TextEditingController(text: widget.profile.firstName);
    lastNameController = TextEditingController(text: widget.profile.lastName);
    emailController = TextEditingController(text: widget.profile.email);
    phoneController = TextEditingController(text: widget.profile.phone);

    firstNameController.addListener(_validate);
    lastNameController.addListener(_validate);
    emailController.addListener(_validate);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _validate();
    });
  }

  void _validate() {
    final isValid =
        firstNameController.text.trim().isNotEmpty &&
        lastNameController.text.trim().isNotEmpty &&
        emailController.text.trim().isNotEmpty;

    widget.onNext(isValid);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: firstNameController,
          decoration: const InputDecoration(labelText: "First Name *",enabled: false),
        ),
        TextField(
          controller: lastNameController,
          decoration: const InputDecoration(labelText: "Last Name *",enabled: false),
        ),
        TextField(
          controller: emailController,
          decoration: const InputDecoration(labelText: "Email *" ,enabled: false),
        ),
        TextField(
          controller: phoneController,
          decoration: const InputDecoration(labelText: "Phone",enabled: false),
        ),
      ],
    );
  }
}
