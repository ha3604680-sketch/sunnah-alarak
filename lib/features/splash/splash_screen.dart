import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/error_state_widget.dart';
import '../../services/whatsapp_launcher_service.dart';
import '../home/main_shell_screen.dart';

/// Splash screen with Sunnah Al-Arak brand logo, internet connectivity check,
/// and mandatory force-update version check controlled from Admin Panel.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _checking = true;
  bool _isOffline = false;
  bool _updateRequired = false;
  String _updateUrl = '';

  @override
  void initState() {
    super.initState();
    _runStartupChecks();
  }

  Future<void> _runStartupChecks() async {
    setState(() {
      _checking = true;
      _isOffline = false;
      _updateRequired = false;
    });

    final online = await ref.read(connectivityServiceProvider).hasConnection();
    if (!online) {
      if (!mounted) return;
      setState(() {
        _checking = false;
        _isOffline = true;
      });
      return;
    }

    // Fetch store settings & check force update version
    final settings = await ref.read(storeSettingsProvider.future);
    String currentVersion = AppConstants.defaultAppVersion;
    try {
      final info = await PackageInfo.fromPlatform();
      currentVersion = info.version;
    } catch (_) {
      // Fallback to default constant
    }

    final needsForceUpdate = settings.forceUpdate &&
        AppValidators.isVersionLower(currentVersion, settings.minAppVersion);

    await Future<void>.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;
    if (needsForceUpdate) {
      setState(() {
        _checking = false;
        _updateRequired = true;
        _updateUrl = settings.updateUrlAndroid.isNotEmpty
            ? settings.updateUrlAndroid
            : settings.updateUrlIos;
      });
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);

    if (_isOffline) {
      return Scaffold(
        body: ErrorStateWidget(
          isOffline: true,
          onRetry: _runStartupChecks,
        ),
      );
    }

    if (_updateRequired) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.system_update_rounded,
                      size: 56,
                      color: AppColors.accent,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      loc.tr('update_required_title'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      loc.tr('update_required_desc'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: () {
                        if (_updateUrl.isNotEmpty) {
                          WhatsappLauncherService.openExternalUrl(_updateUrl);
                        }
                      },
                      icon: const Icon(Icons.download_rounded),
                      label: Text(loc.tr('update_now')),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.accent, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.spa_rounded,
                  size: 58,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                loc.tr('app_name'),
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                loc.tr('tagline'),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.goldBorder,
                    ),
              ),
              const SizedBox(height: 32),
              if (_checking)
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.6,
                    color: AppColors.accent,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
