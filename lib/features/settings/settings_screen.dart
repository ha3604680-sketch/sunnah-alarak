import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../admin_panel/admin_auth_gate.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/providers/app_providers.dart';
import '../../core/providers/locale_provider.dart';
import '../../services/seed_data.dart';
import '../../services/whatsapp_launcher_service.dart';
import '../auth/auth_screen.dart';
import '../legal/legal_page_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loc = AppLocalizations.of(context);
    final isArabic = loc.isArabic;
    final user = ref.watch(currentUserProvider);
    final settings =
        ref.watch(storeSettingsProvider).valueOrNull ?? SeedData.defaultSettings;

    return Scaffold(
      appBar: AppBar(title: Text(loc.tr('settings_title'))),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Profile Card
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                backgroundColor: AppColors.primarySoft,
                radius: 26,
                child: const Icon(Icons.person_rounded, color: AppColors.primary),
              ),
              title: Text(
                user?.name ?? loc.tr('guest_mode'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                user != null
                    ? '${user.phone}${user.email.isNotEmpty ? ' • ${user.email}' : ''}'
                    : loc.tr('auth_subtitle'),
              ),
              trailing: user == null
                  ? ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const AuthScreen()),
                        );
                      },
                      child: Text(loc.tr('sign_in')),
                    )
                  : IconButton(
                      tooltip: loc.tr('sign_out'),
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: AppColors.error,
                      ),
                      onPressed: () =>
                          ref.read(currentUserProvider.notifier).signOut(),
                    ),
            ),
          ),
          const SizedBox(height: 12),

          // Language (and Admin Panel on Web only)
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.language_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(loc.tr('language')),
                  subtitle: Text(isArabic ? 'العربية (RTL)' : 'English (LTR)'),
                  trailing: FilledButton.tonal(
                    onPressed: () =>
                        ref.read(localeProvider.notifier).toggleLocale(),
                    child: Text(loc.tr('switch_lang')),
                  ),
                ),
                if (kIsWeb) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.accent,
                    ),
                    title: Text(
                      loc.tr('admin_panel'),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(AppConstants.adminEmail),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const AdminAuthGate(),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Official Support
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.chat_rounded,
                    color: AppColors.success,
                  ),
                  title: Text(loc.tr('contact_whatsapp')),
                  subtitle: Text(settings.adminWhatsapp),
                  onTap: () => WhatsappLauncherService.openChat(
                    phone: settings.adminWhatsapp,
                    message: 'السلام عليكم، أحتاج مساعدة من متجر سُنَّة الأراك',
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.email_outlined,
                    color: AppColors.primary,
                  ),
                  title: Text(loc.tr('email_label')),
                  subtitle: Text(settings.adminEmail),
                  onTap: () => WhatsappLauncherService.openExternalUrl(
                    'mailto:${settings.adminEmail}',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Legal Pages (Editable from Admin Panel)
          Card(
            child: Column(
              children: [
                _legalTile(
                  context,
                  loc.tr('legal_about'),
                  isArabic ? settings.aboutAr : settings.aboutEn,
                ),
                const Divider(),
                _legalTile(
                  context,
                  loc.tr('legal_privacy'),
                  isArabic ? settings.privacyAr : settings.privacyEn,
                ),
                const Divider(),
                _legalTile(
                  context,
                  loc.tr('legal_terms'),
                  isArabic ? settings.termsAr : settings.termsEn,
                ),
                const Divider(),
                _legalTile(
                  context,
                  loc.tr('legal_returns'),
                  isArabic ? settings.returnsAr : settings.returnsEn,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legalTile(BuildContext context, String title, String content) {
    return ListTile(
      leading: const Icon(Icons.description_outlined, color: AppColors.accent),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => LegalPageScreen(title: title, content: content),
          ),
        );
      },
    );
  }
}
