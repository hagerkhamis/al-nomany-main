import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../../../core/locale/app_localizations.dart';
import '../../../../../../core/utils/commons.dart';
import '../../../../../../core/utils/constants.dart';
import '../../../../../../core/utils/functions/validation_mixin.dart';
import '../../../../../../core/widgets/custom_button.dart';
import '../../../../../../core/widgets/custom_login_text_field.dart';
import '../../../domain/entities/employee_entity.dart';
import '../../manger/login_cubit.dart';

class LoginViewForm extends StatefulWidget {
  const LoginViewForm({super.key});

  @override
  State<LoginViewForm> createState() => _LoginViewFormState();
}

class _LoginViewFormState extends State<LoginViewForm> with ValidationMixin {
  Future<String> _getLocalFilePath(String filename) async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$filename';
  }

  Future<void> _downloadAndSaveImage(String url, String savePath) async {
    try {
      final dio = Dio();
      await dio.download(url, savePath);
    } catch (e) {
      print('Download failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    late AppLocalizations locale;
    locale = AppLocalizations.of(context)!;

    return BlocListener<LoginCubit, LoginState>(
      listener: (context, state) async {
        if (state is LoginSuccessful) {
          var box = Hive.box<EmployeeEntity>(kEmployeeDataBox);
          debugPrint('🔵 Login - Saving employee to Hive');
          debugPrint('🔵 Login - memId: ${state.user.data.memId}');
          debugPrint('🔵 Login - mCode: ${state.user.data.mCode}');
          debugPrint('🔵 Login - phone: ${state.user.data.phone}');
          debugPrint('🔵 Login - name: ${state.user.data.name}');
          debugPrint('🔵 Login - data type: ${state.user.data.runtimeType}');
          box.put(kEmployeeDataBox, state.user.data);
          
          // Verify what was saved
          final savedEmployee = box.get(kEmployeeDataBox);
          debugPrint('🔵 Login - Saved employee memId: ${savedEmployee?.memId}');
          debugPrint('🔵 Login - Saved employee mCode: ${savedEmployee?.mCode}');
          debugPrint('🔵 Login - Saved employee phone: ${savedEmployee?.phone}');
          debugPrint('🔵 Login - Saved employee name: ${savedEmployee?.name}');
          
          final imageUrl = state.user.data.barcodePath;
          await Hive.openBox('local_storage');

          if (imageUrl != null && imageUrl.isNotEmpty) {
            final filePath = await _getLocalFilePath('barcode.png');
            await _downloadAndSaveImage(imageUrl, filePath);
            await Hive.box('local_storage').put('barcode_path', filePath);
          }
          
          Navigator.pushReplacementNamed(context, kBottomNavRoute,
              arguments: 0);
          Commons.showToast(context, message: "تم التسجيل بنجاح");
        } else if (state is LoginFailed) {
          Commons.showToast(context, message: state.message);
        }
      },
      child: Column(
        children: [
          Text(
            locale.translate("login")!,
            style: TextStyle(
                color: kPrimaryColor,
                fontSize: 17.sp,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(
            height: 25,
          ),
          Form(
            key: formKey,
            child: Padding(
              padding: const EdgeInsets.only(right: 0.0, left: 0),
              child: Column(
                children: [
                  CustomLoginTextField(
                    key: const Key('phone'),
                    imagePath: "assets/icon/card.png",
                    controller: phoneController,
                    stringInTextField: locale.translate('id_number')!,
                    obscureText: false,
                    textInputType: TextInputType.number,
                    validator: validateUserPhone,
                  ),
                  CustomLoginTextField(
                    key: const Key('password'),
                    imagePath: "assets/icon/lock_icon.png",
                    controller: passwordController,
                    stringInTextField: locale.translate('password')!,
                    obscureText: true,
                    textInputType: TextInputType.text,
                    validator: validatePassWord,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 25,
          ),
          BlocBuilder<LoginCubit, LoginState>(
            builder: (context, state) {
              debugPrint('🔐 LoginViewForm - Current state: ${state.runtimeType}');
              debugPrint('🔐 LoginViewForm - Is LoginLoading: ${state is LoginLoading}');
              debugPrint('🔐 LoginViewForm - Is LoginInitial: ${state is LoginInitial}');
              
              if (state is LoginLoading) {
                return CircularProgressIndicator(
                  color: kPrimaryColor,
                );
              }
              
              return CustomButton(
                onTapAvailable: true,
                buttonText: locale.translate('login')!,
                buttonTapHandler: () async {
                  if (formKey.currentState!.validate()) {
                    BlocProvider.of<LoginCubit>(context).getUserData(
                        phoneController.text, passwordController.text);
                  }
                },
                screenWidth: MediaQuery.of(context).size.width * .50,
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(
              left: 20.0,
              // top: 20,
              bottom: 10,
              right: 20,
            ),
            child: Align(
              alignment: locale.isEnLocale
                  ? Alignment.bottomLeft
                  : Alignment.bottomRight,
              child: TextButton(
                child: Text(
                  locale.translate('don’t_have_account?')!,
                  style: TextStyle(
                    fontSize: 12,
                    color: kPrimaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () {
                  Navigator.pushNamed(context, kRegisterScreen);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
