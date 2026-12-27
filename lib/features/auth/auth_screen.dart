import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/validators.dart';
import '../../admin_panel/admin_auth_gate.dart';

/// Frictionless authentication:
/// 1. Saudi mobile phone login (`05xxxxxxxx` or `+9665xxxxxxxx`) with OTP.
/// 2. Guest Checkout option (customer shops first & enters details at checkout).
/// 3. Direct shortcut to Admin Owner Login (`h0541164191@gmail.com`).
class AuthScreen extends ConsumerStatefulWidget {
  final VoidCallback? onSuccess;

  const AuthScreen({super.key, this.onSuccess});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _phoneFormKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();

  bool _loading = false;
  bool _otpSent = false;
  String? _verificationId;
  String? _error;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_phoneFormKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ref.read(authServiceProvider).verifySaudiPhone(
            phoneInput: _phoneCtrl.text,
            onCodeSent: (verId) {
              if (!mounted) return;
              setState(() {
                _verificationId = verId;
                _otpSent = true;
                _loading = false;
              });
            },
            onError: (msg) {
              if (!mounted) return;
              setState(() {
                _error = msg;
                _loading = false;
              });
            },
            onAutoVerified: (user) {
              ref.read(currentUserProvider.notifier).setUser(user);
              if (!mounted) return;
              setState(() => _loading = false);
              _finish();
            },
          );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _verifyOtp() async {
    if (_verificationId == null || _otpCtrl.text.trim().length < 4) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await ref.read(authServiceProvider).confirmPhoneOtp(
            verificationId: _verificationId!,
            smsCode: _otpCtrl.text,
            phoneInput: _phoneCtrl.text,
          );
      ref.read(currentUserProvider.notifier).setUser(user);
      if (!mounted) return;
      setState(() => _loading = false);
      _finish();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _finish() {
    if (widget.onSuccess != null) {
      widget.onSuccess!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('sign_in'))),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _phoneFormKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          width: 68,
                          height: 68,
                          margin: const EdgeInsets.only(bottom: 14),
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.accent, width: 1.5),
                          ),
                          child: const Icon(
                            Icons.spa_rounded,
                            color: AppColors.primary,
                            size: 34,
                          ),
                        ),
                        Text(
                          loc.tr('auth_title'),
                          textAlign: TextAlign.center,
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          loc.tr('auth_subtitle'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 22),
                        TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          textDirection: TextDirection.ltr,
                          enabled: !_otpSent && !_loading,
                          decoration: InputDecoration(
                            labelText: loc.tr('phone_label'),
                            hintText: loc.tr('phone_hint'),
                            prefixIcon: const Icon(Icons.phone_iphone_rounded),
                          ),
                          validator: (v) {
                            if (v == null ||
                                !AppValidators.isValidSaudiPhone(v)) {
                              return loc.tr('phone_invalid');
                            }
                            return null;
                          },
                        ),
                        if (_otpSent) ...[
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _otpCtrl,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            maxLength: 6,
                            decoration: InputDecoration(
                              labelText: loc.tr('otp_label'),
                              hintText: '123456',
                              prefixIcon: const Icon(Icons.lock_outline_rounded),
                              counterText: '',
                            ),
                          ),
                        ],
                        if (_error != null) ...[
                          const SizedBox(height: 12),
                          Text(
                            _error!,
                            style: const TextStyle(color: AppColors.error),
                            textAlign: TextAlign.center,
                          ),
                        ],
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: _loading
                              ? null
                              : (_otpSent ? _verifyOtp : _sendOtp),
                          child: _loading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _otpSent
                                      ? loc.tr('verify_otp')
                                      : loc.tr('send_otp'),
                                ),
                        ),
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: _loading ? null : _finish,
                          icon: const Icon(Icons.shopping_bag_outlined, size: 18),
                          label: Text(loc.tr('continue_guest')),
                        ),
                        const SizedBox(height: 14),
                        TextButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AdminAuthGate(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.admin_panel_settings_outlined,
                            size: 18,
                            color: AppColors.accent,
                          ),
                          label: Text(
                            loc.tr('admin_login'),
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
