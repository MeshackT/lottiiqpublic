import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_event.dart';
import 'package:lottoiq/authentication/auth/auth_state.dart';
import 'package:lottoiq/theme/myColor.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  late final AnimationController _rotationController;

  // Track if the loading dialog is currently shown
  // bool _isLoadingDialogVisible = false;
  bool _isLoggingIn = false;

  @override
  void initState() {
    super.initState();

    _rotationController = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    )..repeat(); // Repeats indefinitely
  }

  @override
  void dispose() {
    _rotationController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // void _showLoadingDialog() {
  //   showDialog(
  //     barrierDismissible: false,
  //     context: context,
  //     builder: (_) =>
  //         Center(child: CircularProgressIndicator(color: AppColors.iconWhite)),
  //   );
  // }
  //
  // void _dismissDialog() {
  //   if (Navigator.canPop(context)) {
  //     Navigator.pop(context); // Close loading or alert dialog
  //   }
  // }

  // Simple email format validation
  bool _isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
    return emailRegex.hasMatch(email);
  }

  // Show error dialog
  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text(
          "Invalid Input",
          style: TextStyle(
            fontSize: 14,
            color: AppColors.blackText,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(
            color: AppColors.blackText,
            fontSize: 14,
            fontWeight: FontWeight.normal,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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

  void _onLoginPressed() {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty) {
      _showErrorDialog("Email cannot be empty.");
      return;
    }
    if (!_isValidEmail(email)) {
      _showErrorDialog("Please enter a valid email address.");
      return;
    }
    if (password.isEmpty) {
      _showErrorDialog("Password cannot be empty.");
      return;
    }

    // If all validations pass, trigger login event
    context.read<AuthBloc>().add(LoginRequested(email, password));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is AuthLoading) {
              setState(() {
                _isLoggingIn = true;
              });
            } else {
              setState(() {
                _isLoggingIn = false;
              });
            }

            if (state is AuthSuccess) {
              Navigator.pushReplacementNamed(context, '/home');
            } else if (state is AuthFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: AppColors.pBlackOpacity,
                  content: Text(
                    state.message,
                    style: TextStyle(fontSize: 12, color: AppColors.whiteText),
                  ),
                ),
              );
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
                          "Log In",
                          style: TextStyle(
                            color: AppColors.whiteText,
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        AnimatedBuilder(
                          animation: _rotationController,
                          builder: (context, child) {
                            return Transform.rotate(
                              angle:
                                  _rotationController.value * 2 * 3.1415926535,
                              child: child,
                            );
                          },
                          child: Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: AppColors.pGreyOpacityDarkCard,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/IQ.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),
                        Container(
                          margin: const EdgeInsets.all(10.0),
                          decoration: BoxDecoration(
                            color: AppColors.pGreyOpacityDarkCard,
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
                              const SizedBox(height: 20),
                              ElevatedButton(
                                onPressed: _isLoggingIn
                                    ? null
                                    : _onLoginPressed,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.iconWhite,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 12,
                                  ),
                                ),
                                child: _isLoggingIn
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
                                        'Login',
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
                                    '/register_page',
                                  );
                                },
                                child: const Text(
                                  'Register',
                                  style: TextStyle(
                                    color: AppColors.whiteText,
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
                                    '/reset_page',
                                  );
                                },
                                child: const Text(
                                  'Forgot your password? Click here',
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
