import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:rent_rest/views/pages/waiting_page.dart';
import '../landlord_widget_tree.dart';
import '../widget_tree.dart';
import '../widgets/logo_widget.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/auth/auth_event.dart';
import '../../bloc/auth/auth_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final controllerEmail = TextEditingController();
  final controllerPassword = TextEditingController();

  @override
  void dispose() {
    controllerEmail.dispose();
    controllerPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLandlordAuthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const LandlordWidgetTree()),
                (route) => false,
          );
        }
        if (state is AuthTenantAuthenticated) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WidgetTree()),
                (route) => false,
          );
        }
        if (state is AuthPending) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const WaitingPage()),
                (route) => false,
          );
        }
        if (state is AuthIsAdmin) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("This User is An Admin,Login in the Admin App.".tr())),
          );
        }
        if (state is AuthUnauthenticated) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Account Inactive".tr())),
          );
        }
        if (state is AuthFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message.tr())),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Login'.tr()),
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                LogoWidget(title: 'Login'.tr()),
                const SizedBox(height: 20),

                TextField(
                  controller: controllerEmail,
                  decoration: InputDecoration(
                    labelText: 'Email or Phone'.tr(),
                    prefixIcon: const Icon(Icons.contact_mail_rounded),
                  ),
                ),

                const SizedBox(height: 40),

                TextField(
                  controller: controllerPassword,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Password'.tr(),
                    prefixIcon: const Icon(Icons.lock),
                  ),
                ),

                const SizedBox(height: 20),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) {
                    if (state is AuthLoading) {
                      return const CircularProgressIndicator();
                    }

                    return FilledButton(
                      onPressed: () {
                        final login = controllerEmail.text.trim();
                        final password = controllerPassword.text.trim();

                        context.read<AuthBloc>().add(
                          AuthLoginRequested(login, password),
                        );
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 40),
                      ),
                      child: Text('Login'.tr()),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
