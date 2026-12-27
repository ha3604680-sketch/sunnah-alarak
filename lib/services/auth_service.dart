import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/validators.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'notification_service.dart';

/// Handles Saudi phone OTP auth, Guest checkout seamless persistence,
/// and Admin owner login (`h0541164191@gmail.com`).
class AuthService {
  static const _uuid = Uuid();

  Future<UserModel?> restoreSession() async {
    if (FirebaseService.isInitialized) {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null) {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(fbUser.uid)
            .get();
        if (doc.exists && doc.data() != null) {
          final user = UserModel.fromMap(fbUser.uid, doc.data()!);
          await NotificationService.syncUserToken(
            uid: user.uid,
            isAdmin: user.isAdmin,
          );
          return user;
        }
      }
    }

    // Restore guest profile if saved locally
    final prefs = await SharedPreferences.getInstance();
    final rawGuest = prefs.getString(AppConstants.prefGuestProfile);
    if (rawGuest != null && rawGuest.isNotEmpty) {
      try {
        final map = jsonDecode(rawGuest) as Map<String, dynamic>;
        return UserModel.fromMap(map['uid'].toString(), map);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  /// Creates or updates a frictionless Guest account automatically.
  Future<UserModel> saveGuestProfile({
    required String name,
    required String phone,
    required String email,
  }) async {
    final normalizedPhone = AppValidators.normalizeSaudiPhoneLocal(phone);
    final prefs = await SharedPreferences.getInstance();
    final existing = await restoreSession();
    final uid = existing?.uid ?? 'guest_${_uuid.v4().substring(0, 12)}';

    final guest = UserModel(
      uid: uid,
      name: name.trim(),
      phone: normalizedPhone,
      email: email.trim().toLowerCase(),
      role: 'customer',
      isGuest: true,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    final saveMap = guest.toMap()
      ..['uid'] = uid
      ..['createdAt'] = guest.createdAt.toIso8601String();
    await prefs.setString(AppConstants.prefGuestProfile, jsonEncode(saveMap));

    if (FirebaseService.isInitialized) {
      try {
        if (FirebaseAuth.instance.currentUser == null) {
          final cred = await FirebaseAuth.instance.signInAnonymously();
          final anonUid = cred.user!.uid;
          final synced = UserModel(
            uid: anonUid,
            name: guest.name,
            phone: guest.phone,
            email: guest.email,
            isGuest: true,
            createdAt: guest.createdAt,
          );
          await FirebaseFirestore.instance
              .collection('users')
              .doc(anonUid)
              .set(synced.toMap(), SetOptions(merge: true));
          final syncedJson = synced.toMap()
            ..['uid'] = anonUid
            ..['createdAt'] = synced.createdAt.toIso8601String();
          await prefs.setString(
            AppConstants.prefGuestProfile,
            jsonEncode(syncedJson),
          );
          return synced;
        }
      } catch (_) {
        // Keep local guest profile if anonymous auth disabled
      }
    }
    return guest;
  }

  /// Starts Firebase Phone Auth for Saudi numbers (`+9665xxxxxxxx`).
  Future<void> verifySaudiPhone({
    required String phoneInput,
    required void Function(String verificationId) onCodeSent,
    required void Function(String error) onError,
    required void Function(UserModel user) onAutoVerified,
  }) async {
    final e164 = AppValidators.normalizeSaudiPhoneE164(phoneInput);
    if (!FirebaseService.isInitialized) {
      onCodeSent('PREVIEW_VERIFICATION_ID');
      return;
    }
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: e164,
      verificationCompleted: (credential) async {
        final cred =
            await FirebaseAuth.instance.signInWithCredential(credential);
        if (cred.user != null) {
          final user = await _upsertPhoneUser(cred.user!, phoneInput);
          onAutoVerified(user);
        }
      },
      verificationFailed: (e) => onError(e.message ?? e.code),
      codeSent: (verificationId, _) => onCodeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<UserModel> confirmPhoneOtp({
    required String verificationId,
    required String smsCode,
    required String phoneInput,
  }) async {
    final normalizedPhone = AppValidators.normalizeSaudiPhoneLocal(phoneInput);
    if (!FirebaseService.isInitialized) {
      return saveGuestProfile(
        name: 'عميل سُنَّة الأراك',
        phone: normalizedPhone,
        email: '',
      );
    }
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    final result = await FirebaseAuth.instance.signInWithCredential(credential);
    return _upsertPhoneUser(result.user!, normalizedPhone);
  }

  Future<UserModel> _upsertPhoneUser(User fbUser, String phoneLocal) async {
    final ref = FirebaseFirestore.instance.collection('users').doc(fbUser.uid);
    final snap = await ref.get();
    if (snap.exists && snap.data() != null) {
      final user = UserModel.fromMap(fbUser.uid, snap.data()!);
      await NotificationService.syncUserToken(
        uid: user.uid,
        isAdmin: user.isAdmin,
      );
      return user;
    }
    final user = UserModel(
      uid: fbUser.uid,
      name: fbUser.displayName ?? 'عميل سُنَّة الأراك',
      phone: AppValidators.normalizeSaudiPhoneLocal(phoneLocal),
      email: fbUser.email ?? '',
      role: 'customer',
      createdAt: DateTime.now(),
    );
    await ref.set(user.toMap(), SetOptions(merge: true));
    await NotificationService.syncUserToken(uid: user.uid, isAdmin: false);
    return user;
  }

  /// Owner/Admin sign in linked by default to `h0541164191@gmail.com`.
  Future<UserModel> signInAdmin({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (!FirebaseService.isInitialized) {
      if (normalizedEmail == AppConstants.adminEmail.toLowerCase() &&
          password.length >= 6) {
        return UserModel(
          uid: 'preview_admin',
          name: 'إدارة سُنَّة الأراك',
          phone: AppConstants.adminWhatsappLocal,
          email: AppConstants.adminEmail,
          role: 'admin',
          createdAt: DateTime.now(),
        );
      }
      throw Exception('بيانات دخول الإدارة غير صحيحة (وضع المعاينة)');
    }

    final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: normalizedEmail,
      password: password,
    );
    final uid = cred.user!.uid;
    final snap =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final role = snap.data()?['role']?.toString() ??
        (normalizedEmail == AppConstants.adminEmail.toLowerCase()
            ? 'admin'
            : 'customer');
    if (role != 'admin') {
      await FirebaseAuth.instance.signOut();
      throw Exception('هذا الحساب ليس لديه صلاحية إدارة المتجر.');
    }
    final admin = UserModel(
      uid: uid,
      name: snap.data()?['name']?.toString() ?? 'إدارة سُنَّة الأراك',
      phone:
          snap.data()?['phone']?.toString() ?? AppConstants.adminWhatsappLocal,
      email: normalizedEmail,
      role: 'admin',
      createdAt: DateTime.now(),
    );
    await NotificationService.syncUserToken(uid: uid, isAdmin: true);
    return admin;
  }

  Future<void> signOut() async {
    if (FirebaseService.isInitialized) {
      await FirebaseAuth.instance.signOut();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.prefGuestProfile);
  }
}
