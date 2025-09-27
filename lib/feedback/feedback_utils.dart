import 'dart:io';
import 'dart:typed_data';

import 'package:feedback/feedback.dart';
import 'package:flutter/material.dart';
import 'package:flutter_email_sender/flutter_email_sender.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

void alertFeedbackFunction(BuildContext context, UserFeedback feedback) {
  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Feedback Received'),
      content: Text(feedback.text),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Future<String> writeImageToStorage(Uint8List feedbackScreenshot) async {
  final Directory output = await getTemporaryDirectory();
  final String screenshotFilePath = '${output.path}/feedback.png';
  final File screenshotFile = File(screenshotFilePath);
  await screenshotFile.writeAsBytes(feedbackScreenshot);
  return screenshotFilePath;
}

Future<void> sendFeedbackViaEmail(UserFeedback feedback) async {
  final screenshotPath = await writeImageToStorage(feedback.screenshot);

  final Email email = Email(
    body: feedback.text,
    subject: 'LottiiQ Feedback',
    recipients: ['meshacktemmpleton1@gmail.com'],
    attachmentPaths: [screenshotPath],
    isHTML: false,
  );

  await FlutterEmailSender.send(email);
}

Future<void> shareFeedback(UserFeedback feedback) async {
  final screenshotPath = await writeImageToStorage(feedback.screenshot);
  await Share.shareXFiles([XFile(screenshotPath)], text: feedback.text);
}
