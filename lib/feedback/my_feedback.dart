import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:lottoiq/adMobsGoogle/ad_cubit/ad_cubit.dart';
import 'package:lottoiq/authentication/auth/auth_bloc.dart';
import 'package:lottoiq/authentication/auth/auth_event.dart';
import 'package:lottoiq/authentication/auth/auth_state.dart';
import 'package:lottoiq/feedback/feedback_class.dart';
import 'package:lottoiq/notifications/local_notifications.dart';
import 'package:lottoiq/theme/myColor.dart';

class MyFeedback extends StatefulWidget {
  @override
  _MyFeedbackState createState() => _MyFeedbackState();
}

class _MyFeedbackState extends State<MyFeedback> {
  final TextEditingController _feedbackController = TextEditingController();
  final TextEditingController _feedbackSubjectController =
      TextEditingController();
  bool _isSubmitting = false;

  Future<void> _submitFeedback() async {
    final String feedbackText = _feedbackController.text.trim();
    final String feedbackSubjectText = _feedbackSubjectController.text.trim();
    final String appName = "LottiiQ";

    context.read<AuthBloc>().add(FetchUserDetailsRequested());

    logger.i("button\n$senderEmail\n$senderName");

    if (feedbackText.isEmpty && feedbackSubjectText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter some feedback.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      await FirebaseFirestore.instance.collection('feedbacks').add({
        'userId': user?.uid ?? 'anonymous',
        'feedback': feedbackText,
        'name': senderName,
        'email': senderEmail,
        'subject': feedbackSubjectText,
        'from': 'lottiiQ',
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Send email via EmailJS
      final bool emailSuccess = await SendEmail.sendEmail(
        name: senderName,
        email: "meshacktempleton1@gmail.com",
        subject: "$feedbackSubjectText from $appName",
        message: feedbackText,
      );

      if (emailSuccess) {
        _feedbackController.clear();
        _feedbackSubjectController.clear();

        logger.i("successfuly sent");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Feedback submitted and email sent successfully.',
              style: TextStyle(
                color: AppColors.whiteText,
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Feedback saved, but failed to send email.',
              style: TextStyle(
                color: AppColors.whiteText,
                fontWeight: FontWeight.normal,
                fontSize: 12,
              ),
            ),
          ),
        );
      }
    } catch (e) {
      logger.i("failed sent $e");

      /// Send email to Meshack after saving to Firestore
      final Email email = Email(
        body:
            '''
            Feedback from: $senderName
            Email: $senderEmail
            
            Feedback:
            $feedbackText
                  ''',
        subject: 'New Feedback from lottiiQ',
        recipients: ['meshacktempleton1@gmail.com'],
        isHTML: false,
      );

      await FlutterEmailSender.send(email);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Failed to submit feedback or send email.',
            style: TextStyle(
              color: AppColors.whiteText,
              fontWeight: FontWeight.normal,
              fontSize: 12,
            ),
          ),
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  String senderName = "";
  String senderEmail = "";
  BannerAd? _bannerAd;

  @override
  void initState() {
    super.initState();
    context.read<AuthBloc>().add(FetchUserDetailsRequested()); // <== Important!
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUserDetailsLoaded) {
          setState(() {
            senderName = state.name;
            senderEmail = state.email;
          });
        }
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: AppColors.pBlackOpacity,
          title: const Text(
            'Feedback',
            style: TextStyle(
              color: AppColors.whiteText,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
          iconTheme: const IconThemeData(color: AppColors.whiteText),
        ),
        body: Stack(
          children: [
            // Background image
            Positioned.fill(
              child: Image.asset(
                'assets/images/home.jpeg',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
              ),
            ),

            // Feedback form
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💫❤️Hello $senderName😊❤️',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.whiteText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 15.0),
                    child: const Text(
                      'Let us know what you think!',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.normal,
                        color: AppColors.whiteText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _feedbackSubjectController,
                    maxLines: 1,
                    style: const TextStyle(
                      color: AppColors.whiteText,
                      fontSize: 12,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Feedback Subject...',
                      hintStyle: const TextStyle(
                        color: AppColors.pWhiteOpacity,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: AppColors.pGreenOpacity.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _feedbackController,
                    maxLines: 5,
                    style: const TextStyle(
                      color: AppColors.whiteText,
                      fontSize: 12,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Type your feedback here...',
                      hintStyle: const TextStyle(
                        color: AppColors.pWhiteOpacity,
                        fontSize: 12,
                      ),
                      filled: true,
                      fillColor: AppColors.pGreenOpacity.withOpacity(0.1),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitFeedback,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.greenText,
                      foregroundColor: AppColors.whiteText,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.send),
                    label: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.whiteText,
                            ),
                          )
                        : const Text(
                            "Submit",
                            style: TextStyle(
                              color: AppColors.whiteText,
                              fontSize: 12,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  BlocBuilder<AdCubit, List<BannerAd?>>(
                    builder: (context, banners) {
                      if (banners.isEmpty || banners.any((ad) => ad == null)) {
                        return const SizedBox.shrink();
                      }
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            color: Colors.black,
                            width: banners[2]!.size.width.toDouble(),
                            height: banners[2]!.size.height.toDouble(),
                            child: AdWidget(ad: banners[2]!),
                          ),
                        ],
                      );
                    },
                  ),

                  //   native ad
                  // BlocBuilder<AdCubit, List<BannerAd?>>(
                  //   builder: (context, banners) {
                  //     final cubit = context.read<AdCubit>();
                  //     return Column(
                  //       children: [
                  //         if (cubit.isNativeAd1Loaded &&
                  //             cubit.nativeAd1 != null)
                  //           Container(
                  //             height: 120,
                  //             color: Colors.transparent,
                  //             child: AdWidget(ad: cubit.nativeAd1!),
                  //           ),
                  //       ],
                  //     );
                  //   },
                  // ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
