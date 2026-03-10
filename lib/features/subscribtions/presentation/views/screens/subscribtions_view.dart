import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/widgets/custom_simple_app_bar.dart';
import 'package:gyms/features/subscribtions/presentation/views/widgets/subscribtions_view_body.dart';

class SubscriptionsView extends StatelessWidget {
  final String subscriptionType;
  
  const SubscriptionsView({
    super.key,
    this.subscriptionType = 'basic',
  });

  @override
  Widget build(BuildContext context) {
    Size screenSize = MediaQuery.of(context).size;
    
    // Determine the title based on subscription type
    String getTitle() {
      switch (subscriptionType) {
        case 'private':
          return 'الاشتراكات برايفت';
        case 'locker':
          return 'الاشتراكات لوكر';
        case 'basic':
        default:
          return 'الاشتراكات الأساسية';
      }
    }

    return FadeInUp(
      duration: const Duration(milliseconds: 300),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: screenSize * .07,
          child: CustomSimpleAppBar(
            appBarTitle: getTitle(),
            backHandler: () {
              Navigator.pop(context);
            },
          ),
        ),
        backgroundColor: Colors.white,
        body: SubscriptionsViewBody(subscriptionType: subscriptionType),
      ),
    );
  }
}
