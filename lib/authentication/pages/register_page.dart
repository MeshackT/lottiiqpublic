import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_event.dart';
import 'package:lottoiq/authentication/auth/auth_state.dart';
import 'package:lottoiq/theme/myColor.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool _isRegistering = false;

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return emailRegex.hasMatch(email);
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.pBlackOpacity,
        content: Text(
          message,
          style: TextStyle(
            color: AppColors.whiteText,
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
        ),
      ),
    );
  }

  void _onRegister() {
    final email = emailController.text.trim();
    final username = nameController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();

    if (username.isEmpty) {
      _showErrorSnackBar('Please enter your user name.');
      return;
    }
    if (email.isEmpty) {
      _showErrorSnackBar('Please enter your email.');
      return;
    }
    if (!_isValidEmail(email)) {
      _showErrorSnackBar('Please enter a valid email address.');
      return;
    }
    if (password.isEmpty) {
      _showErrorSnackBar('Please enter a password.');
      return;
    }
    if (confirmPassword.isEmpty) {
      _showErrorSnackBar('Please confirm your password.');
      return;
    }
    if (password != confirmPassword) {
      _showErrorSnackBar('Passwords do not match.');
      return;
    }

    context.read<AuthBloc>().add(RegisterRequested(email, password, username));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthLoading) {
              setState(() {
                _isRegistering = true;
              });
            } else {
              setState(() {
                _isRegistering = false;
              });
            }

            if (state is AuthSuccess) {
              Navigator.pushReplacementNamed(context, '/home');
            } else if (state is AuthFailure) {
              _showErrorSnackBar(state.message);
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
                          "Register",
                          style: TextStyle(
                            color: AppColors.whiteText,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 50),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          width: 400,
                          child: Column(
                            children: [
                              const SizedBox(height: 20),
                              TextField(
                                controller: nameController,
                                style: TextStyle(
                                  color: AppColors.whiteText,
                                  fontSize: 14,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Username',
                                  labelStyle: TextStyle(
                                    color: AppColors.whiteText,
                                    fontSize: 14,
                                  ),
                                ),
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: emailController,
                                style: TextStyle(
                                  color: AppColors.whiteText,
                                  fontSize: 14,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                  labelStyle: TextStyle(
                                    color: AppColors.whiteText,
                                    fontSize: 14,
                                  ),
                                ),
                                keyboardType: TextInputType.emailAddress,
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: passwordController,
                                style: TextStyle(
                                  color: AppColors.whiteText,
                                  fontSize: 14,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Password',
                                  labelStyle: TextStyle(
                                    color: AppColors.whiteText,
                                    fontSize: 14,
                                  ),
                                ),
                                obscureText: true,
                              ),
                              const SizedBox(height: 16),
                              TextField(
                                controller: confirmPasswordController,
                                style: TextStyle(
                                  color: AppColors.whiteText,
                                  fontSize: 14,
                                ),
                                decoration: const InputDecoration(
                                  labelText: 'Confirm Password',
                                  labelStyle: TextStyle(
                                    color: AppColors.whiteText,
                                    fontSize: 14,
                                  ),
                                ),
                                obscureText: true,
                              ),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _isRegistering ? null : _onRegister,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.iconWhite,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 12,
                                  ),
                                ),
                                child: _isRegistering
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 1,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                AppColors.iconBlack,
                                              ),
                                        ),
                                      )
                                    : const Text(
                                        'Register',
                                        style: TextStyle(
                                          color: AppColors.blackText,
                                          fontSize: 14,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ),
                              ),
                              const SizedBox(height: 20),
                              TextButton(
                                onPressed: () {
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/login_page',
                                  );
                                },
                                child: const Text(
                                  'Already have an account? Login',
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
