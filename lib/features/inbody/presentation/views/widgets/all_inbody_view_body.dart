import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/core/utils/gaps.dart';
import 'package:gyms/core/widgets/empty_widget.dart';
import 'package:gyms/features/inbody/data/models/all_inbody.dart';
import 'package:gyms/features/inbody/presentation/manager/news_cubit/all_inbody_cubit.dart';
import 'package:gyms/features/inbody/presentation/views/widgets/all_inbody_list_item.dart';
import 'package:hive/hive.dart';

import '../../../../../../core/locale/app_localizations.dart';
import '../../../../../../core/utils/constants.dart';
import '../../../../../../core/widgets/custom_loading_widget.dart';
import '../../../../../../core/widgets/error_text.dart';
import '../../../../auth/login/domain/entities/employee_entity.dart';
import '../../../../bottom_nav/presentation/manger/cubit/bottom_nav_cubit.dart';

// ignore: must_be_immutable
class AllInbodyViewBody extends StatefulWidget {
  const AllInbodyViewBody({super.key});

  @override
  State<AllInbodyViewBody> createState() => _AllInbodyViewBodyState();
}

class _AllInbodyViewBodyState extends State<AllInbodyViewBody> {
  var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

  @override
  void initState() {
    _onInit();
    super.initState();
  }

  // @override
  // void dispose() {
  //   BlocProvider.of<NewsCubit>(context).close();
  //   super.dispose();
  // }

  void _onInit() async {
    debugPrint('🔵 AllInbodyViewBody._onInit called');
    final employee = box.get(kEmployeeDataBox);
    debugPrint('🔵 AllInbodyViewBody - employee: ${employee != null}');
    debugPrint('🔵 AllInbodyViewBody - memId: ${employee?.memId}, mCode: ${employee?.mCode}, phone: ${employee?.phone}');
    
    if (employee != null) {
      final userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
      debugPrint('🔵 AllInbodyViewBody - Using userId: $userId');
      await BlocProvider.of<AllInbodyCubit>(context)
          .getAllInbody(userId);
    } else {
      debugPrint('⚠️ AllInbodyViewBody - Employee is null, using default "1"');
      await BlocProvider.of<AllInbodyCubit>(context)
          .getAllInbody("1");
    }
  }

  @override
  Widget build(BuildContext context) {
    //  getAllMessages(context);

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: SingleChildScrollView(
        child: BlocBuilder<AllInbodyCubit, AllInbodyState>(
          builder: (context, state) {
            if (state is FetchSuccessful) {
              AllInbodyList ta3amemList = state.data!;

              // Check if data is empty
              if (state.data == null || state.data!.isEmpty) {
                return EmptyWidget(
                  text: "لا توجد نتائج InBody متاحة",
                );
              }

              return Column(
                children: [
                  Gaps.vGap12,
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(10),
                    
                    itemCount: state.data!.length,
                    itemBuilder: (context, index) {
                      return InkWell(
                        onTap: () {
                          Navigator.pushNamed(
                              context, kAllInBodyDetailsScreenRoute);

                          BlocProvider.of<BottomNavCubit>(context)
                              .getDetails(state.data![index]);
                        },
                        child: AllInbodyListItem(
                          newsList: ta3amemList[index],
                          itemIndex: index,
                        ),
                      );
                    },
                  ),
                ],
              );
            } else if (state is FetchLoading) {
              return const Center(
                child: CustomLoadingWidget(
                  loadingText: "جاري تحميل نتائج InBody",
                ),
              );
            } else if (state is FetchFailed) {
              // Show error message in EmptyWidget
              String errorMessage = state.message;
              if (errorMessage.isEmpty || errorMessage == "null") {
                errorMessage = "حدث خطأ في جلب نتائج InBody. يرجى المحاولة مرة أخرى";
              }
              return EmptyWidget(
                text: errorMessage,
              );
            } else if (box.get(kEmployeeDataBox) == null) {
              final locale = AppLocalizations.of(context);
              return ErrorText(
                  image: "assets/images/should_login.png",
                  text: locale?.translate('you_should_login_first') ?? "يجب تسجيل الدخول أولاً");
            } else {
              return EmptyWidget(
                text: "حدث خطأ غير متوقع. يرجى المحاولة مرة أخرى",
              );
            }
          },
        ),
      ),
    );
  }
}
