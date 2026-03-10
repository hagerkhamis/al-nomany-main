import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/hex_color.dart';
import 'package:gyms/core/widgets/custom_loading_widget.dart';
import 'package:gyms/core/widgets/custom_simple_app_bar.dart';
import 'package:gyms/core/widgets/error_text.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';
import 'package:gyms/features/personal_account/presentation/manager/member_points_cubit/member_points_cubit.dart';
import 'package:gyms/features/personal_account/presentation/manager/member_points_cubit/member_points_state.dart';
import 'package:hive/hive.dart';

class MemberPointsHistoryView extends StatelessWidget {
  const MemberPointsHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final employee = box.get(kEmployeeDataBox);
    debugPrint("🔵 MemberPointsHistoryView - employee: ${employee != null}");
    debugPrint("🔵 MemberPointsHistoryView - memId: ${employee?.memId}, mCode: ${employee?.mCode}, phone: ${employee?.phone}");
    
    final memId = employee?.memId ?? employee?.mCode ?? employee?.phone ?? "1";
    debugPrint("🔵 MemberPointsHistoryView - Using userId: $memId");

    return BlocProvider(
      create: (context) => getIt<MemberPointsCubit>()..getMemberPointsHistory(memId.toString()),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(MediaQuery.of(context).size.height * 0.07),
          child: CustomSimpleAppBar(
            appBarTitle: "سجل النقاط",
            backHandler: () => Navigator.pop(context),
          ),
        ),
        body: const MemberPointsHistoryBody(),
      ),
    );
  }
}

class MemberPointsHistoryBody extends StatelessWidget {
  const MemberPointsHistoryBody({super.key});

  @override
  Widget build(BuildContext context) {
    var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
    final employee = box.get(kEmployeeDataBox);
    final memId = employee?.memId ?? employee?.mCode ?? employee?.phone ?? "1";
    final memCode = employee?.mCode?.toString() ?? "";

    return BlocConsumer<MemberPointsCubit, MemberPointsState>(
      listener: (context, state) {
        if (state is MemberPointsSuccess) {
          if (state.activationMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.activationMessage!)),
            );
          } else if (state.activationError != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.activationError!)),
            );
          }
        }
      },
      builder: (context, state) {
        if (state is MemberPointsLoading) {
          return const Center(child: CustomLoadingWidget(loadingText: "جاري تحميل البيانات"));
        } else if (state is MemberPointsFailure) {
          return Center(child: ErrorText(text: state.error));
        } else if (state is MemberPointsSuccess) {
          final pointsData = state.data;
          final history = pointsData.history ?? [];
          
          debugPrint("🎨 UI - Rendering MemberPointsSuccess");
          debugPrint("🎨 UI - currentPoints: ${pointsData.currentPoints}");
          debugPrint("🎨 UI - pointsValue: ${pointsData.pointsValue}");
          debugPrint("🎨 UI - history length: ${history.length}");
          debugPrint("🎨 UI - totalRecords: ${pointsData.totalRecords}");

          return Column(
            children: [
              // Top Header with Points and Activate Button
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Points Info (Right)
                    Row(
                      children: [
                        const Text("النقاط الصالحة : ",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        Text(pointsData.currentPoints ?? "0",
                            style: TextStyle(color: kPrimaryColor, fontWeight: FontWeight.bold, fontSize: 18)),
                      ],
                    ),
                    // Activate Points Button (Left)
                    ElevatedButton(
                      onPressed: state.isActivating 
                        ? null 
                        : () => context.read<MemberPointsCubit>().activateMemberPoints(memId),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPrimaryColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: state.isActivating 
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("تفعيل النقاط", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              // Table Header
              Container(
                color: HexColor("212121"), // Dark Header
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  children: [
                      _buildHeaderCell("#", 1),
                      _buildHeaderCell("التاريخ", 2),
                      _buildHeaderCell("كود العميل", 2),
                      _buildHeaderCell("نوع العملية", 2),
                      _buildHeaderCell("عدد النقاط", 2),
                      _buildHeaderCell("كيفية الزيادة", 3),
                      _buildHeaderCell("صلاحية النقاط", 2),
                      _buildHeaderCell("نوع الإشتراك", 2, isLast: true),
                  ],
                ),
              ),

              // List
              Expanded(
                child: history.isEmpty 
                ? const Center(child: Text("لا يوجد سجلات نقاط"))
                : ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final item = history[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: index.isEven ? HexColor("f44336").withOpacity(0.8) : HexColor("f44336").withOpacity(0.9), // Redish rows
                        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.3))),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          _buildCell("${index + 1}", 1, isIndex: true),
                          _buildCell(item.dateFormatted ?? "", 2),
                          _buildCell(memCode, 2),
                          _buildCell(item.actionType ?? "", 2),
                          _buildCell(item.points ?? "", 2),
                          _buildCell(item.actionName ?? "", 3),
                          _buildCell(item.deadlineDate ?? "", 2),
                          _buildCell(item.subscriptionType ?? "", 2, isLast: true),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildHeaderCell(String text, int flex, {bool isLast = false}) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: BoxDecoration(
          border: isLast ? null : Border(left: BorderSide(color: Colors.white.withOpacity(0.5), width: 1.0)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 10),
        ),
      ),
    );
  }

  Widget _buildCell(String text, int flex, {bool isIndex = false, bool isLast = false}) {
    return Expanded(
      flex: flex,
      child: Container(
        decoration: BoxDecoration(
          border: isLast ? null : Border(left: BorderSide(color: Colors.white.withOpacity(0.5), width: 1.0)),
        ),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
