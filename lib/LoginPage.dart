import 'package:flutter_firebase_practice/BloC/Login_page_bloc.dart';
import 'package:flutter_firebase_practice/BloC/login_page_events.dart';
import 'package:flutter_firebase_practice/BloC/login_page_state.dart';
import 'package:flutter_firebase_practice/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final login = context.read<LoginPageBloc>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase BLoC Login'),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 80, color: Colors.blue),

            const SizedBox(height: 30),

            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            BlocConsumer<LoginPageBloc, LoginState>(
              listener: (context, state) {
                if (state is LoginScussesState) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => const HomeScreen()),
                  );
                }

                if (state is LoginErrorMessageState) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },

              builder: (context, state) {
                return SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton(
                    onPressed: state is LoginLoadingState
                        ? null
                        : () {
                            if (emailController.text.trim().isEmpty ||
                                passwordController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please fill all fields'),
                                ),
                              );

                              return;
                            }

                            login.add(
                              LoginPageEvents(
                                email: emailController.text.trim(),
                                password: passwordController.text,
                              ),
                            );
                          },

                    child: state is LoginLoadingState
                        ? const CircularProgressIndicator()
                        : const Text('LOGIN'),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
