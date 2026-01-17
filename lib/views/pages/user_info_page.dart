import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../bloc/register/register_bloc.dart';
import '../../../bloc/register/register_event.dart';
import 'personal_info_page.dart';
import 'package:rent_rest/views/widgets/logo_widget.dart';

class UserInfoPage extends StatefulWidget {
  const UserInfoPage({super.key});

  @override
  State<UserInfoPage> createState() => _UserInfoPageState();
}

class _UserInfoPageState extends State<UserInfoPage> {
  final controllerFirstName = TextEditingController();
  final controllerLastName = TextEditingController();
  final controllerPhone = TextEditingController();

  @override
  void dispose() {
    controllerFirstName.dispose();
    controllerLastName.dispose();
    controllerPhone.dispose();
    super.dispose();
  }

  void _onNextPressed(BuildContext context) {
    final firstName = controllerFirstName.text.trim();
    final lastName = controllerLastName.text.trim();
    final phone = controllerPhone.text.trim();

    if (firstName.isEmpty || lastName.isEmpty || phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('All fields are required'.tr())),
      );
      return;
    }

    context.read<RegisterBloc>().add(
      SaveUserInfo(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<RegisterBloc>(),
          child: const PersonalInfoPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('User Information'.tr())),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              LogoWidget(title: 'Information'.tr()),
              const SizedBox(height: 30),
              TextField(
                controller: controllerFirstName,
                decoration: InputDecoration(
                  labelText: 'First Name'.tr(),
                  prefixIcon: const Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controllerLastName,
                decoration: InputDecoration(
                  labelText: 'Last Name'.tr(),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controllerPhone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone'.tr(),
                  prefixIcon: const Icon(Icons.phone),
                ),
              ),
              const SizedBox(height: 40),
              FilledButton(
                onPressed: () => _onNextPressed(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: Text('Next'.tr()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
