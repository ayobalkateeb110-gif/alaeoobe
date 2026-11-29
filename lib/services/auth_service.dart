import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import '../core/config.dart';

class AuthService {
  bool get isReady => Firebase.apps.isNotEmpty;
  User? get currentUser => isReady ? FirebaseAuth.instance.currentUser : null;

  bool get isAdmin {
    final user = currentUser;
    if (user == null) return false;
    return user.uid == Cfg.adminUid && Cfg.adminUid != 'ضع_هنا_UID_المالك';
  }

  Stream<User?> authStateChanges() {
    if (!isReady) return Stream.value(null);
    return FirebaseAuth.instance.authStateChanges();
  }

  Future<UserCredential> signIn(String email, String password) async {
    if (!isReady) {
      throw Exception('ميزة الحسابات غير مفعّلة بعد؛ اتبع خطوات SETUP_AR.md لتفعيل Firebase.');
    }
    try {
      return await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapError(e.code));
    }
  }

  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
  }) async {
    if (!isReady) {
      throw Exception('ميزة الحسابات غير مفعّلة بعد؛ اتبع خطوات SETUP_AR.md لتفعيل Firebase.');
    }
    try {
      final cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      await cred.user?.updateDisplayName(name.trim());
      return cred;
    } on FirebaseAuthException catch (e) {
      throw Exception(_mapError(e.code));
    }
  }

  Future<void> signOut() async {
    if (!isReady) return;
    await FirebaseAuth.instance.signOut();
  }

  String _mapError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'البريد الإلكتروني غير صالح.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';
      case 'email-already-in-use':
        return 'هذا البريد الإلكتروني مسجّل مسبقاً.';
      case 'weak-password':
        return 'كلمة المرور ضعيفة (يجب أن تكون 6 أحرف على الأقل).';
      case 'too-many-requests':
        return 'محاولات كثيرة جداً، يرجى الانتظار قليلاً ثم المحاولة.';
      default:
        return 'حدث خطأ أثناء المصادقة ($code).';
    }
  }
}
