import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/gaps.dart';
import 'package:gyms/core/widgets/empty_widget.dart';
import 'package:gyms/features/news/presentation/manager/news_cubit/news_cubit.dart';
import 'package:hive/hive.dart';

import '../../../../../../core/locale/app_localizations.dart';
import '../../../../../../core/utils/constants.dart';
import '../../../../../../core/widgets/custom_loading_widget.dart';
import '../../../../../../core/widgets/error_text.dart';
import '../../../../../features/news/data/models/news.dart';
import '../../../../auth/login/domain/entities/employee_entity.dart';
import '../../../../bottom_nav/presentation/manger/cubit/bottom_nav_cubit.dart';
import 'all_news_list_item.dart';

// ignore: must_be_immutable
class NewsViewBody extends StatefulWidget {
  const NewsViewBody({super.key});

  @override
  State<NewsViewBody> createState() => _NewsViewBodyState();
}

class _NewsViewBodyState extends State<NewsViewBody> {
  var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

  @override
  void initState() {
    super.initState();
    debugPrint('🔵 NewsViewBody.initState called');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('🔵 NewsViewBody - PostFrameCallback executed');
      _onInit();
    });
  }

  // @override
  // void dispose() {
  //   BlocProvider.of<NewsCubit>(context).close();
  //   super.dispose();
  // }

  void _onInit() async {
    debugPrint('🔵 NewsViewBody._onInit called');
    try {
      final employee = box.get(kEmployeeDataBox);
      debugPrint('🔵 NewsViewBody - employee: ${employee != null}');
      debugPrint('🔵 NewsViewBody - memId: ${employee?.memId}, mCode: ${employee?.mCode}');
      
      if (employee != null) {
        // Use memId if available, otherwise use mCode as fallback, or phone, or default "1"
        String? userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
        debugPrint('🔵 NewsViewBody - userId to use: $userId');
        
        if (userId.isNotEmpty) {
          NewsCubit? cubit;
          try {
            cubit = BlocProvider.of<NewsCubit>(context, listen: false);
            debugPrint('🔵 NewsViewBody - Cubit found: ${cubit != null}');
          } catch (e) {
            debugPrint('❌ NewsCubit not available in _onInit: $e');
            return;
          }
          if (cubit != null && mounted) {
            debugPrint('🔵 NewsViewBody - Calling getAllNews with userId: $userId');
            await cubit.getAllNews(userId);
            debugPrint('🔵 NewsViewBody - getAllNews completed');
          } else {
            debugPrint('⚠️ NewsViewBody - Cubit is null or widget not mounted');
          }
        } else {
          debugPrint('⚠️ NewsViewBody - userId is empty');
        }
      } else {
        debugPrint('⚠️ NewsViewBody - Employee is null');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing NewsViewBody: $e');
      debugPrint('❌ StackTrace: $stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    //  getAllMessages(context);

    // Check if NewsCubit is available in context
    NewsCubit? newsCubit;
    try {
      newsCubit = BlocProvider.of<NewsCubit>(context, listen: false);
    } catch (e) {
      debugPrint('NewsCubit not found in context: $e');
      // If NewsCubit is not available, return empty widget
      return const SizedBox();
    }

    return Container(
      color: kBackgroundColorLight,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: BlocBuilder<NewsCubit, NewsState>(
          builder: (context, state) {
            if (state is FetchSuccessful) {
              if (state.data == null || state.data!.isEmpty) {
                return Padding(
                  padding: EdgeInsets.all(20.w),
                  child: const EmptyWidget(text: "لا توجد أخبار متاحة"),
                );
              }
              
              AllNewsList ta3amemList = state.data!;

              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.data!.length,
                      itemBuilder: (context, index) {
                        if (index >= state.data!.length) {
                          return const SizedBox();
                        }
                        return InkWell(
                          onTap: () {
                            Navigator.pushNamed(context, kNewsDetailsScreenRoute);

                            BlocProvider.of<BottomNavCubit>(context)
                                .getDetails(state.data![index]);
                          },
                          borderRadius: BorderRadius.circular(20.r),
                          child: AllNewsListItem(
                            newsList: ta3amemList[index],
                            itemIndex: index,
                          ),
                        );
                      },
                    ),
                    SizedBox(height: 24.h),
                  ],
                ),
              );
            } else if (state is FetchLoading) {
              return const Center(
                child: CustomLoadingWidget(
                  loadingText: "جاري تحميل الأخبار",
                ),
              );
            } else if (state is FetchFailed) {
              return EmptyWidget(
                text: state.message,
              );
            } else if (state is NewsInitial) {
              // Initial state - show loading or empty
              return const Center(
                child: CustomLoadingWidget(
                  loadingText: "جاري تحميل الأخبار",
                ),
              );
            } else if (box.get(kEmployeeDataBox) == null) {
              final localeNullable = AppLocalizations.of(context);
              final loginText = localeNullable?.translate('you_should_login_first') ?? "يجب تسجيل الدخول أولاً";
              return ErrorText(
                  image: "assets/images/should_login.png",
                  text: loginText);
            } else {
              return const ErrorText(text: "حدث خطأ ما");
            }
          },
        ),
      ),
    );
  }
}
