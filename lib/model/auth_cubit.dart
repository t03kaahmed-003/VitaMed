
import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_states.dart';
import 'auth_repository.dart';

class AuthCubit extends Cubit<AuthStates> {
  final AuthRepository authRepository;

  AuthCubit(this.authRepository) : super(AuthInitialState());

  static AuthCubit get(context) => BlocProvider.of<AuthCubit>(context);

  void login({required String email, required String password}) async {
  emit(LoginLoadingState());
  try {
    final result = await authRepository.authenticate(email, password);
    if (result != null) {
      // Store token securely
      // await storage.write(key: 'token', value: token);
      emit(LoginSuccessState());
    } else {
      emit(FailedToLoginState(message: "Invalid credentials"));
    }
  } catch (error) {
    emit(FailedToLoginState(message: error.toString()));
  }
}

void logout() {
  emit(AuthInitialState());
}

}

