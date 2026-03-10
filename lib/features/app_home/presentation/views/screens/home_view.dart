import 'package:flutter/material.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/features/app_home/presentation/views/widgets/home_view_body.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColorLight,
      body: const HomeViewBody(),
    );
  }
}
