import 'package:url_launcher/url_launcher.dart';
import '../core/utils/validators.dart';

class WhatsappLauncherService {
  /// Opens a direct WhatsApp chat with any Saudi local/international phone.
  static Future<bool> openChat({
    required String phone,
    String message = '',
  }) async {
    final intl = AppValidators.normalizeSaudiPhoneWhatsapp(phone);
    final encoded = Uri.encodeComponent(message);
    final uri = Uri.parse(
      message.isEmpty
          ? 'https://wa.me/$intl'
          : 'https://wa.me/$intl?text=$encoded',
    );
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  static Future<bool> openExternalUrl(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }
}
