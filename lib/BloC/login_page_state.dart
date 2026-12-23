abstract class LoginState {}

class LoginIntialState extends LoginState {}

class LoginLoadingState extends LoginState {}

class LoginScussesState extends LoginState {}

class LoginErrorMessageState extends LoginState {
  final String message;

  LoginErrorMessageState({required this.message});
}
