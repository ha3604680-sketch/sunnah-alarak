import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'admin_panel/admin_auth_gate.dart';
import 'core/localization/app_localizations.dart';
import 'core/providers/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';

class SunnahAlArakApp extends ConsumerWidget {
  const SunnahAlArakApp({super.key});

  bool _isSecretAdminUrl() {
    if (!kIsWeb) return false;
    final fragment = Uri.base.fragment.toLowerCase();
    final path = Uri.base.path.toLowerCase();
    return fragment.contains('admin-portal') || path.contains('admin-portal');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);
    final isArabic = locale.languageCode == 'ar';

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: isArabic ? 'سُنَّة الأراك' : 'Sunnah Al-Arak',
      locale: locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.build(isArabic: isArabic),
      builder: (context, child) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: _isSecretAdminUrl() ? const AdminAuthGate() : const SplashScreen(),
    );
  }
}
