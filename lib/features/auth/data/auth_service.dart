import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// What happened after we asked Firebase to send a code.
///
/// A `sealed` class means these are the only possible results,
/// so a `switch` on it must handle every case.
sealed class SendCodeResult {
  const SendCodeResult();
}

/// The SMS was sent: keep [verificationId] to check the code later.
class CodeSent extends SendCodeResult {
  const CodeSent({required this.verificationId, this.resendToken});

  final String verificationId;

  /// Lets us ask Firebase to resend the code to the same number.
  final int? resendToken;
}

/// Android read the SMS by itself and signed the user in already.
class AutoVerified extends SendCodeResult {
  const AutoVerified();
}

/// An error we can show to the user, already in Arabic.
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// All phone sign-in logic in one place, so screens stay simple.
///
/// Screens never talk to Firebase directly: they call this service.
/// This makes the screens easier to read and to change later.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _authOverride = auth;

  final FirebaseAuth? _authOverride;

  // Read FirebaseAuth only when first needed, so screens using this service
  // can be built in widget tests where Firebase is not started.
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  /// Emits the current user when the app starts and every time the user
  /// signs in or out. `null` means "not signed in".
  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Asks Firebase to send an OTP SMS to [phoneE164] (e.g. "+970599123456").
  ///
  /// Firebase reports the result through callbacks. We wrap them in a
  /// [Completer] so the screen can simply write `await sendCode(...)`.
  Future<SendCodeResult> sendCode(String phoneE164, {int? resendToken}) {
    final completer = Completer<SendCodeResult>();

    _auth.verifyPhoneNumber(
      phoneNumber: phoneE164,
      forceResendingToken: resendToken,
      timeout: const Duration(seconds: 60),
      codeSent: (verificationId, token) {
        if (!completer.isCompleted) {
          completer.complete(
            CodeSent(verificationId: verificationId, resendToken: token),
          );
        }
      },
      verificationCompleted: (credential) async {
        // Android only: the code was read automatically from the SMS.
        try {
          await _auth.signInWithCredential(credential);
          if (!completer.isCompleted) completer.complete(const AutoVerified());
        } on FirebaseAuthException catch (e) {
          if (!completer.isCompleted) completer.completeError(_toFailure(e));
        }
      },
      verificationFailed: (e) {
        if (!completer.isCompleted) completer.completeError(_toFailure(e));
      },
      codeAutoRetrievalTimeout: (_) {
        // Nothing to do: the user can still type the code by hand.
      },
    );

    return completer.future;
  }

  /// Checks the 6-digit [code] the user typed.
  Future<void> verifyCode({
    required String verificationId,
    required String code,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    try {
      await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _toFailure(e);
    }
  }

  Future<void> signOut() => _auth.signOut();

  /// Deletes the sign-in account. Firebase may ask for a recent sign-in
  /// for safety; then we sign out and the user signs in again to finish.
  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        await _auth.signOut();
        throw const AuthFailure(
          'لأمانك، سجّل الدخول مرة أخرى ثم أعد حذف الحساب.',
        );
      }
      throw _toFailure(e);
    }
  }

  /// Translates Firebase error codes into short Arabic messages.
  AuthFailure _toFailure(FirebaseAuthException e) {
    // Firebase uses "operation-not-allowed" for two different problems:
    // the Phone provider is off, OR SMS to this country is not allowed
    // in "SMS region policy". The message text tells them apart.
    if ((e.message ?? '').contains('region')) {
      return const AuthFailure(
        'إرسال الرسائل إلى هذا البلد غير مفعّل بعد في إعدادات التطبيق.',
      );
    }
    final message = switch (e.code) {
      'invalid-phone-number' => 'رقم الهاتف غير صحيح.',
      'invalid-verification-code' =>
        'الرمز غير صحيح، تحقّق منه وحاول مرة أخرى.',
      'session-expired' ||
      'code-expired' => 'انتهت صلاحية الرمز، اطلب رمزًا جديدًا.',
      'too-many-requests' => 'محاولات كثيرة. انتظر قليلًا ثم حاول مجددًا.',
      'network-request-failed' =>
        'لا يوجد اتصال بالإنترنت. تحقّق من الشبكة وحاول مجددًا.',
      'quota-exceeded' => 'تعذّر إرسال الرسائل حاليًا. حاول لاحقًا.',
      'operation-not-allowed' => 'تسجيل الدخول بالهاتف غير مفعّل بعد.',
      _ => 'حدث خطأ غير متوقع. حاول مرة أخرى.',
    };
    return AuthFailure(message);
  }
}
