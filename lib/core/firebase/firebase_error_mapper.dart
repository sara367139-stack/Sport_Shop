import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

String firebaseErrorMessage(Object error) {
  if (error is FirebaseAuthException) {
    switch (error.code) {
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مستخدم بالفعل.';
      case 'weak-password':
        return 'كلمة المرور يجب أن تكون 6 أحرف على الأقل.';
      case 'network-request-failed':
        return 'تحقق من اتصال الإنترنت ثم حاول مرة أخرى.';
      case 'too-many-requests':
        return 'تمت محاولات كثيرة. حاول مرة أخرى لاحقًا.';
    }
  }

  if (error is FirebaseException && error.code == 'permission-denied') {
    return 'ليس لديك صلاحية لتنفيذ هذا الإجراء.';
  }

  return 'حدث خطأ غير متوقع. حاول مرة أخرى.';
}
