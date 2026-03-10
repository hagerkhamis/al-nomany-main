import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/features/offers/presentation/manager/news_cubit/offers_cubit.dart';
import 'package:gyms/features/offers/presentation/views/widgets/argyment.dart';
import 'package:hive/hive.dart';
import 'package:gyms/core/widgets/empty_widget.dart';

import '../../../../../../core/locale/app_localizations.dart';
import '../../../../../../core/utils/constants.dart';
import '../../../../../../core/widgets/custom_loading_widget.dart';
import '../../../../../../core/widgets/error_text.dart';
import '../../../../auth/login/domain/entities/employee_entity.dart';
import '../../../data/models/my_messages_model/offers.dart';
import 'all_offers_list_item.dart';

// ignore: must_be_immutable
class OffersViewBody extends StatefulWidget {
  final bool home;

  const OffersViewBody({super.key, this.home = false});

  @override
  State<OffersViewBody> createState() => _OffersViewBodyState();
}

class _OffersViewBodyState extends State<OffersViewBody> {
  var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

  @override
  void initState() {
    super.initState();
    debugPrint('🔵 OffersViewBody.initState called, home: ${widget.home}');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      debugPrint('🔵 OffersViewBody - PostFrameCallback executed');
      _onInit();
    });
  }

  void _onInit() async {
    debugPrint('🔵 OffersViewBody._onInit called');
    try {
      final employee = box.get(kEmployeeDataBox);
      debugPrint('🔵 OffersViewBody - employee: ${employee != null}');
      debugPrint('🔵 OffersViewBody - memId: ${employee?.memId}, mCode: ${employee?.mCode}');
      
      if (employee != null) {
        // Use memId if available, otherwise use mCode as fallback, or phone, or default "1"
        String? userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
        debugPrint('🔵 OffersViewBody - userId to use: $userId');
        
        if (userId.isNotEmpty) {
          OffersCubit? cubit;
          try {
            cubit = BlocProvider.of<OffersCubit>(context, listen: false);
            debugPrint('🔵 OffersViewBody - Cubit found: ${cubit != null}');
          } catch (e) {
            debugPrint('❌ OffersCubit not available in _onInit: $e');
            return;
          }
          if (cubit != null && mounted) {
            debugPrint('🔵 OffersViewBody - Calling getAllOffers with userId: $userId');
            await cubit.getAllOffers(userId);
            debugPrint('🔵 OffersViewBody - getAllOffers completed');
          } else {
            debugPrint('⚠️ OffersViewBody - Cubit is null or widget not mounted');
          }
        } else {
          debugPrint('⚠️ OffersViewBody - userId is empty');
        }
      } else {
        debugPrint('⚠️ OffersViewBody - Employee is null');
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error initializing OffersViewBody: $e');
      debugPrint('❌ StackTrace: $stackTrace');
    }
  }

  @override
  Widget build(BuildContext context) {
    //  getAllMessages(context);

    // Check if OffersCubit is available in context
    OffersCubit? offersCubit;
    try {
      offersCubit = BlocProvider.of<OffersCubit>(context, listen: false);
    } catch (e) {
      debugPrint('OffersCubit not found in context: $e');
      // If OffersCubit is not available, return empty widget
      return const SizedBox();
    }

    return Padding(
      padding: const EdgeInsets.only(left: 10, right: 10),
      child: BlocBuilder<OffersCubit, OffersState>(
        builder: (context, state) {
          if (state is FetchSuccessful) {
            if (state.data == null || state.data!.isEmpty) {
              return const EmptyWidget(text: "لا توجد عروض متاحة");
            }
            
            AllOffersList offersList = state.data!;
            final itemCount = widget.home
                ? (state.data!.length > 3 ? 3 : state.data!.length)
                : state.data!.length;

            return ListView.builder(
              shrinkWrap: true,
              physics: const BouncingScrollPhysics(),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index >= offersList.length) {
                  return const SizedBox();
                }
                return InkWell(
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      kOffersDetailsScreenRoute,
                      arguments: offerDetails(
                        list: state.data,
                        index: index,
                      ),
                    ).then((result) {
                      // Do something with the result, if needed
                      final employee = box.get(kEmployeeDataBox);
                      if (employee != null) {
                        final userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
                        if (userId.isNotEmpty) {
                          BlocProvider.of<OffersCubit>(context).getAllOffers(userId);
                        }
                      }
                    });
                  },
                  child: AllOffersListItem(
                    home: widget.home,
                    offersList: offersList[index],
                    itemIndex: index,
                  ),
                );
              },
            );
          } else if (state is FetchLoading) {
            return const Center(
              child: CustomLoadingWidget(
                loadingText: "جاري تحميل العروض",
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
                loadingText: "جاري تحميل العروض",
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
    );
  }
}
