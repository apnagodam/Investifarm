import 'package:otp_autofill/otp_autofill.dart';

/// A custom OTP strategy that retrieves codes from notifications
/// without requiring SMS permissions.
class NotificationOTPStrategy extends OTPStrategy {
  @override
  Future<String> listenForCode() {
    // This method uses the system's notification listener to extract OTP codes
    // from notifications without requiring SMS read permissions.
    return OTPInteractor().startListenUserConsent().then(
      (value) => value ?? '',
    );
  }
}
