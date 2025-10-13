import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:otp_autofill/otp_autofill.dart';
import '../../../../core/theme/app_colors.dart';
import 'notification_otp_strategy.dart';

class PinInputWidget extends StatefulWidget {
  final TextEditingController controller;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final String? errorText;
  final bool enabled;

  const PinInputWidget({
    Key? key,
    required this.controller,
    this.onCompleted,
    this.onChanged,
    this.errorText,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<PinInputWidget> createState() => _PinInputWidgetState();
}

class _PinInputWidgetState extends State<PinInputWidget> {
  final FocusNode _focusNode = FocusNode();
  late OTPTextEditController _otpController;
  late OTPInteractor _otpInteractor;

  @override
  void initState() {
    super.initState();
    _initOtpAutoFill();
  }

  Future<void> _initOtpAutoFill() async {
    _otpInteractor = OTPInteractor();

    try {
      // Initialize the OTP text controller with a listener
      _otpController = OTPTextEditController(
        codeLength: 6,
        onCodeReceive: (code) {
          // When code is received, update the controller
          widget.controller.text = code;

          // Notify the parent widget that the code is complete
          if (widget.onCompleted != null) {
            widget.onCompleted!(code);
          }

          // Provide haptic feedback on auto-fill
          HapticFeedback.mediumImpact();
        },
        otpInteractor: _otpInteractor,
      );

      // Get app signature (useful for debugging)
      final appSignature = await _otpInteractor.getAppSignature();
      print('App signature: $appSignature');

      // Start listening for OTP codes from notifications
      await _otpController.startListenUserConsent(
        (code) {
          // Extract a 6-digit code from the notification text
          final exp = RegExp(r'(\d{6})');
          return exp.stringMatch(code ?? '') ?? '';
        },
        // Use the built-in strategies that don't require SMS permissions
        strategies: [
          // This is our own custom strategy that handles OTP from notifications
          NotificationOTPStrategy(),
        ],
      );
    } catch (e) {
      print('Error initializing OTP autofill: $e');
    }
  }

  @override
  void dispose() {
    _otpController.stopListen();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: context.textPrimary,
      ),
      decoration: BoxDecoration(
        color: context.cardColor,
        border: Border.all(color: context.borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        border: Border.all(color: Theme.of(context).primaryColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        border: Border.all(color: Theme.of(context).primaryColor),
      ),
    );

    final errorPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: Colors.red.withOpacity(0.1),
        border: Border.all(color: Colors.red),
      ),
    );

    return Column(
      children: [
        const Text(
          "Enter 6-digit OTP",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),

        const SizedBox(height: 8),

        Text(
          "We've sent it to your phone",
          style: TextStyle(fontSize: 14, color: context.textSecondary),
        ),

        const SizedBox(height: 20),

        Directionality(
          // Force LTR for OTP input
          textDirection: TextDirection.ltr,
          child: Pinput(
            controller: _otpController,
            focusNode: _focusNode,
            length: 6,
            enabled: widget.enabled,
            onChanged: (value) {
              // Provide haptic feedback on each digit
              if (value.isNotEmpty) {
                HapticFeedback.selectionClick();
              }

              // Update the original controller so other widgets can access the value
              widget.controller.text = value;

              if (widget.onChanged != null) {
                widget.onChanged!(value);
              }
            },
            onCompleted: (value) {
              // Provide haptic feedback on completion
              HapticFeedback.mediumImpact();

              if (widget.onCompleted != null) {
                widget.onCompleted!(value);
              }
            },
            defaultPinTheme: defaultPinTheme,
            focusedPinTheme: focusedPinTheme,
            submittedPinTheme: submittedPinTheme,
            errorPinTheme: widget.errorText != null
                ? errorPinTheme
                : defaultPinTheme,
            pinputAutovalidateMode: PinputAutovalidateMode.onSubmit,
            showCursor: true,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),

        if (widget.errorText != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.error_outline, size: 16, color: Colors.red),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    widget.errorText!,
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
