import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// Widget to show a countdown timer for OTP resend
class OtpResendTimer extends StatefulWidget {
  final VoidCallback? onResend;

  const OtpResendTimer({Key? key, this.onResend}) : super(key: key);

  @override
  State<OtpResendTimer> createState() => _OtpResendTimerState();
}

class _OtpResendTimerState extends State<OtpResendTimer> {
  int _remainingSeconds = 60; // Start with 60 seconds countdown
  bool _isActive = true;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _isActive = false;
          timer.cancel();
        }
      });
    });
  }

  void _resetTimer() {
    setState(() {
      _remainingSeconds = 60;
      _isActive = true;
    });
    _startTimer();

    // Call the onResend callback
    widget.onResend?.call();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Didn't receive the code? ",
          style: TextStyle(color: context.textSecondary),
        ),
        _isActive
            ? Text(
                "Resend in ${_remainingSeconds}s",
                style: TextStyle(
                  color: context.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              )
            : TextButton(
                onPressed: widget.onResend == null ? null : _resetTimer,
                child: const Text('Resend OTP'),
              ),
      ],
    );
  }
}
