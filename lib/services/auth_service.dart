import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/constants/app_constants.dart';
import '../core/utils/validators.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'notification_service.dart';

/// Handles Saudi phone auth, persistent Guest profile linked by phone number (`05xxxxxxxx`),
/// and Admin owner login (`ha3604680@gmail.com`).
class AuthService {
  /// Generates a consistent, unique document ID based on the normalized Saudi phone number.
  static String buildPhoneCustomerId(String phone) {
    final normalized = AppValidators.normalizeSaudiPhoneLocal(phone);
    return 'customer_$normalized';
  }

  Future<UserModel?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rawGuest = prefs.getString(AppConstants.prefGuestProfile);
    if (rawGuest != null && rawGuest.isNotEmpty) {
      try {
        final map = jsonDecode(rawGuest) as Map<String, dynamic>;
        final savedUser = UserModel.fromMap(map['uid'].toString(), map);

        // Refresh latest data from Firestore using the fixed phone-based UID
        if (FirebaseService.isInitialized && savedUser.phone.isNotEmpty) {
          final fixedUid = buildPhoneCustomerId(savedUser.phone);
          final doc = await FirebaseFirestore.instance
              .collection('users')
              .doc(fixedUid)
              .get();
          if (doc.exists && doc.data() != null) {
            return UserModel.fromMap(fixedUid, doc.data()!);
          }
        }
        return savedUser;
      } catch (_) {}
    }

    if (FirebaseService.isInitialized) {
      final fbUser = FirebaseAuth.instance.currentUser;
      if (fbUser != null && !fbUser.isAnonymous) {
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
    return null;
  }

  /// Creates or updates a persistent Customer account anchored to their Saudi phone number (`05xxxxxxxx`).
  Future<UserModel> saveGuestProfile({
    required String name,
    required String phone,
    required String email,
  }) async {
    final normalizedPhone = AppValidators.normalizeSaudiPhoneLocal(phone);
    final fixedUid = buildPhoneCustomerId(normalizedPhone);
    final prefs = await SharedPreferences.getInstance();

    DateTime createdAt = DateTime.now();

    if (FirebaseService.isInitialized) {
      try {
        if (FirebaseAuth.instance.currentUser == null) {
          await FirebaseAuth.instance.signInAnonymously();
        }
        final userRef =
            FirebaseFirestore.instance.collection('users').doc(fixedUid);
        final existingDoc = await userRef.get();
        if (existingDoc.exists && existingDoc.data()?['createdAt'] != null) {
          final rawDate = existingDoc.data()!['createdAt'];
          if (rawDate is Timestamp) {
            createdAt = rawDate.toDate();
          } else if (rawDate is String) {
            createdAt = DateTime.tryParse(rawDate) ?? createdAt;
          }
        }

        final customer = UserModel(
          uid: fixedUid,
          name: name.trim(),
          phone: normalizedPhone,
          email: email.trim().toLowerCase(),
          role: 'customer',
          isGuest: true,
          createdAt: createdAt,
        );

        await userRef.set(customer.toMap(), SetOptions(merge: true));

        final saveMap = customer.toMap()
          ..['uid'] = fixedUid
          ..['createdAt'] = customer.createdAt.toIso8601String();
        await prefs.setString(
          AppConstants.prefGuestProfile,
          jsonEncode(saveMap),
        );
        return customer;
      } catch (_) {
        // Fallback to local storage if offline
      }
    }

    final localCustomer = UserModel(
      uid: fixedUid,
      name: name.trim(),
      phone: normalizedPhone,
      email: email.trim().toLowerCase(),
      role: 'customer',
      isGuest: true,
      createdAt: createdAt,
    );
    final saveMap = localCustomer.toMap()
      ..['uid'] = fixedUid
      ..['createdAt'] = localCustomer.createdAt.toIso8601String();
    await prefs.setString(AppConstants.prefGuestProfile, jsonEncode(saveMap));
    return localCustomer;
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
    final fixedUid = buildPhoneCustomerId(phoneLocal);
    final ref = FirebaseFirestore.instance.collection('users').doc(fixedUid);
    final snap = await ref.get();
    if (snap.exists && snap.data() != null) {
      final user = UserModel.fromMap(fixedUid, snap.data()!);
      await NotificationService.syncUserToken(
        uid: user.uid,
        isAdmin: user.isAdmin,
      );
      return user;
    }
    final user = UserModel(
      uid: fixedUid,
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

  /// Owner/Admin sign in linked to `ha3604680@gmail.com`.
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
