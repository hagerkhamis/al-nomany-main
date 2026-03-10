import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/widgets/custom_simple_app_bar.dart';
import 'package:gyms/core/utils/hex_color.dart';
import 'package:gyms/features/subscribtions/presentation/manager/ta3mem_cubit/subscribtions_cubit.dart';
import 'package:gyms/features/subscribtions/presentation/views/screens/subscribtions_view.dart';

class SubscriptionTabsView extends StatelessWidget {
  const SubscriptionTabsView({super.key});

  void _navigateToSubscriptionType(BuildContext context, String type, String title) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => getIt<SubscribtionsCubit>()..getAllSubscriptions(type: type),
            ),
          ],
          child: SubscriptionsView(subscriptionType: type),
        ),
      ),
    );
  }

  Widget _buildSubscriptionTypeCard({
    required BuildContext context,
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                HexColor("AC96DE"),
                HexColor("AC96DE").withOpacity(0.8),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.white24,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(screenSize.height * 0.07),
        child: CustomSimpleAppBar(
          appBarTitle: "الإشتراكات",
          backHandler: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: const Color(0xFFF5F5F5),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSubscriptionTypeCard(
            context: context,
            title: 'الاشتراكات الأساسية',
            description: 'عرض جميع الاشتراكات الأساسية المتاحة',
            icon: Icons.fitness_center,
            onTap: () => _navigateToSubscriptionType(context, 'basic', 'الاشتراكات الأساسية'),
          ),
          const SizedBox(height: 16),
          _buildSubscriptionTypeCard(
            context: context,
            title: 'الاشتراكات برايفت',
            description: 'عرض الاشتراكات الخاصة والتدريب الشخصي',
            icon: Icons.person,
            onTap: () => _navigateToSubscriptionType(context, 'private', 'الاشتراكات برايفت'),
          ),
          const SizedBox(height: 16),
          _buildSubscriptionTypeCard(
            context: context,
            title: 'الاشتراكات لوكر',
            description: 'عرض اشتراكات الخزائن الشخصية',
            icon: Icons.lock,
            onTap: () => _navigateToSubscriptionType(context, 'locker', 'الاشتراكات لوكر'),
          ),
        ],
      ),
    );
  }
}
