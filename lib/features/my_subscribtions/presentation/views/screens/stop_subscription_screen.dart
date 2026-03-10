import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;
import 'package:gyms/core/utils/constants.dart';
import 'package:gyms/core/utils/functions/setup_service_locator.dart';
import 'package:gyms/core/utils/hex_color.dart';
import 'package:gyms/core/widgets/custom_button.dart';
import 'package:gyms/core/widgets/custom_loading_widget.dart';
import 'package:gyms/core/widgets/custom_simple_app_bar.dart';
import 'package:gyms/core/widgets/custom_request_text_field.dart';
import 'package:gyms/features/my_subscribtions/presentation/manager/stoped_subscribtions_cubit/stoped_subscribtions_cubit.dart';

class StopSubscriptionScreen extends StatefulWidget {
  final String subId;
  final String subTypeFk;
  final String remainingStopDays;

  const StopSubscriptionScreen({
    Key? key,
    required this.subId,
    required this.subTypeFk,
    this.remainingStopDays = "0",
  }) : super(key: key);

  @override
  State<StopSubscriptionScreen> createState() => _StopSubscriptionScreenState();
}

class _StopSubscriptionScreenState extends State<StopSubscriptionScreen> {
  DateTime? _startDate;
  DateTime? _endDate;
  final TextEditingController _daysController = TextEditingController(text: "0");
  final TextEditingController _reasonController = TextEditingController();
  late String _remainingStopDaysDisplay; // أيام الوقف المتبقية للعرض

  @override
  void initState() {
    super.initState();
    _startDate = DateTime.now();
    
    // معالجة القيمة القادمة من الاشتراك
    String remainingDays = "0";
    
    // التحقق من وجود قيمة صحيحة من الاشتراك
    if (widget.remainingStopDays.isNotEmpty) {
      final trimmedValue = widget.remainingStopDays.trim();
      
      // تجاهل القيم غير الصحيحة
      if (trimmedValue.toLowerCase() != "null" && 
          trimmedValue.isNotEmpty &&
          trimmedValue != "") {
        
        // محاولة تحويل القيمة إلى رقم
        final daysInt = int.tryParse(trimmedValue);
        
        if (daysInt != null && daysInt >= 0) {
          // القيمة صحيحة - استخدمها
          remainingDays = trimmedValue;
        } else {
          // القيمة ليست رقماً صحيحاً - استخدم 0
          remainingDays = "0";
          debugPrint('⚠️ Invalid remaining_stop_days value: "$trimmedValue", using 0');
        }
      } else {
        debugPrint('⚠️ remaining_stop_days is null or empty, using 0');
      }
    } else {
      debugPrint('⚠️ remaining_stop_days widget parameter is empty, using 0');
    }
    
    // حفظ القيمة للعرض (دائماً رقم صحيح)
    _remainingStopDaysDisplay = remainingDays;
    
    // تعيين القيمة في الـ controller
    _daysController.text = remainingDays;
    
    debugPrint('🛑 Stop Subscription Screen - initState:');
    debugPrint('   📥 Received remaining_stop_days: "${widget.remainingStopDays}"');
    debugPrint('   ✅ Processed remaining_days: "$remainingDays"');
    debugPrint('   🔢 Days as int: ${int.tryParse(remainingDays) ?? 0}');
    debugPrint('   📝 Controller text: "${_daysController.text}"');
    debugPrint('   🎨 Display text: "$_remainingStopDaysDisplay"');
    
    _calculateEndDate();
    _daysController.addListener(_calculateEndDate);
  }

