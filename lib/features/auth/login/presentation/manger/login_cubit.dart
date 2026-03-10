// ignore: depend_on_referenced_packages
import 'package:bloc/bloc.dart';
import 'package:gyms/features/auth/login/data/models/login_model/login_model/employee_model.dart';

import '../../domain/use_cases/login_use_case.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final LoginUseCase loginRequest;
  bool isLoading = false;

  LoginCubit(this.loginRequest) : super(LoginInitial()) {
    print('🔐 LoginCubit - Initialized with LoginInitial state');
  }

  Future<void> getUserData(String phone, String password) async {
    print('🔐 LoginCubit - getUserData called');
    print('🔐 LoginCubit - Phone: $phone (length: ${phone.length})');
    print('🔐 LoginCubit - Password: ${password.isNotEmpty ? "***" : "empty"} (length: ${password.length})');
    print('🔐 LoginCubit - Phone and Password are same: ${phone == password}');
    
    emit(const LoginLoading());
    final result = await loginRequest.call(phone, password);

    emit(result.fold(LoginFailed.new, LoginSuccessful.new));
  }
}
