import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Email and password are required")));
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Passwords do not match")));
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
      appBar: AppBar(title: const Text("Create Account")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const LogoWidget(title: "Register"),
              const SizedBox(height: 30),
              TextField(
                controller: controllerEmail,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                ),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: controllerPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controllerPasswordConfirmation,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
              ),
              const SizedBox(height: 20),

              RadioGroup<AccountType>(
                groupValue: _accountType,
                onChanged: (value) {
                  setState(() {
                    _accountType = value!;
                  });
                },
                child: Column(
                  children: const [
                    RadioListTile<AccountType>(
                      value: AccountType.tenant,
                      title: Text("Tenant"),
                    ),
                    RadioListTile<AccountType>(
                      value: AccountType.landlord,
                      title: Text("Landlord"),
                    ),
                  ],
                ),
              ),



              FilledButton(
                onPressed: () => _onNextPressed(context),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
                child: const Text("Next"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