  @override
  void dispose() {
    _daysController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _calculateEndDate() {
    if (_startDate != null) {
      int days = int.tryParse(_daysController.text) ?? 0;
      // End date = Start date + days
      setState(() {
        _endDate = _startDate!.add(Duration(days: days));
      });
    }
  }

  Future<void> _selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
      _calculateEndDate();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<StopedSubscribtionsCubit>(),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(MediaQuery.of(context).size.height * 0.07),
          child: CustomSimpleAppBar(
            appBarTitle: "وقف الاشتراك",
            backHandler: () => Navigator.pop(context),
          ),
        ),
        body: BlocConsumer<StopedSubscribtionsCubit, StopedSubscribtionsState>(
          listener: (context, state) {
            if (state is StopedSubscribtionsSuccessful) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message.isNotEmpty ? state.message : "تم وقف الاشتراك بنجاح"),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 2),
                ),
              );
              // Wait a bit so the user can see the message
              Future.delayed(const Duration(milliseconds: 1500), () {
                if (mounted) {
                  Navigator.pop(context, true);
                }
              });
            } else if (state is StopedSubscribtionsFailed) {
              // Check if the message actually indicates success (some APIs return success messages with error codes)
              if (state.message.contains("بنجاح") || state.message.contains("تم") || state.message.contains("ok")) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (mounted) {
                    Navigator.pop(context, true);
                  }
                });
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message.isNotEmpty ? state.message : "حدث خطأ أثناء وقف الاشتراك"),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row with Start Date, Days, End Date
                  // Based on screenshot: End Date (left), Days (middle), Start Date (right)
                  // But Arabic RTL: Start (Right), Days (Mid), End (Left)
                  // The screenshot shows labels above inputs.

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Start Date (Right in RTL / First in Logic)
                      Expanded(
                         child: GestureDetector(
                          onTap: () => _selectStartDate(context),
                          child: Column(
                            children: [
                              const Text("بداية وقف الاشتراك",
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 11)),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.green),
                                ),
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.calendar_today, size: 14, color: Colors.green),
                                      const SizedBox(width: 4),
                                      Text(
                                        _startDate != null
                                            ? intl.DateFormat('yyyy-MM-dd').format(_startDate!)
                                            : "",
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Days (Middle)
                      Expanded(
                        child: Column(
                          children: [
                            const Text("ايام الوقف",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue, fontSize: 12)),
                            const SizedBox(height: 4),
                            // عرض أيام الوقف المتبقية
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                "أيام الوقف المتبقية: $_remainingStopDaysDisplay يوم",
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.black87,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              decoration: BoxDecoration(
                                color: HexColor("FFEB3B").withOpacity(0.5),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.blueAccent),
                              ),
                              child: TextField(
                                controller: _daysController,
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 14),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.all(10),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // End Date (Left in RTL / Last in Logic)
                      Expanded(
                        child: Column(
                          children: [
                            const Text("نهاية الوقف",
                                textAlign: TextAlign.center,
                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 12)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.calendar_today, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      _endDate != null
                                          ? intl.DateFormat('yyyy-MM-dd').format(_endDate!)
                                          : "",
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  const Text("سبب الوقف", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  CustomRequestsTextField(
                    controller: _reasonController,
                    hintTextField: "أدخل سبب الوقف",
                    fieldLines: 2,
                    containerHeight: 100,
                  ),

                  const SizedBox(height: 30),
                  state is StopedSubscribtionsLoading
                      ? const Center(child: CustomLoadingWidget())
                      : Center(
                          child: InkWell(
                            onTap: () {
                              if (_startDate == null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("يرجى اختيار تاريخ البدء")));
                                return;
                              }
                              if (_daysController.text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text("يرجى ادخال عدد الايام")));
                                return;
                              }
                              
                              // التحقق من أيام الوقف المتبقية
                              final requestedDays = int.tryParse(_daysController.text) ?? 0;
                              final remainingDays = int.tryParse(_remainingStopDaysDisplay) ?? 0;
                              
                              if (remainingDays <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("ليس لديك أيام وقف متبقية"),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                                return;
                              }
                              
                              if (requestedDays > remainingDays) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text("عدد الأيام المطلوبة ($requestedDays) يتجاوز الأيام المتبقية ($remainingDays)"),
                                    backgroundColor: Colors.red,
                                    duration: const Duration(seconds: 3),
                                  ),
                                );
                                return;
                              }
                              
                              if (requestedDays <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("يرجى إدخال عدد أيام صحيح"),
                                    backgroundColor: Colors.red,
                                    duration: Duration(seconds: 3),
                                  ),
                                );
                                return;
                              }
                              
                              final formattedDate = intl.DateFormat('yyyy-MM-dd').format(_startDate!);
                              final numDays = _daysController.text;
                              final reason = _reasonController.text.isEmpty ? "وقف اشتراك" : _reasonController.text;

                              context.read<StopedSubscribtionsCubit>().stopedSubscribtions(
                                formattedDate,
                                widget.subId,
                                reason,
                                numDays,
                                widget.subTypeFk
                              );
                            },
                            child: Container(
                                width: 200,
                                height: 50,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: kPrimaryColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Text(
                                  "تأكيد الوقف",
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                          ),
                        ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
