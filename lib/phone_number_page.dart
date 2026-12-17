import 'package:flutter_firebase_practice/auth_header.dart';
import 'package:flutter_firebase_practice/authentication_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'otp_page.dart';

class PhonePage extends StatefulWidget {
  const PhonePage({super.key});

  @override
  State<PhonePage> createState() => _PhonePageState();
}

class _PhonePageState extends State<PhonePage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AuthenticationProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const AuthHeader(
                    icon: Icons.phone_android,
                    title: 'Phone Verification',
                    subtitle: "Enter your phone number and we'll send you a verification code",
                  ),
                  const SizedBox(height: 32),
                  AuthTextField(
                    label: 'Phone Number',
                    icon: Icons.phone_outlined,
                    prefixText: '+92 ',
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    validator: (v) => (v == null || v.length < 10)
                        ? 'Enter a valid phone number'
                        : null,
                  ),
                  const SizedBox(height: 28),
                  PrimaryButton(
                    text: 'Send OTP',

                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        final success = await provider.sendOtp(
                          phoneNumber: _phoneController.text.trim(),
                        );

                        if (!context.mounted) return;

                        if (success) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  OtpPage(phone: _phoneController.text.trim()),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                provider.errorMessage ?? 'Failed to send OTP',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
