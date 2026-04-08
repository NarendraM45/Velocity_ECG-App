// Updated on 8th April - no bugs in single device i2041 - waiting for TLS
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../models/user.dart';
import '../services/storage_service.dart';

// ── Auth State ────────────────────────────────────────────────────────────────
enum AuthStatus { unknown, unauthenticated, awaitingOtp, authenticated }

class AuthState {
  final AuthStatus status;
  final User? user;
  final String? pendingPhone;
  final String? verificationId;
  final int? resendToken;
  final String? error;

  const AuthState({
    required this.status,
    this.user,
    this.pendingPhone,
    this.verificationId,
    this.resendToken,
    this.error,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    String? pendingPhone,
    String? verificationId,
    int? resendToken,
    String? error,
    bool clearError = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      pendingPhone: pendingPhone ?? this.pendingPhone,
      verificationId: verificationId ?? this.verificationId,
      resendToken: resendToken ?? this.resendToken,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

// ── Auth Notifier ─────────────────────────────────────────────────────────────
class AuthNotifier extends StateNotifier<AuthState> {
  final Isar _isar;
  final fb_auth.FirebaseAuth _firebaseAuth = fb_auth.FirebaseAuth.instance;

  AuthNotifier(this._isar)
      : super(const AuthState(status: AuthStatus.unknown)) {
    _init();
  }

  Future<void> _init() async {
    try {
      // Check if user is already logged in locally and in Firebase
      final users = await _isar.users.where().findAll();
      final verified = users.where((u) => u.isVerified).toList();
      final fbUser = _firebaseAuth.currentUser;

      if (verified.isNotEmpty && fbUser != null) {
        state = AuthState(status: AuthStatus.authenticated, user: verified.last);
      } else {
        // If mismatch or logged out, clear both
        await _firebaseAuth.signOut();
        state = const AuthState(status: AuthStatus.unauthenticated);
      }
    } catch (e) {
      debugPrint('Auth initialization error: $e');
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  /// Step 1: Send OTP via Firebase
  Future<void> sendOtp(String phone) async {
    state = state.copyWith(status: AuthStatus.awaitingOtp, pendingPhone: phone);

    try {
      if (kDebugMode) {
        // Optional: disable app verification for testing fictional numbers
        // await _firebaseAuth.setSettings(appVerificationDisabledForTesting: true);
      }

      await _firebaseAuth.verifyPhoneNumber(
        phoneNumber: phone,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (fb_auth.PhoneAuthCredential credential) async {
          // For Firebase test numbers/instant verification, sign in silently.
          await _signInWithCredential(phone, credential);
        },
        verificationFailed: (fb_auth.FirebaseAuthException e) {
          debugPrint('❌ [DEBUG - verificationFailed] Firebase rejected the SMS request.');
          debugPrint('❌ [DEBUG] Error Code: ${e.code}');
          debugPrint('❌ [DEBUG] Error Message: ${e.message}');
          
          if (e.code == 'invalid-phone-number') {
            debugPrint('💡 Hint: The phone number format is wrong. Did you forget the +91?');
          } else if (e.code == 'too-many-requests') {
            debugPrint('💡 Hint: Firebase has rate-limited this device or phone number. Try again later or use a different real number.');
          } else if (e.code == 'app-not-authorized') {
            debugPrint('💡 Hint: App verification failed. This usually means your SHA-1/SHA-256 keys in Firebase do not match the keys used to build this specific APK, OR the Play Integrity API is not enabled in your Google Cloud Console.');
          } else if (e.code == 'internal-error') {
             debugPrint('💡 Hint: Often related to a missing or improperly configured Google Services JSON file, or a backend Firebase glitch.');
          }

          state = state.copyWith(error: e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          debugPrint('✅ [DEBUG - codeSent] Firebase successfully sent the SMS to the carrier!');
          debugPrint('✅ [DEBUG] Verification ID: $verificationId');
          debugPrint('✅ [DEBUG] Resend Token: $resendToken');
          // Store verification data before OTP screen verification attempts.
          state = state.copyWith(
            verificationId: verificationId,
            resendToken: resendToken,
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          debugPrint('⏳ [DEBUG - codeAutoRetrievalTimeout] Time ran out for the device to auto-read the SMS.');
          debugPrint('⏳ [DEBUG] Verification ID: $verificationId');
          state = state.copyWith(verificationId: verificationId);
        },
      );
    } catch (e) {
      state = state.copyWith(error: e.toString());
    }
  }

  /// Step 2: Verify OTP manually entered by the user
  Future<bool> verifyOtp(String phone, String enteredOtp) async {
    if (_firebaseAuth.currentUser != null) {
      return _syncSignedInUser(phone);
    }

    final verId = state.verificationId;
    if (verId == null || verId.isEmpty) {
      state = state.copyWith(error: 'Please request OTP again.');
      return false;
    }

    try {
      final credential = fb_auth.PhoneAuthProvider.credential(
        verificationId: verId,
        smsCode: enteredOtp,
      );

      return await _signInWithCredential(phone, credential);
    } on fb_auth.FirebaseAuthException catch (e) {
      if (e.code == 'session-expired') {
        state = state.copyWith(
          error: 'Verification session expired. Request a new OTP.',
        );
      } else {
        state = state.copyWith(error: e.message ?? 'Invalid OTP');
      }
      return false;
    } catch (e) {
      state = state.copyWith(error: e.toString());
      return false;
    }
  }

  /// Internal: Complete Firebase Sign-In and Map to Local DB
  Future<bool> _signInWithCredential(String phone, fb_auth.PhoneAuthCredential credential) async {
    try {
      final userCredential = await _firebaseAuth.signInWithCredential(credential);
      if (userCredential.user == null) {
        state = state.copyWith(error: 'Sign in failed');
        return false;
      }
      return _syncSignedInUser(phone);
    } catch (e) {
       state = state.copyWith(error: 'Invalid or expired OTP');
       return false;
    }
  }

  Future<bool> _syncSignedInUser(String phone) async {
    User? localUser;
    await _isar.writeTxn(() async {
      localUser = await _isar.users.where()
          .filter()
          .phoneEqualTo(phone)
          .findFirst();

      localUser ??= User()
          ..phone = phone
          ..name = ''
          ..gender = ''
          ..age = 0;

      localUser!.isVerified = true;
      localUser!.pendingOtp = null;
      await _isar.users.put(localUser!);
    });

    if (localUser!.name.isEmpty) {
      state = state.copyWith(
        status: AuthStatus.awaitingOtp,
        pendingPhone: phone,
        user: localUser,
        error: 'NEEDS_PROFILE',
      );
      return true;
    }

    state = state.copyWith(
      status: AuthStatus.authenticated,
      user: localUser,
      clearError: true,
    );
    return true;
  }

  /// Step 3: Complete registration profile
  Future<void> completeProfile({
    required String phone,
    required String name,
    required String gender,
    required int age,
  }) async {
    await _isar.writeTxn(() async {
      final user = await _isar.users.where()
          .filter()
          .phoneEqualTo(phone)
          .findFirst();
      if (user != null) {
        user.name = name;
        user.gender = gender;
        user.age = age;
        await _isar.users.put(user);
        state = AuthState(status: AuthStatus.authenticated, user: user);
      }
    });
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final isar = ref.watch(isarProvider);
  return AuthNotifier(isar);
});
