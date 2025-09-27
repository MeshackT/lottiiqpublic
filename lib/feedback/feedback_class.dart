import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/*
* This class is used to connect to the emailJS.com and send emails from this device
* */

class SendEmail {
  static const serviceId = "service_erswxhs";
  static const templateId = "template_luf2qpl";
  static const userId = "z5tgEDiGDLRjHLTtn";

  static Future<bool> sendEmail({
    required String name,
    required String email,
    required String subject,
    required String message,
  }) async {
    final url = Uri.parse('https://api.emailjs.com/api/v1.0/email/send');

    try {
      final response = await http.post(
        url,
        headers: {
          'origin': 'http://localhost',
          'Content-Type': 'application/json',
        },
        body: json.encode({
          'service_id': serviceId,
          'template_id': templateId,
          'user_id': userId,
          'template_params': {
            'user_name': name,
            'user_email': email,
            'user_subject': "$subject : This is from LottiiQ",
            'user_message': "$message : This is from LottiiQ",
          },
        }),
      );

      if (kDebugMode) {
        print("EmailJS Response: ${response.statusCode} - ${response.body}");
      }

      // EmailJS returns 200 on success
      if (response.statusCode == 200) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print("Email sending failed: $e");
      }
      return false;
    }
  }
}
