import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_event.dart';
import 'package:lottoiq/authentication/auth/auth_state.dart';
import 'package:lottoiq/theme/myColor.dart';

class ResetPasswordPage extends StatefulWidget {
  const ResetPasswordPage({super.key});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController emailController = TextEditingController();
  String? emailError;

  bool isValidEmail(String email) {
    // Simple email regex validation
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return emailRegex.hasMatch(email);
  }

  void _showLoadingDialog() {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (_) =>
          Center(child: CircularProgressIndicator(color: AppColors.iconWhite)),
    );
  }

  void _dismissDialog() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context); // Close loading or alert dialog
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text(
          "Email Sent",
          style: TextStyle(
            color: AppColors.blackText,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: const Text(
          "Check your email for a link to reset your password.",
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pushReplacementNamed(
                context,
                '/login_page',
              ); // Go to login
            },
            child: const Text(
              "OK",
              style: TextStyle(
                color: AppColors.blackText,
                fontSize: 14,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _onSendResetLink() {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        emailError = "Email cannot be empty";
      });
      return;
    }
    if (!isValidEmail(email)) {
      setState(() {
        emailError = "Please enter a valid email address";
      });
      return;
    }
    // Clear previous error
    setState(() {
      emailError = null;
    });

    // Dispatch the reset password event
    context.read<AuthBloc>().add(ResetPasswordRequested(email));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthLoading) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _showLoadingDialog();
              });
            } else {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _dismissDialog();
              });
            }

            if (state is AuthSuccess) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _showSuccessDialog();
              });
            } else if (state is AuthFailure) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.message)));
              });
            }
          },
          builder: (context, state) {
            return Stack(
              children: [
                Positioned.fill(
                  child: Image.asset(
                    'assets/images/home.jpeg',
                    fit: BoxFit.fill,
                    alignment: Alignment.topCenter,
                  ),
                ),
                SingleChildScrollView(
                  child: Container(
                    height: MediaQuery.of(context).size.height,
                    width: double.infinity,
                    color: Colors.transparent,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Reset Password",
                          style: TextStyle(
                            color: AppColors.whiteText,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 50),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          width: 400,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 20),
                              TextField(
                                controller: emailController,
                                style: TextStyle(
                                  color: AppColors.whiteText,
                                  fontSize: 14,
                                ),

                                decoration: InputDecoration(
                                  labelText: 'Enter your email',
                                  labelStyle: TextStyle(
                                    color: AppColors.whiteText,
                                    fontSize: 14,
                                  ),
                                  errorText: emailError,
                                  errorStyle: const TextStyle(
                                    color: Colors.redAccent,
                                  ),
                                ),
                                keyboardType: TextInputType.emailAddress,
                                onChanged: (_) {
                                  if (emailError != null) {
                                    setState(() {
                                      emailError = null;
                                    });
                                  }
                                },
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: _onSendResetLink,
                                child: const Text(
                                  'Send Reset Link',
                                  style: TextStyle(
                                    color: AppColors.blackText,
                                    fontSize: 14,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              TextButton.icon(
                                icon: Icon(
                                  Icons.arrow_back,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/login_page',
                                  );
                                },
                                label: const Text(
                                  'Back to Login',
                                  style: TextStyle(
                                    color: AppColors.whiteText,
                                    fontSize: 14,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
