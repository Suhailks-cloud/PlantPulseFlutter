import '../exceptions/api_exception.dart';

Future<void> sendOtpEmail(String recipientEmail, String code) async {
  throw ApiException(
    'Direct SMTP OTP is not supported in web browsers. Run the mobile or desktop app, or use a backend email API.',
  );
}
