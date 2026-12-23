import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_firebase_practice/BloC/login_page_events.dart';
import 'package:flutter_firebase_practice/BloC/login_page_state.dart';

class LoginPageBloc extends Bloc<LoginPageEvents, LoginState> {
  final FirebaseAuth auth;

  LoginPageBloc({required this.auth}) : super(LoginIntialState()) {
    on<LoginPageEvents>((event, emit) async {
      emit(LoginLoadingState());

      try {
        await auth.signInWithEmailAndPassword(
          email: event.email.trim(),
          password: event.password,
        );
        emit(LoginScussesState());
      } on FirebaseAuthException catch (e) {
        String errorMessage;

        switch (e.code) {
          case 'user-not-found':
            errorMessage = 'User not found';

          case 'wrong-password':
            errorMessage = 'Incorrect password';

          case 'invalid-email':
            errorMessage = 'Invalid email address';

          case 'invalid-credential':
            errorMessage = 'Invalid email or password';

          case 'user-disabled':
            errorMessage = 'This account has been disabled';

          default:
            errorMessage = e.message ?? 'Login failed';
        }

        emit(LoginErrorMessageState(message: errorMessage));
      } catch (e) {
        emit(
          LoginErrorMessageState(
            message: 'Something went wrong. Please try again.',
          ),
        );
      }
    });
  }
}
