import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server/gmail.dart';

import '../exceptions/api_exception.dart';

Future<void> sendOtpEmail(String recipientEmail, String code) async {
  final username = dotenv.env['EMAIL_HOST_USER']?.trim();
  final password = dotenv.env['EMAIL_HOST_PASSWORD']?.trim();

  if (username == null ||
      username.isEmpty ||
      password == null ||
      password.isEmpty) {
    throw ApiException('Email OTP is not configured. Check the .env file.');
  }

  final message = Message()
    ..from = Address(username, 'PlantPulse')
    ..recipients.add(recipientEmail)
    ..subject = 'PlantPulse password reset OTP'
    ..text = 'Your PlantPulse OTP is $code. It expires in 10 minutes.';

  try {
    await send(message, gmail(username, password));
  } on MailerException catch (error) {
    throw ApiException('Unable to send OTP email: ${error.message}');
  }
}
