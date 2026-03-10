import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/features/classes/presentation/manager/classes_cubit.dart';
import 'package:gyms/features/classes/presentation/views/widgets/class_item.dart';
import 'package:hive/hive.dart';
import 'package:gyms/features/auth/login/domain/entities/employee_entity.dart';

class ClassesView extends StatelessWidget {
  const ClassesView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ClassesCubit>(),
      child: const ClassesViewBody(),
    );
  }
}

class ClassesViewBody extends StatefulWidget {
  const ClassesViewBody({Key? key}) : super(key: key);

  @override
  State<ClassesViewBody> createState() => _ClassesViewBodyState();
}

class _ClassesViewBodyState extends State<ClassesViewBody> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String branchId;
  int _currentIndex = 0;

  // Map tab index to classType
  final Map<int, String> _classTypes = {
    0: "3", // Men
    1: "2", // Women
    2: "1", // Kids
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    
    // Get Branch ID
    try {
      var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
      if (box.isNotEmpty) {
        // Assuming the first one is the logged in user
        // Or if using box.get(kEmployeeDataBox)
        // Let's try getting by key if typical pattern, else values.first
        var emp = box.get('user_data') ?? box.get(kEmployeeDataBox) ?? (box.isNotEmpty ? box.values.first : null);
        branchId = emp?.branchIdFk ?? "1";
      } else {
        branchId = "1";
      }
    } catch (e) {
      branchId = "1";
    }

    _fetchClasses(0);

    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && _tabController.index != _currentIndex) {
        setState(() {
          _currentIndex = _tabController.index;
        });
        _fetchClasses(_currentIndex);
      }
    });
  }
  
  void _fetchClasses(int index) {
      final type = _classTypes[index] ?? "3";
      context.read<ClassesCubit>().fetchClasses(branchId: branchId, classType: type);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColorLight,
      appBar: AppBar(
        title: Text(
          "الكلاسات",
          style: TextStyle(
            color: kTextColorDark, 
            fontWeight: FontWeight.bold,
            fontSize: 20.sp,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(8.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(Icons.arrow_back_ios_new, color: kTextColorDark, size: 18.sp),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(50.h),
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25.r),
              boxShadow: [
                 BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: kBackgroundColor,
              unselectedLabelColor: kTextColor,
              indicator: BoxDecoration(
                borderRadius: BorderRadius.circular(25.r),
                color: kPrimaryColor,
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
              onTap: (index) {
                if (_currentIndex != index) {
                   setState(() {
                     _currentIndex = index;
                   });
                   _fetchClasses(index);
                }
              },
              tabs: const [
                Tab(text: "رجال"),
                Tab(text: "سيدات"),
                Tab(text: "أطفال"),
              ],
            ),
          ),
        ),
      ),
      body: BlocBuilder<ClassesCubit, ClassesState>(
        builder: (context, state) {
          if (state is ClassesLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ClassesFailure) {
            return Center(child: Text(state.errMessage));
          } else if (state is ClassesSuccess) {
            if (state.classes.isEmpty) {
               return Center(
                 child: Column(
                   mainAxisAlignment: MainAxisAlignment.center,
                   children: [
                     Icon(Icons.calendar_today_outlined, size: 60.sp, color: kTextColorLight),
                     SizedBox(height: 16.h),
                     Text(
                       "لا توجد كلاسات متاحة",
                       style: TextStyle(color: kTextColor, fontSize: 16.sp),
                     ),
                   ],
                 ),
               );
            }
            return ListView.builder(
              padding: EdgeInsets.all(16.r),
              itemCount: state.classes.length,
              itemBuilder: (context, index) {
                return ClassItem(apiClass: state.classes[index]);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
