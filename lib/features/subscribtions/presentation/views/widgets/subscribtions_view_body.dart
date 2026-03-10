import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/core/widgets/empty_widget.dart';
import 'package:gyms/features/subscribtions/data/models/my_messages_model/subscribtions.dart' show AllSubscribtionsList, Subscribtions;
import 'package:gyms/features/subscribtions/presentation/manager/ta3mem_cubit/subscribtions_cubit.dart';
import 'package:gyms/features/subscribtions/presentation/views/widgets/all_subscribtions_list_item.dart';

import '../../../../../../core/utils/constants.dart';
import '../../../../../../core/widgets/custom_loading_widget.dart';
import '../../../../../../core/widgets/error_text.dart';
import '../../../../bottom_nav/presentation/manger/cubit/bottom_nav_cubit.dart';

class SubscriptionsViewBody extends StatefulWidget {
  final String subscriptionType;
  
  const SubscriptionsViewBody({
    super.key,
    required this.subscriptionType,
  });

  @override
  State<SubscriptionsViewBody> createState() => _SubscriptionsViewBodyState();
}

class _SubscriptionsViewBodyState extends State<SubscriptionsViewBody> {
  late final SubscribtionsCubit _cubit;
  
  @override
  void initState() {
    super.initState();
    _cubit = context.read<SubscribtionsCubit>();
    _onInit();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _onInit() async {
    await _cubit.getAllSubscriptions(type: widget.subscriptionType);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10, top: 30),
      child: SingleChildScrollView(
        child: BlocBuilder<SubscribtionsCubit, SubscribtionsState>(
          builder: (context, state) {
            if (state is FetchSuccessful) {
              if (state.data == null || state.data!.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 100),
                    child: Text(
                      'لا توجد اشتراكات متاحة حالياً',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }

              final subscriptionsList = state.data!;
              
              // Convert List<SubscribtionsEntity> to List<Subscribtions>
              final subscriptions = subscriptionsList.map((entity) => Subscribtions(
                typeId: entity.typeId,
                active: entity.active,
                approved: entity.approved,
                branchIdFk: entity.branchIdFk,
                hesasNumsDaysNum: entity.hesasNumsDaysNum,
                numDays: entity.numDays,
                price: entity.price,
                relatedToHesas: entity.relatedToHesas,
                specialOffer: entity.specialOffer,
                stopped: entity.stopped,
                stoppedDaysNum: entity.stoppedDaysNum,
                student: entity.student,
                title: entity.title,
                details: entity.details,
                specialToStd: entity.specialToStd,
                subsImage: entity.subsImage,
                haletEshtrak: entity.haletEshtrak,
                image: entity.image,
                imagePath: entity.imagePath,
                appDisplay: entity.appDisplay,
                appNotify: entity.appNotify,
                endNotify: entity.endNotify,
                expireNumDays: entity.expireNumDays,
                inbodyCount: entity.inbodyCount,
                points: entity.points,
                invitationsCount: entity.invitationsCount,
                priceBar: entity.priceBar,
                priceTanta: entity.priceTanta,
                spa: entity.spa,
                spaDaysNum: entity.spaDaysNum,
                target: entity.target,
                type: entity.type,
              )).toList();
              
              // Filter subscriptions by type if needed
              final filteredSubscriptions = _cubit.filterSubscriptionsByType(
                subscriptions,
                widget.subscriptionType,
              );

              if (filteredSubscriptions.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 100),
                    child: Text(
                      'لا توجد اشتراكات متاحة لهذا النوع',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  GridView.builder(
                    shrinkWrap: true,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 20,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.8,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: filteredSubscriptions.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            kSubscribtionsDetailsScreenRoute,
                            arguments: {
                              'subscription': filteredSubscriptions[index],
                              'type': widget.subscriptionType,
                            },
                          );
                          BlocProvider.of<BottomNavCubit>(context)
                              .getDetails(filteredSubscriptions[index]);
                        },
                        child: AllSubscriptionsListItem(
                          subscription: filteredSubscriptions[index],
                        ),
                      );
                    },
                  ),
                ],
              );
            } else if (state is FetchLoading) {
              return const Center(
                child: CustomLoadingWidget(
                  loadingText: "جاري تحميل الإشتراكات",
                ),
              );
            } else if (state is FetchFailed) {
              // Check if it's a "no data" message
              final isNoDataMessage = state.message.contains("لا يوجد") || 
                                      state.message.contains("لا توجد") ||
                                      state.message.contains("Unknown error");
              
              if (isNoDataMessage) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 100),
                    child: Column(
                      children: [
                        EmptyWidget(
                          text: 'لا توجد اشتراكات متاحة حالياً',
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => _onInit(),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.red,
                        size: 50,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        state.message.isNotEmpty ? state.message : 'حدث خطأ أثناء تحميل البيانات',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _onInit(),
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                ),
              );
            } else {
              return const Center(
                child: ErrorText(text: 'حدث خطأ غير متوقع'),
              );
            }
          },
        ),
      ),
    );
  }
}
