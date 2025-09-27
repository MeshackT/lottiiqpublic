// import 'package:feedback/feedback.dart';
// import 'package:flutter/material.dart';
// import 'package:lottoiq/theme/myColor.dart';
//
// class CustomFeedbackForm extends StatelessWidget {
//   final OnFeedbackCallback onSubmit;
//   final ScrollController scrollController;
//
//   const CustomFeedbackForm({
//     super.key,
//     required this.onSubmit,
//     required this.scrollController,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = TextEditingController();
//
//     return Material(
//       color: AppColors.pWhiteOpacity,
//       borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             const Text(
//               'Submit Feedback',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.blackText,
//               ),
//             ),
//             const SizedBox(height: 12),
//             Expanded(
//               child: TextField(
//                 controller: controller,
//                 maxLines: null,
//                 expands: true,
//                 decoration: const InputDecoration(
//                   hintText: 'Type your feedback...',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.pGreenOpacity,
//               ),
//               onPressed: () {
//                 onSubmit(
//                   UserFeedback(
//                     text: controller.text,
//                     screenshot: BetterFeedback.of(context).feedback.screenshot,
//                   ),
//                 );
//               },
//               child: const Text(
//                 'Send',
//                 style: TextStyle(color: AppColors.whiteText),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
