// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_autofill/sms_autofill.dart';

import '../../core/providers/auth_provider.dart';
import '../../shared/theme/app_theme.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phone;
  const OtpScreen({super.key, required this.phone});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> with CodeAutoFill {
  final _otpController = TextEditingController();
  bool _loading = false;
  String? _errorMsg;
  int _resendCountdown = 30;
  Timer? _countdownTimer;
  String _currentOtp = '';

  @override
  void initState() {
    super.initState();
    _startSmsListener();
    _startResendCountdown();
  }

  /// Called automatically by SmsAutoFill when an OTP SMS is detected.
  @override
  void codeUpdated() {
    if (code != null && code!.length == 6 && mounted) {
      setState(() {
        _currentOtp = code!;
        _otpController.text = code!;
      });
      // Auto-submit
      _verify(code!);
    }
  }

  Future<void> _startSmsListener() async {
    try {
      // Listen for incoming OTP SMS (Android SMS Retriever API)
      await SmsAutoFill().listenForCode();
    } catch (_) {
      // Permission denied or not supported — user enters manually
    }
  }

  void _startResendCountdown() {
    _countdownTimer?.cancel();
    setState(() => _resendCountdown = 30);
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_resendCountdown > 0) {
          _resendCountdown--;
        } else {
          t.cancel();
        }
      });
    });
  }

  Future<void> _resend() async {
    await ref.read(authProvider.notifier).sendOtp(widget.phone);
    if (!mounted) return;
    _startResendCountdown();
    _startSmsListener();
  }

  Future<void> _verify(String otp) async {
    if (otp.length < 6 || _loading) return;
    final vId = ref.read(authProvider).verificationId;
    if (vId == null || vId.isEmpty) {
      setState(() {
        _errorMsg = 'Please request OTP again.';
      });
      return;
    }

    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    bool ok;
    try {
      final credential = fb_auth.PhoneAuthProvider.credential(
        verificationId: vId,
        smsCode: otp.trim(),
      );
      await fb_auth.FirebaseAuth.instance.signInWithCredential(credential);
      ok = await ref.read(authProvider.notifier).verifyOtp(widget.phone, otp);
    } on fb_auth.FirebaseAuthException catch (e) {
      ok = false;
      if (e.code == 'session-expired') {
        ref.read(authProvider.notifier).clearError();
        setState(() {
          _errorMsg = 'Verification session expired. Request a new OTP.';
          _currentOtp = '';
          _otpController.clear();
        });
      } else {
        setState(() {
          _errorMsg = e.message ?? 'Incorrect OTP. Try again.';
          _currentOtp = '';
          _otpController.clear();
        });
      }
    }

    if (!mounted) return;
    setState(() => _loading = false);

    if (!ok) {
      final err = ref.read(authProvider).error;
      setState(() {
        _errorMsg = err ?? 'Incorrect OTP. Try again.';
        _currentOtp = '';
        _otpController.clear();
      });
      return;
    }

    // Read updated state AFTER successful verification
    final authState = ref.read(authProvider);

    if (authState.error == 'NEEDS_PROFILE') {
      // New user — navigate to profile completion
      // Clear error so router doesn't see stale state
      ref.read(authProvider.notifier).clearError();
      if (mounted) context.go('/register', extra: widget.phone);
    }
    // If user is fully authenticated, the RouterNotifier will automatically
    // redirect to /monitor via GoRouter's refreshListenable.
  }

  @override
  void dispose() {
    cancel(); // Cancel SmsAutoFill listener
    _countdownTimer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verify OTP'),
        leading: BackButton(onPressed: () => context.go('/login')),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 32),

              // Hero logo continues from login
              Hero(
                tag: 'ecg_logo',
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.secondary],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.3),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.monitor_heart,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              ),

              const SizedBox(height: 28),

              Text(
                'Enter 6-digit OTP',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ).animate().fadeIn(),

              const SizedBox(height: 6),

              Text(
                'Sent to ${widget.phone}',
                style: const TextStyle(color: AppTheme.textSecondary),
              ).animate().fadeIn(delay: 100.ms),

              const SizedBox(height: 8),

              // SMS Auto-fill signature info
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.safe.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppTheme.safe.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.sms, size: 12, color: AppTheme.safe),
                    const SizedBox(width: 6),
                    FutureBuilder<String>(
                      future: SmsAutoFill().getAppSignature,
                      builder: (context, snap) => Text(
                        snap.hasData && snap.data!.isNotEmpty
                            ? 'Auto-read enabled'
                            : 'Auto-read active',
                        style: const TextStyle(
                          color: AppTheme.safe,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(delay: 200.ms),

              const SizedBox(height: 36),

              // OTP input using PinFieldAutoFill from sms_autofill
              PinFieldAutoFill(
                controller: _otpController,
                codeLength: 6,
                decoration: UnderlineDecoration(
                  textStyle: Theme.of(context).textTheme.headlineSmall!
                      .copyWith(fontWeight: FontWeight.bold, letterSpacing: 8),
                  colorBuilder: const FixedColorBuilder(AppTheme.primary),
                  lineHeight: 2,
                ),
                currentCode: _currentOtp,
                onCodeSubmitted: _verify,
                onCodeChanged: (val) {
                  if (val != null) {
                    setState(() => _currentOtp = val);
                    if (val.length == 6) _verify(val);
                  }
                },
              ).animate().fadeIn(delay: 300.ms),

              if (_errorMsg != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.alert.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.alert.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    _errorMsg!,
                    style: const TextStyle(
                      color: AppTheme.alert,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ).animate().shake(duration: 400.ms).fadeIn(),
              ],

              const Spacer(),

              // Resend OTP
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Didn't receive it? ",
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                  _resendCountdown > 0
                      ? Text(
                          'Resend in ${_resendCountdown}s',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      : GestureDetector(
                          onTap: _resend,
                          child: const Text(
                            'Resend OTP',
                            style: TextStyle(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                ],
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : () => _verify(_currentOtp),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _loading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.black,
                          ),
                        )
                      : const Text(
                          'VERIFY',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
