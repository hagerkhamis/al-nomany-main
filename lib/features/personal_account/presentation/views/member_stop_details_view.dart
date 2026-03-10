import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/hex_color.dart';
import 'package:gyms/core/widgets/custom_loading_widget.dart';
import 'package:gyms/core/widgets/custom_simple_app_bar.dart';
import 'package:gyms/core/widgets/error_text.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:gyms/features/personal_account/presentation/manager/member_stops_cubit/member_stops_cubit.dart';
import 'package:gyms/features/personal_account/presentation/manager/member_stops_cubit/member_stops_state.dart';
import 'package:gyms/features/personal_account/data/models/member_stop_details_model.dart';
import 'package:hive/hive.dart';

class MemberStopDetailsView extends StatelessWidget {
  const MemberStopDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final employee = box.get(kEmployeeDataBox);
    final memId = employee?.memId ?? employee?.mCode ?? employee?.phone ?? "1";
    debugPrint("MemberStopDetailsView Init with memId: $memId");

    return BlocProvider(
      create: (context) =>
          getIt<MemberStopsCubit>()..getMemberStopDetails(memId.toString()),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(MediaQuery.of(context).size.height * 0.07),
          child: CustomSimpleAppBar(
            appBarTitle: "سجل الوقف",
            backHandler: () => Navigator.pop(context),
          ),
        ),
        body: const MemberStopDetailsBody(),
      ),
    );
  }
}

class MemberStopDetailsBody extends StatelessWidget {
  const MemberStopDetailsBody({super.key});

  @override
  Widget build(BuildContext context) {
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final employee = box.get(kEmployeeDataBox);
    final memId = employee?.memId ?? employee?.mCode ?? employee?.phone ?? "1";

    return BlocListener<MemberStopsCubit, MemberStopsState>(
      listener: (context, state) {
        if (state is MemberStopsDeleteSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.green),
          );
          context.read<MemberStopsCubit>().getMemberStopDetails(memId.toString());
        } else if (state is MemberStopsDeleteFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      },
      child: BlocBuilder<MemberStopsCubit, MemberStopsState>(
        builder: (context, state) {
          if (state is MemberStopsLoading) {
            return const Center(child: CustomLoadingWidget(loadingText: "جاري تحميل البيانات"));
          } else if (state is MemberStopsFailure) {
            return Center(child: ErrorText(text: state.error));
          } else if (state is MemberStopsSuccess || state is MemberStopsDeleteSuccess || state is MemberStopsDeleteFailure || state is MemberStopsDeleteLoading) {
            final MemberStopData? responseData;
            if (state is MemberStopsSuccess) {
              responseData = state.response;
            } else {
              responseData = context.read<MemberStopsCubit>().lastResponse;
            }

            if (responseData == null) {
              return const Center(child: CustomLoadingWidget(loadingText: "جاري تحميل البيانات"));
            }

            final stops = responseData.stops ?? [];
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Top Green Header (Available Balance)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: HexColor("4CAF50"), // Green
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      "الرصيد المتاح من الوقف ${responseData.stopSummary?.remainingStopDays ?? 0} يوم",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  if (stops.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 50),
                      child: Center(child: Text("لا يوجد سجلات وقف", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))),
                    )
                  else ...[
                    // Table Header
                    Container(
                      color: HexColor("009688"), // Teal/Greenish
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: const [
                           Expanded(flex: 1, child: Text("#", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
                           Expanded(flex: 3, child: Text("الاشتراك", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
                           Expanded(flex: 2, child: Text("من", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
                           Expanded(flex: 2, child: Text("إلى", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
                           Expanded(flex: 1, child: Text("الأيام", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11))),
                        ],
                      ),
                    ),

                    // Table Rows
                    ListView.separated(
                      physics: const NeverScrollableScrollPhysics(),
                      shrinkWrap: true,
                      itemCount: stops.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final item = stops[index];
                        return Container(
                          color: index.isOdd ? Colors.grey[100] : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Expanded(flex: 1, child: Text("${index + 1}", textAlign: TextAlign.center, style: TextStyle(color: HexColor("F44336"), fontWeight: FontWeight.bold, fontSize: 10))),
                              Expanded(flex: 3, child: Text(item.subscriptionTitle ?? "", textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                              Expanded(flex: 2, child: Text(item.stopFromAr ?? "", textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                              Expanded(flex: 2, child: Text(item.stopToAr ?? "", textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                              Expanded(flex: 1, child: Text(item.stopedDaysWriten ?? "", textAlign: TextAlign.center, style: const TextStyle(fontSize: 10))),
                            ],
                          ),
                        );
                      },
                    )
                  ]
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}
