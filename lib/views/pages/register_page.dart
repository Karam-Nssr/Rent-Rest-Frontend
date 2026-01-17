import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../bloc/register/register_bloc.dart';
import '../../../bloc/register/register_event.dart';
import 'user_info_page.dart';
import 'package:rent_rest/views/widgets/logo_widget.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

enum AccountType {
  tenant,
  landlord,
}

class _RegisterPageState extends State<RegisterPage> {
  final controllerEmail = TextEditingController();
  final controllerPassword = TextEditingController();
  final controllerPasswordConfirmation = TextEditingController();
  AccountType _accountType = AccountType.tenant;
  String selectedRole = "tenant";

  @override
  void dispose() {
    controllerEmail.dispose();
    controllerPassword.dispose();
    controllerPasswordConfirmation.dispose();
    super.dispose();
  }

  void _onNextPressed(BuildContext context) {
    final email = controllerEmail.text.trim();
    final password = controllerPassword.text.trim();
    final confirm = controllerPasswordConfirmation.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Email and password are required'.tr())),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Passwords do not match'.tr())),
      );
      return;
    }

    context.read<RegisterBloc>().add(
      SaveAccountData(
        email: email,
        password: password,
        role: selectedRole,
      ),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<RegisterBloc>(),
          child: const UserInfoPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Create Account'.tr())),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              LogoWidget(title: 'Register'.tr()),
              const SizedBox(height: 30),
              TextField(
                controller: controllerEmail,
                decoration: InputDecoration(
                  labelText: 'Email'.tr(),
                  prefixIcon: const Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: controllerPassword,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Password'.tr(),
                  prefixIcon: const Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controllerPasswordConfirmation,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: 'Confirm Password'.tr(),
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 20),
              Column(
                children: [
                  RadioListTile<AccountType>(
                    value: AccountType.tenant,
                    groupValue: _accountType,
                    onChanged: (value) {
                      setState(() {
                        _accountType = value!;
                        selectedRole = "tenant";
                      });
                    },
                    title: Text('Tenant'.tr()),
                  ),
                  RadioListTile<AccountType>(
                    value: AccountType.landlord,
                    groupValue: _accountType,
                    onChanged: (value) {
                      setState(() {
                        _accountType = value!;
                        selectedRole = "landlord";
                      });
                    },
                    title: Text('Landlord'.tr()),
                  ),
                ],
              ),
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
