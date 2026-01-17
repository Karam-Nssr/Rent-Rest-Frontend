import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rent_rest/bloc/register/register_repository.dart';

import '../../views/pages/register_page.dart';
import '../register/register_bloc.dart';
class RegisterFlow extends StatelessWidget {
  const RegisterFlow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RegisterBloc(RegisterRepository()),
      child: RegisterPage(),
    );
  }
}
