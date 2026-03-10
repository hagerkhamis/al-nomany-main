import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:gyms/features/personal_account/presentation/manager/cubit/get_profile_cubit.dart';
import 'package:gyms/core/utils/gaps.dart';
import 'package:gyms/core/utils/hex_color.dart';
import 'package:gyms/core/widgets/custom_cached_network_image.dart';

import '../../../../../core/utils/constants.dart';
import '../../../../auth/login/domain/entities/employee_entity.dart';

class ProfileScreenBody extends StatefulWidget {
  const ProfileScreenBody({super.key});

  @override
  State<ProfileScreenBody> createState() => _ProfileScreenBodyState();
}

class _ProfileScreenBodyState extends State<ProfileScreenBody> {
  var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);

  @override
  void initState() {
    _onInit();
    super.initState();
  }

  void _onInit() async {
    final employee = box.get(kEmployeeDataBox);
    debugPrint('🔵 ProfileScreenBody - employee: ${employee != null}');
    debugPrint('🔵 ProfileScreenBody - memId: ${employee?.memId}, mCode: ${employee?.mCode}, phone: ${employee?.phone}');
    
    if (employee != null) {
      // Use memId if available, otherwise use mCode as fallback, or phone, or default "1"
      final userId = employee.memId ?? employee.mCode ?? employee.phone ?? "1";
      debugPrint('🔵 ProfileScreenBody - Calling getProfile with userId: $userId');
      await BlocProvider.of<GetProfileCubit>(context).getProfile(userId);
    } else {
      debugPrint('⚠️ ProfileScreenBody - Employee is null');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<GetProfileCubit, GetProfileState>(
      listener: (context, state) {
        if (state is GetProfileSuccessful) {
          // Save employee data to Hive when getProfile succeeds
          debugPrint('🔵 ProfileScreenBody - Saving employee data to Hive');
          debugPrint('🔵 ProfileScreenBody - memId: ${state.data.data.memId}');
          debugPrint('🔵 ProfileScreenBody - mCode: ${state.data.data.mCode}');
          debugPrint('🔵 ProfileScreenBody - phone: ${state.data.data.phone}');
          debugPrint('🔵 ProfileScreenBody - name: ${state.data.data.name}');
          
          // Employee extends EmployeeEntity, so we can save it directly
          box.put(kEmployeeDataBox, state.data.data);
          
          // Verify what was saved
          final savedEmployee = box.get(kEmployeeDataBox);
          debugPrint('🔵 ProfileScreenBody - Saved employee memId: ${savedEmployee?.memId}');
          debugPrint('🔵 ProfileScreenBody - Saved employee mCode: ${savedEmployee?.mCode}');
          debugPrint('🔵 ProfileScreenBody - Saved employee phone: ${savedEmployee?.phone}');
          debugPrint('🔵 ProfileScreenBody - Saved employee name: ${savedEmployee?.name}');
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: BlocBuilder<GetProfileCubit, GetProfileState>(
          builder: (context, state) {
            if (state is getProfileLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            } else if (state is GetProfileSuccessful) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, kUpdateProfileScreenRoute);
                      },
                      child: Container(
                        // width: MediaQuery.of(context).size.width * .49,
                        height: MediaQuery.of(context).size.height * .30,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: kPrimaryColor),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(
                              //width: MediaQuery.of(context).size.width * .49,
                              height: MediaQuery.of(context).size.height * .006,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: HexColor("#ffee2b"),
                              ),
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * .49,
                              height: MediaQuery.of(context).size.height * .22,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                  color: HexColor("#ffee2b"),
                                  borderRadius: BorderRadius.circular(100)),
                              child: ClipRRect(
                                  borderRadius: BorderRadius.circular(100.0),
                                  child: CustomCashedNetworkImage(
                                    imageUrl: state.data.data.imgPath ?? "",
                                    width:
                                        MediaQuery.of(context).size.width * .48,
                                    height: MediaQuery.of(context).size.height *
                                        .212,
                                  )),
                            ),
                          ],
                        ),
                      ),

                      // Container(
                      //     width: MediaQuery.of(context).size.width * .5,
                      //     height: MediaQuery.of(context).size.height * .25,
                      //     alignment: Alignment.center,
                      //     decoration: BoxDecoration(
                      //         color: kPrimaryColor,
                      //         borderRadius: BorderRadius.circular(100)),
                      //     child: CustomCashedNetworkImage(
                      //       imageUrl: box.get(kEmployeeDataBox) != null
                      //           ? box.get(kEmployeeDataBox)!.image!
                      //           : "",
                      //       width: MediaQuery.of(context).size.width * .45,
                      //       height: MediaQuery.of(context).size.height * .2,
                      //     )),
                    ),
                  ),
                  // Row(
                  //   mainAxisAlignment: MainAxisAlignment.end,
                  //   children: [
                  //     CustomCashedNetworkImage(
                  //       width: 100,
                  //       height: 100,
                  //       imageUrl: box.get(kEmployeeDataBox) != null
                  //           ? box
                  //               .get(kEmployeeDataBox)!
                  //               .empSignature!
                  //           : "",
                  //     ),
                  //   ],
                  // ),

                  Gaps.vGap30,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "الإسـم  : ${state.data.data.name.toString()}",
                        style: TextStyle(
                            //    color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w900),
                      ),
                      Gaps.vGap10,
                      Text(
                        "الكـود  : ${state.data.data.mCode.toString()}",
                        style: TextStyle(
                            //         color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w900),
                      ),
                      Gaps.vGap10,
                      Text(
                        "الفرع : ${state.data.data.branchName.toString()}",
                        style: TextStyle(
                            //    color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w900),
                      ),
                      Gaps.vGap10,
                      Text(
                        "الجـوال : ${state.data.data.phone.toString()}",
                        style: TextStyle(
                            //    color: Colors.white,
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w900),
                      ),
                    ],
                  ),

                  Gaps.vGap10,

                  // state.data.data.qrcodePath != null
                  //     ? CustomCashedNetworkImage(
                  //         imageUrl:
                  //             "${NewApi.imageBaseUrl}${state.data.data.qrcodePath!}",
                  //         width: MediaQuery.of(context).size.width * .55,
                  //         height: MediaQuery.of(context).size.height * .18,
                  //       )
                  //     : const SizedBox(),
                  Gaps.vGap5,
                  CustomCashedNetworkImage(
                    imageUrl: state.data.data.barcodePath ?? "",
                    width: MediaQuery.of(context).size.width * .75,
                    height: MediaQuery.of(context).size.height * .18,
                  ),
                  Gaps.vGap20,
                  // عن التطبيق button
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamed(context, kAboutAppScreenRoute);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        decoration: BoxDecoration(
                          color: kPrimaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "عن التطبيق",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                  // Center(
                  //     child: Padding(
                  //   padding: EdgeInsets.only(bottom: 12.h),
                  //   child: CustomButton(
                  //     onTapAvailable: true,
                  //     buttonText: locale.translate('logout')!,
                  //     buttonTapHandler: () {
                  //       var box = Hive.box<EmployeeEntity>(
                  //           kEmployeeDataBox);
                  //       box.clear();
                  //       Navigator.pushReplacementNamed(
                  //           context, kCodeScreenRoute);
                  //     },
                  //     screenWidth:
                  //         MediaQuery.of(context).size.width * .7,
                  //   ),
                  // )),
                ],
              );
            }

            return const SizedBox();
          },
        ),
      ),
    ),
    );
  }
}
