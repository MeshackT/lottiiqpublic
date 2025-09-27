import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottoiq/adMobsGoogle/ad_cubit/ad_cubit.dart';
import 'package:lottoiq/authentication/auth/auth_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_event.dart';
import 'package:lottoiq/authentication/auth/auth_state.dart';
import 'package:lottoiq/theme/myColor.dart';
import 'package:url_launcher/url_launcher.dart';

class MyProfile extends StatefulWidget {
  const MyProfile({super.key});

  @override
  State<MyProfile> createState() => _MyProfileState();
}

class _MyProfileState extends State<MyProfile> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(FetchUserDetailsRequested());

    // Trigger animation after build
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() {
          _visible = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthInitial) {
          // Navigate to login screen after logout
          Navigator.pushNamedAndRemoveUntil(
            context,
            '/login_page',
            (route) => false,
          );
        }
      },
      child: SafeArea(
        child: Scaffold(
          body: Stack(
            children: [
              // Background image
              Positioned.fill(
                child: Image.asset(
                  'assets/images/home.jpeg',
                  fit: BoxFit.fill,
                  alignment: Alignment.topCenter,
                ),
              ),

              // Foreground scrollable content
              SingleChildScrollView(
                child: Container(
                  height: MediaQuery.of(context).size.height,
                  width: double.infinity,
                  color: Colors.transparent,
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pushReplacementNamed(context, '/home');
                        },
                        icon: Icon(
                          Icons.arrow_back,
                          color: AppColors.iconWhite,
                        ),
                        label: Text(
                          "Back",
                          style: TextStyle(
                            color: AppColors.whiteText,
                            fontSize: 14,
                            fontWeight: FontWeight.normal,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Profile Information",
                            style: TextStyle(
                              color: AppColors.whiteText,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 50),

                          // Animated container with fade & size animation
                          AnimatedOpacity(
                            duration: const Duration(milliseconds: 600),
                            opacity: _visible ? 1.0 : 0.0,
                            curve: Curves.easeInOut,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 2000),
                              curve: Curves.easeInOut,
                              margin: EdgeInsets.symmetric(
                                horizontal: _visible ? 10 : 60,
                              ),
                              width: _visible ? 400 : 320,
                              padding: EdgeInsets.symmetric(
                                horizontal: _visible ? 10 : 40,
                                vertical: _visible ? 10 : 50,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.pWhiteOpacity,
                                borderRadius: BorderRadius.circular(
                                  _visible ? 15 : 40,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(height: 20),
                                  Container(
                                    width: 150,
                                    height: 150,
                                    decoration: BoxDecoration(
                                      color: AppColors.pGreyOpacityDarkCard,
                                      borderRadius: BorderRadius.circular(50),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.asset(
                                        'assets/images/IQ.png',
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),

                                  // Show loader or user info *inside* here
                                  BlocBuilder<AuthBloc, AuthState>(
                                    builder: (context, state) {
                                      if (state is AuthLoading) {
                                        return const Center(
                                          child: CircularProgressIndicator(),
                                        );
                                      } else if (state
                                          is AuthUserDetailsLoaded) {
                                        return Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              state.name,
                                              style: TextStyle(
                                                color: AppColors.blackText,
                                                fontSize: 12,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            Text(
                                              state.email,
                                              style: TextStyle(
                                                color: AppColors.blackText,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        );
                                      } else if (state is AuthFailure) {
                                        return Text(
                                          "Error: ${state.message}",
                                          style: TextStyle(
                                            color: AppColors.blackText,
                                            fontSize: 12,
                                          ),
                                        );
                                      } else {
                                        return const SizedBox();
                                      }
                                    },
                                  ),

                                  const SizedBox(height: 20),
                                  ElevatedButton(
                                    onPressed: () {
                                      context.read<AuthBloc>().add(
                                        LogoutRequested(),
                                      );
                                    },
                                    child: const Text(
                                      'Sign Out',
                                      style: TextStyle(
                                        color: AppColors.greenText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  TextButton(
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (BuildContext dialogContext) {
                                          return AlertDialog(
                                            title: Text(
                                              "Confirm Deletion",
                                              style: TextStyle(
                                                color: AppColors.redText,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            content: Text(
                                              "Are you sure you want to permanently delete your account? This action cannot be undone.",
                                              style: TextStyle(
                                                color: AppColors.redText,
                                                fontSize: 14,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(
                                                    dialogContext,
                                                  ).pop();
                                                },
                                                child: const Text(
                                                  "Cancel",
                                                  style: TextStyle(
                                                    color: AppColors.greenText,
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.normal,
                                                  ),
                                                ),
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(
                                                    dialogContext,
                                                  ).pop();
                                                  context.read<AuthBloc>().add(
                                                    DeleteAccountRequested(),
                                                  );
                                                },
                                                child: const Text(
                                                  "Delete",
                                                  style: TextStyle(
                                                    color: AppColors.redText,
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.normal,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      );
                                    },
                                    child: const Text(
                                      'Delete My Account',
                                      style: TextStyle(
                                        color: AppColors.redText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  TextButton.icon(
                                    icon: Icon(
                                      Icons.info,
                                      color: AppColors.iconGreen,
                                    ),
                                    onPressed: () async {
                                      final url = Uri.parse(
                                        'https://github.com/MeshackT/Policies/blob/main/lottIQ%20policy',
                                      );
                                      if (await canLaunchUrl(url)) {
                                        await launchUrl(
                                          url,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              'Could not open the policy link',
                                              style: TextStyle(
                                                color: AppColors.whiteText,
                                                fontSize: 12,
                                                fontWeight: FontWeight.normal,
                                              ),
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                    label: Text(
                                      'Terms & Conditions',
                                      style: TextStyle(
                                        color: AppColors.redText,
                                        fontSize: 12,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          BlocBuilder<AdCubit, List<BannerAd?>>(
                            builder: (context, banners) {
                              if (banners.isEmpty ||
                                  banners.any((ad) => ad == null)) {
                                return const SizedBox.shrink();
                              }
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    color: Colors.transparent,
                                    width: banners[3]!.size.width.toDouble(),
                                    height: banners[3]!.size.height.toDouble(),
                                    child: AdWidget(ad: banners[3]!),
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.center,
                            child: Text(
                              "App version 3.0.1",
                              style: TextStyle(
                                color: AppColors.whiteText,
                                fontSize: 14,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "Powered by\nFlutter",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.whiteText,
                              fontSize: 14,
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
