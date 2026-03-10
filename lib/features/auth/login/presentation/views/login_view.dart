import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:gyms/core/utils/constants.dart';

import 'widgets/login_view_body.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              kPrimaryColorDark,
              kPrimaryColor,
              kPrimaryColorLight,
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: FadeInDown(child: const LoginViewBody()),
      ),
    );
  }
}
